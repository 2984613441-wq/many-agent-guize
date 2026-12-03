#!/usr/bin/env python3
"""按共享契约 §13.1 初始化两个仓库并装 §13.4 的 pre-commit 硬检查。

  python -B setup-git.py            # 实装
  python -B setup-git.py --dry-run  # 只打印将做什么

只做三件事：写 .gitignore（已存在则不覆盖）→ git init（已存在则跳过）→ 写 pre-commit。
不提交、不推送（§13.2：提交须用户明确要求）。
"""
from __future__ import annotations

import os
import subprocess
import sys

ROOTS = [
    (r"C:\Users\29845\Desktop\AI协作资料库", "library"),
    (r"E:\deepseek-harness\skill-library", "skills"),
]

IGNORE_COMMON = """# 凭据与本地环境
.env
.env.*
!.env.example
*.pem
id_rsa*
id_ed25519*
credentials*
secrets*

# 会话与运行时状态（共享契约 §5 不读取、不提交）
history.jsonl
sessions/
state_*.sqlite
*.sqlite
*.sqlite-wal
*.sqlite-shm
trust/

# 依赖与生成物
node_modules/
.pnpm-store/
__pycache__/
*.pyc
dist/
build/
.cache/

# 编辑器与临时
.vscode/
.idea/
*.tmp
*.log
Thumbs.db
.DS_Store
"""

IGNORE_EXTRA = {
    "skills": """
# 技能库额外：归档中的大件与备份不纳入
archive/
*.zip
*.7z
""",
    "library": """
# 资料库额外：备份与导出件
*.bak-*
backups/
""",
}

PRE_COMMIT = """#!/bin/sh
# 由 shared-contract §13.4 生成的硬检查：回归不过就不许提交。
# 禁止用 --no-verify 绕过（§13.5）。
set -u
PY="{{PY}}"
[ -x "$PY" ] || PY=python
T="E:/deepseek-harness/tools"
R="E:/deepseek-harness/rules"
POL="C:/Users/29845/.ai-rules/guardrails.yaml"

fail=0
check() {
  label="$1"; shift
  out=$("$@" 2>&1)
  last=$(printf '%s\\n' "$out" | tail -n 1)
  case "$last" in
    *"passed"*) total=$(printf '%s' "$last" | cut -d/ -f1); ok=$(printf '%s' "$last" | sed 's/.*\\///;s/ passed//')
                if [ "$total" != "$ok" ]; then echo "[FAIL] $label: $last"; fail=1; else echo "[ok]   $label: $last"; fi ;;
    *) echo "[FAIL] $label: $last"; fail=1 ;;
  esac
}

check "作者用例" "$PY" -B "$T/test_policy.py" --policy "$POL" --cases "$T/guardrails-cases.yaml"
check "探针"     "$PY" -B "$T/test_policy.py" --policy "$POL" --cases "$T/guardrails-probes.yaml"
check "v1.2"     "$PY" -B "$T/test_policy.py" --policy "$POL" --cases "$R/guardrails-v1.2-cases.yaml"
check "v1.3"     "$PY" -B "$T/test_policy.py" --policy "$POL" --cases "$R/guardrails-v1.3-cases.yaml"
check "插件"     node "E:/deepseek-harness/dsh-tool-guard/test/stub.mjs"

if [ "$fail" != "0" ]; then
  echo ""
  echo "提交被拒：回归未通过（shared-contract §13.4）。"
  echo "修好后重新提交；不要使用 --no-verify。"
  exit 1
fi
echo ""
echo "回归通过，允许提交。"
exit 0
"""


def run(cmd, cwd=None):
    return subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, shell=False,
                          encoding="utf-8", errors="replace")


def main() -> int:
    dry = "--dry-run" in sys.argv
    py = sys.executable

    for root, kind in ROOTS:
        print("=" * 60)
        print(root)
        if not os.path.isdir(root):
            print("  跳过：目录不存在")
            continue

        gi = os.path.join(root, ".gitignore")
        body = IGNORE_COMMON + IGNORE_EXTRA.get(kind, "")
        if os.path.exists(gi):
            print("  .gitignore 已存在，不覆盖")
        elif dry:
            print("  将写入 .gitignore")
        else:
            with open(gi, "w", encoding="utf-8", newline="\n") as fh:
                fh.write(body)
            print("  已写 .gitignore")

        has_git = os.path.isdir(os.path.join(root, ".git"))
        if has_git:
            print("  已是 git 仓库，跳过 init")
        elif dry:
            print("  将执行 git init")
        else:
            r = run(["git", "init", "-b", "main"], cwd=root)
            print("  git init:", r.stdout.strip() or r.stderr.strip())

        hook_dir = os.path.join(root, ".git", "hooks")
        hook = os.path.join(hook_dir, "pre-commit")
        script = PRE_COMMIT.replace("{{PY}}", py.replace("\\", "/"))
        if not os.path.isdir(hook_dir):
            if dry:
                print("  将创建 hooks/pre-commit")
            else:
                print("  无 hooks 目录（init 未完成？）")
            continue
        if dry:
            print("  将写入 pre-commit 钩子")
            continue
        with open(hook, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(script)
        try:
            os.chmod(hook, 0o755)
        except OSError:
            pass
        print("  已装 pre-commit 钩子")

    print("=" * 60)
    print("完成。未提交、未推送（§13.2）。")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
