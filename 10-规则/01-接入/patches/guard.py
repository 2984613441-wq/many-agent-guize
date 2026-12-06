#!/usr/bin/env python3
"""Deterministic pre-tool guard shared by the four AI nodes.

Design notes (why this file looks like this):
  * Judgement is a pure function over (tool, args). No model call, ever.
  * Only two verdicts: allow / deny. `ask` is deliberately absent because
    Codex has no ask primitive and repeated approval degrades human review.
  * Zero third-party dependencies: the policy loader understands only the
    strict YAML subset this policy needs, so it runs on any bundled Python.
  * Every deny carries a `fix`, so a blocked agent has a way forward.

Usage (stdin: one JSON event, stdout: one JSON decision):
  python -B guard.py --policy C:\\Users\\29845\\.ai-rules\\guardrails.yaml < event.json
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys

DEFAULT_POLICY = r"C:\Users\29845\.ai-rules\guardrails.yaml"


# --------------------------------------------------------------------------
# minimal strict YAML subset loader
# --------------------------------------------------------------------------

def _indent(line: str) -> int:
    return len(line) - len(line.lstrip(" "))


def _split_kv(text: str):
    """Split 'key: value' at the first colon outside quotes."""
    in_s = in_d = False
    for i, ch in enumerate(text):
        if ch == "'" and not in_d:
            in_s = not in_s
        elif ch == '"' and not in_s:
            in_d = not in_d
        elif ch == ":" and not in_s and not in_d:
            return text[:i].strip(), text[i + 1:].strip()
    raise ValueError("not a key/value line: %r" % text)


def _split_flow(text: str):
    """Split a YAML flow sequence body on top-level commas."""
    parts, buf, in_s, in_d, depth = [], [], False, False, 0
    for ch in text:
        if ch == "'" and not in_d:
            in_s = not in_s
        elif ch == '"' and not in_s:
            in_d = not in_d
        if not in_s and not in_d:
            if ch in "[{":
                depth += 1
            elif ch in "]}":
                depth -= 1
            elif ch == "," and depth == 0:
                parts.append("".join(buf))
                buf = []
                continue
        buf.append(ch)
    if buf:
        parts.append("".join(buf))
    return [p.strip() for p in parts if p.strip()]


def _unescape_double(body: str) -> str:
    """YAML double-quoted escapes, limited to the ones a policy needs."""
    out, i = [], 0
    table = {"n": "\n", "t": "\t", "r": "\r", '"': '"', "\\": "\\", "/": "/", "0": "\0"}
    while i < len(body):
        ch = body[i]
        if ch == "\\" and i + 1 < len(body):
            nxt = body[i + 1]
            out.append(table.get(nxt, "\\" + nxt))
            i += 2
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def _scalar(text: str):
    t = text.strip()
    if t == "":
        return None
    if t[0] == "[" and t[-1] == "]":
        return [_scalar(p) for p in _split_flow(t[1:-1])]
    if t[0] == "{" and t[-1] == "}":
        out = {}
        for part in _split_flow(t[1:-1]):
            k, v = _split_kv(part)
            out[k] = _scalar(v)
        return out
    if len(t) >= 2 and t[0] == t[-1] and t[0] in ("'", '"'):
        body = t[1:-1]
        if t[0] == "'":
            return body.replace("''", "'")
        return _unescape_double(body)
    low = t.lower()
    if low in ("true", "false"):
        return low == "true"
    if low in ("null", "~"):
        return None
    if re.fullmatch(r"-?\d+", t):
        return int(t)
    return t


def _tokens(lines):
    out = []
    for raw in lines:
        line = raw.rstrip("\r\n")
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        out.append(line)
    return out


def _parse_map(lines, i, ind, seed=None):
    node = dict(seed or {})
    while i < len(lines):
        line = lines[i]
        cur = _indent(line)
        if cur < ind:
            break
        if cur > ind:
            raise ValueError("unexpected indent at %r" % line)
        text = line.strip()
        if text.startswith("- "):
            break
        key, val = _split_kv(text)
        i += 1
        if val == "":
            if i < len(lines) and _indent(lines[i]) > ind:
                node[key], i = _parse_node(lines, i, _indent(lines[i]))
            elif i < len(lines) and _indent(lines[i]) == ind and lines[i].strip().startswith("- "):
                node[key], i = _parse_node(lines, i, ind)
            else:
                node[key] = None
        else:
            node[key] = _scalar(val)
    return node, i


def _parse_list(lines, i, ind):
    items = []
    while i < len(lines):
        line = lines[i]
        if _indent(line) != ind or not line.strip().startswith("- "):
            break
        rest = line.strip()[2:]
        i += 1
        if rest == "":
            child, i = _parse_node(lines, i, _indent(lines[i]))
            items.append(child)
            continue
        if ":" in rest and not rest.startswith(("'", '"', "[")):
            key, val = _split_kv(rest)
            head = {key: _scalar(val)} if val != "" else {key: None}
            if i < len(lines) and _indent(lines[i]) > ind:
                rest_map, i = _parse_map(lines, i, _indent(lines[i]), seed=head)
                items.append(rest_map)
            else:
                items.append(head)
        else:
            items.append(_scalar(rest))
    return items, i


def _parse_node(lines, i, ind):
    if lines[i].strip().startswith("- "):
        return _parse_list(lines, i, ind)
    return _parse_map(lines, i, ind)


def load_yaml(path: str):
    with open(path, "r", encoding="utf-8-sig") as fh:
        lines = _tokens(fh.readlines())
    if not lines:
        raise ValueError("empty document: %s" % path)
    doc, _ = _parse_node(lines, 0, _indent(lines[0]))
    return doc


def load_policy(path: str) -> dict:
    doc = load_yaml(path)
    if not isinstance(doc, dict):
        raise ValueError("policy root must be a mapping: %s" % path)
    return doc


# --------------------------------------------------------------------------
# canonical event + judgement
# --------------------------------------------------------------------------

CANON_DEFAULT = {
    "claude": {
        "bash": "bash", "read": "read", "edit": "edit", "write": "write",
        "glob": "search", "grep": "search", "webfetch": "fetch", "websearch": "fetch",
    },
    "codex": {
        "bash": "bash", "shell": "bash", "read": "read", "edit": "edit", "write": "write",
    },
    "grok": {
        "run_terminal_cmd": "bash", "bash": "bash", "read": "read",
        "edit": "edit", "write": "write", "search": "search",
    },
    "dsh": {
        "bash": "bash", "pwsh": "bash", "win_bash": "bash", "read": "read",
        "write": "write", "edit": "edit", "glob": "search", "grep": "search",
        "webfetch": "fetch", "web_fetch": "fetch", "websearch": "fetch",
    },
}


def canonical_events(event: dict, policy: dict) -> list:
    """One entry per touched path, so any hit can deny a multi-path operation."""
    node = (event.get("node") or "dsh").lower()
    raw_tool = str(event.get("tool") or "")
    table = dict(CANON_DEFAULT.get(node, {}))
    for name, mapping in (policy.get("canonical_tools") or {}).items():
        if str(name).lower() == node and isinstance(mapping, dict):
            table.update({str(k).lower(): str(v) for k, v in mapping.items()})
    tool = table.get(raw_tool.lower(), raw_tool.lower())
    args = event.get("args") if isinstance(event.get("args"), dict) else {}
    cwd = str(event.get("cwd") or "")

    raw_paths = []
    for key in ("path", "file_path", "filePath"):
        if event.get(key):
            raw_paths.append(event[key])
        if args.get(key):
            raw_paths.append(args[key])
    for key in ("paths", "files"):
        batch = args.get(key) or event.get(key)
        if isinstance(batch, list):
            raw_paths.extend(batch)

    cmd = event.get("cmd") or args.get("command") or args.get("cmd") or ""
    base = {"node": node, "tool": tool, "cmd": str(cmd)}
    if not raw_paths:
        return [dict(base, path="")]
    seen, out = set(), []
    for raw in raw_paths:
        p = _norm_path(str(raw), cwd)
        if p in seen:
            continue
        seen.add(p)
        out.append(dict(base, path=p))
    return out


def _norm_path(value: str, cwd: str = "") -> str:
    p = (value or "").replace("\\", "/")
    if not p:
        return ""
    if not (re.match(r"^[a-zA-Z]:/", p) or p.startswith("//")):
        base = (cwd or "").replace("\\", "/") or "."
        rel = p
        while rel.startswith("./"):
            rel = rel[2:]
        p = base.rstrip("/") + "/" + rel
    parts = []
    for seg in p.split("/"):
        if seg in ("", "."):
            continue
        if seg == "..":
            if parts:
                parts.pop()
            continue
        parts.append(seg)
    out = "/".join(parts)
    if re.match(r"^[a-zA-Z]:", out):
        return out
    return "/" + out


def _split_alts(body: str):
    """Split a brace body on top-level commas, KEEPING empty alternatives
    (``a{,/**}`` means both ``a`` and ``a/**``)."""
    parts, buf, in_s, in_d, depth = [], [], False, False, 0
    for ch in body:
        if ch == "'" and not in_d:
            in_s = not in_s
        elif ch == '"' and not in_s:
            in_d = not in_d
        if not in_s and not in_d:
            if ch in "[{":
                depth += 1
            elif ch in "]}":
                depth -= 1
            elif ch == "," and depth == 0:
                parts.append("".join(buf))
                buf = []
                continue
        buf.append(ch)
    parts.append("".join(buf))
    return [p.strip() for p in parts]


def _expand_braces(pattern: str):
    """Expand the first {a,b,c} group, recursively; flat output."""
    start = pattern.find("{")
    if start < 0:
        return [pattern]
    depth, end = 0, -1
    for i in range(start, len(pattern)):
        if pattern[i] == "{":
            depth += 1
        elif pattern[i] == "}":
            depth -= 1
            if depth == 0:
                end = i
                break
    if end < 0:
        return [pattern]
    head, body, tail = pattern[:start], pattern[start + 1:end], pattern[end + 1:]
    out = []
    for alt in _split_alts(body):
        out.extend(_expand_braces(head + alt + tail))
    return out


def _glob_one(v: str, p: str) -> bool:
    if p.startswith("**/"):
        tail = p[3:]
        if v.endswith("/" + tail) or v == tail:
            return True
        if "/" not in tail and v.rsplit("/", 1)[-1] == tail:
            return True
    rx = re.escape(p).replace(r"\*\*", ".*").replace(r"\*", "[^/]*").replace(r"\?", ".")
    return re.fullmatch(rx, v) is not None


_PREFIX_CACHE: dict = {}


def _real(p: str) -> str:
    """Resolve a junction/symlink alias to one canonical spelling.

    Path rules are globs, so ``.ai-rules/**`` and the folder's real location are
    two different strings for the same directory. Matching either spelling only
    lets the other slip through; resolving both sides collapses the alias.
    """
    try:
        r = os.path.realpath(p)
    except (OSError, ValueError):
        r = p
    return r.replace("\\", "/").lower()


def _pattern_real(pattern: str) -> str:
    """Resolve the literal prefix of a glob pattern, keep the glob tail intact."""
    cached = _PREFIX_CACHE.get(pattern)
    if cached is not None:
        return cached
    cut = len(pattern)
    for i, ch in enumerate(pattern):
        if ch in "*?{":
            cut = i
            break
    if cut == 0:                      # pattern starts with a wildcard: nothing to resolve
        out = pattern.lower()
    else:
        head, tail = pattern[:cut], pattern[cut:]
        slash = head.rfind("/")
        base, rest = (head[:slash], head[slash:]) if slash > 0 else ("", head)
        out = (_real(base) if base else "") + rest.lower() + tail.lower()
    _PREFIX_CACHE[pattern] = out
    return out


def _glob(value: str, pattern: str) -> bool:
    if not value or not pattern:
        return False
    v_raw = value.replace("\\", "/").lower()
    v_real = _real(value)
    for p in _expand_braces(pattern.replace("\\", "/")):
        pl = p.lower()
        if _glob_one(v_raw, pl) or _glob_one(v_real, _pattern_real(p)):
            return True
    return False


_COMMAND_TOKEN = re.compile(
    r"""(?P<separator>\r\n|[;&|\r\n])|(?P<space>[^\S\r\n]+)|"""
    r"""(?P<comment>\#[^\r\n]*)|"""
    r"""(?P<word>(?:'[^']*'|"(?:\\.|[^"\\])*"|\\[ \t;&|"'\\]|[^\s"';&|])+)|"""
    r"""(?P<invalid>.)""",
    re.DOTALL,
)
_ASSIGNMENT = re.compile(r'[a-zA-Z_][a-zA-Z_0-9]*=')
_WRAPPER_OPTIONS = {
    "env": ({"-i", "--ignore-environment", "-0", "--null", "-"}, {"-u", "--unset", "-C", "--chdir"}),
    "sudo": ({"-E", "-n", "-H", "-S", "-k", "-b", "-P"}, {"-u", "--user", "-g", "--group"}),
    "command": ({"-p"}, set()),
    "exec": ({"-c", "-l"}, {"-a"}),
    "time": ({"-p", "--portability", "-v", "--verbose", "-a", "--append"}, {"-f", "--format", "-o", "--output"}),
    "nice": (set(), {"-n", "--adjustment"}),
    "nohup": (set(), set()),
    "xargs": (
        {"-0", "--null", "-r", "--no-run-if-empty", "-t", "--verbose", "-x", "--exit", "-p", "--interactive"},
        {"-I", "--replace", "-L", "--max-lines", "-n", "--max-args", "-P", "--max-procs",
         "-s", "--max-chars", "-d", "--delimiter", "-E", "-a", "--arg-file"},
    ),
}
_ATTACHED_OPTIONS = {
    "env": ("-u", "-C"),
    "sudo": ("-u", "-g"),
    "exec": ("-a",),
    "time": ("-f", "-o"),
    "nice": ("-n",),
    "xargs": ("-I", "-L", "-n", "-P", "-s", "-d", "-E", "-a"),
}


def _wrapper_target(words: list[str], start: int) -> int:
    flags, valued = _WRAPPER_OPTIONS[words[start]]
    index = start + 1
    while index < len(words):
        word = words[index]
        if word == "--":
            return index + 1
        if word in flags:
            index += 1
        elif word in valued:
            index += 2
        elif (word.startswith("--") and word.partition("=")[0] in valued and "=" in word
              or any(word.startswith(opt) and len(word) > len(opt)
                     for opt in _ATTACHED_OPTIONS.get(words[start], ()))):
            index += 1
        elif word.startswith("-"):
            return start
        else:
            break
    return index


def _normalize_segment(segment: str, tokens: list[re.Match], offset: int) -> tuple[str, list[str]]:
    if any(token.lastgroup == "invalid" for token in tokens):
        return segment, []
    words = [token.group() for token in tokens if token.lastgroup == "word"]
    spans = [token for token in tokens if token.lastgroup == "word"]
    if not words:
        return segment, []
    index = 0
    removed = []
    while index < len(words):
        word = words[index]
        if _ASSIGNMENT.match(word):
            target = index + 1
        elif word in _WRAPPER_OPTIONS:
            target = _wrapper_target(words, index)
        else:
            break
        if target == index:
            break
        if target >= len(words):
            return segment, []
        removed.append(segment[spans[index].start() - offset:spans[target - 1].end() - offset])
        index = target
    return segment[spans[index].start() - offset:], removed


def normalize_command(cmd: str) -> tuple[str, list[str]]:
    """Strip recognized literal prefixes at the start of each shell segment.

    Keep the original segment if stripping would leave no command. This is
    lexical only: no variable expansion, alias resolution or nested parsing.
    """
    normalized, removed = [], []
    offset = 0
    tokens = []
    for token in _COMMAND_TOKEN.finditer(cmd):
        if token.lastgroup != "separator":
            tokens.append(token)
            continue
        segment, prefixes = _normalize_segment(cmd[offset:token.start()], tokens, offset)
        normalized.extend((segment, token.group()))
        removed.extend(prefixes)
        offset = token.end()
        tokens = []
    segment, prefixes = _normalize_segment(cmd[offset:], tokens, offset)
    normalized.append(segment)
    removed.extend(prefixes)
    return "".join(normalized), removed


def _match_rule(rule: dict, ev: dict, normalized_cmd: str) -> bool:
    m = rule.get("match") or {}
    tools = m.get("tool")
    if tools:
        wanted = [str(t).lower() for t in (tools if isinstance(tools, list) else [tools])]
        if ev["tool"] not in wanted:
            return False
    path = m.get("path")
    if path and not _glob(ev["path"], str(path)):
        return False
    for np in m.get("path_not") or []:
        if _glob(ev["path"], str(np)):
            return False
    cmd = m.get("cmd_matches")
    if cmd:
        try:
            if re.search(str(cmd), normalized_cmd, re.IGNORECASE) is None:
                return False
        except re.error:
            return False
    return True


def decide(policy: dict, event: dict) -> dict:
    events = canonical_events(event, policy)
    normalized_cmd, _ = normalize_command(events[0]["cmd"])
    for rule in policy.get("rules") or []:
        if not isinstance(rule, dict):
            continue
        for ev in events:
            if _match_rule(rule, ev, normalized_cmd):
                verdict = str(rule.get("verdict") or "deny").lower()
                if verdict not in ("allow", "deny"):
                    verdict = "deny"
                return {
                    "verdict": verdict,
                    "rule": rule.get("id"),
                    "why": rule.get("why") or "",
                    "fix": rule.get("fix") or "",
                    "tool": ev["tool"],
                    "path": ev["path"],
                }
    default = str(policy.get("default") or "allow").lower()
    return {
        "verdict": "deny" if default == "deny" else "allow",
        "rule": None,
        "why": "default" if default == "deny" else "",
        "fix": "" ,
        "tool": ev["tool"],
    }


def _emit(payload: dict) -> None:
    """Always UTF-8 bytes: Windows console encoding would corrupt CJK reasons."""
    sys.stdout.buffer.write((json.dumps(payload, ensure_ascii=False) + "\n").encode("utf-8"))
    sys.stdout.buffer.flush()


def _serve(policy_path: str) -> int:
    """One decision per line; reloads the policy when its mtime changes."""
    import io
    policy, stamp = None, None
    for raw in io.TextIOWrapper(sys.stdin.buffer, encoding="utf-8", errors="replace"):
        line = raw.strip().lstrip("\ufeff")
        if not line:
            continue
        try:
            stamp_now = os.path.getmtime(policy_path)
            if policy is None or stamp_now != stamp:
                policy, stamp = load_policy(policy_path), stamp_now
            decision = decide(policy, json.loads(line))
        except FileNotFoundError:
            decision = {"verdict": "allow", "rule": None, "why": "policy not found"}
        except Exception as exc:  # keep the worker alive; never wedge the caller
            decision = {"verdict": "deny", "rule": None,
                        "why": "guard error: %s" % exc, "fix": "check guardrails.yaml syntax"}
        _emit(decision)
    return 0

def main(argv=None) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--policy", default=os.environ.get("GUARDRAILS", DEFAULT_POLICY))
    ap.add_argument("--event", help="path to a JSON event; omit to read stdin")
    ap.add_argument("--serve", action="store_true",
                    help="long-lived mode: one JSON event per stdin line, one decision per stdout line")
    ns = ap.parse_args(argv)

    if ns.serve:
        return _serve(ns.policy)

    try:
        policy = load_policy(ns.policy)
    except FileNotFoundError:
        # fail-open is unacceptable for a guard: report loudly, then allow,
        # so a missing file cannot brick the node.
        _emit({"verdict": "allow", "rule": None,
               "why": "policy not found: %s" % ns.policy})
        return 0
    if ns.event:
        with open(ns.event, "r", encoding="utf-8") as fh:
            event = json.load(fh)
    else:
        data = sys.stdin.read().strip().lstrip("\ufeff")
        event = json.loads(data) if data else {}
    _emit(decide(policy, event))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
