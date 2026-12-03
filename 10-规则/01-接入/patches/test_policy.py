#!/usr/bin/env python3
"""Run a YAML case file against the real policy. Exit 1 on any mismatch.

  python -B test_policy.py --policy C:\\Users\\29845\\.ai-rules\\guardrails.yaml \
                           --cases  guardrails-cases.yaml

Cases are authored elsewhere (ChatGPT); this file only reports PASS/FAIL and
never edits the policy.
"""

from __future__ import annotations

import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import guard  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--policy", default=r"C:\Users\29845\.ai-rules\guardrails.yaml")
    ap.add_argument("--cases", default=os.path.join(HERE, "guardrails-cases.yaml"))
    ns = ap.parse_args()

    policy = guard.load_policy(ns.policy)
    cases = guard.load_yaml(ns.cases)
    print("policy : %s" % ns.policy)
    print("rules  : %d, default=%s" % (len(policy.get("rules") or []), policy.get("default")))
    print("cases  : %s\n" % ns.cases)

    failures = 0
    for i, case in enumerate(cases, 1):
        if not isinstance(case, dict):
            continue
        event = case.get("input") or {}
        want_v = case.get("expect")
        want_r = case.get("rule")
        got = guard.decide(policy, event)
        ok = got["verdict"] == want_v and (want_r is None or got["rule"] == want_r)
        if not ok:
            failures += 1
        label = event.get("path") or event.get("cmd") or ""
        print("%s %2d  want=%-5s/%-20s got=%-5s/%-20s  %s"
              % ("PASS" if ok else "FAIL", i, want_v, want_r, got["verdict"], got["rule"], label))
    total = sum(1 for c in cases if isinstance(c, dict))
    print("\n%d/%d passed" % (total - failures, total))
    return 1 if failures else 0


if __name__ == "__main__":
    raise SystemExit(main())
