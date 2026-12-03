# LESSONS — 踩过的坑 → 定下的规则

> 启动先读；只写“坑 → 规则”，不写流水账。每条带证据或日期。

## 模板

### YYYY-MM-DD 一句话结论
- 坑：
- 规则：
- 证据：

## 已有条目

### 2026-11-30 改 skill 描述后必须重建索引
- 坑：只改 SKILL.md 不重建 `bodies.json` / registry，检索仍按旧正文。
- 规则：改完跑 `build_bodies.py`、`build_registry.py`，再跑 `routing_regression.py`。
- 证据：`E:\deepseek-harness\skill-library\scripts\` 与回归 30/30。

### 2026-11-30 PowerShell 三引号替换会插入字面引号
- 坑：用 `$c.Replace(...'''...''')` 生成 Python 代码，结果文件里出现 `'` 导致 SyntaxError。
- 规则：改代码用 edit 工具或 `@' '@` here-string，不用三引号拼字符串。
- 证据：本轮 `capability_broker.py` 两次 `unterminated string literal`。

### 2026-11-30 npm 缓存默认在沙箱外
- 坑：`npx` 报 `EPERM ... npm-cache\_cacache`。
- 规则：`npm_config_cache`、`TMP` 指到工作区；镜像 404 时加 `--registry=https://registry.npmjs.org`。
- 证据：`skill-issue` 安装日志。

### 2026-11-30 消歧不要只让一方“不用于”
- 坑：单方加“不用于 X”效果弱；两边都写同一段分工示例，接管率才降得下来。
- 规则：成对 skill 双边写“与 X 的分工 + 示例”，再跑回归。
- 证据：`registry/disambiguation-applied.json`（15 对）；SkillClash 论文。

### 2026-11-30 PowerShell 脚本含中文必须存 UTF-8 BOM
- 坑：PS 5.1 读无 BOM 的 .ps1 按 ANSI 解码，中文字符串吞掉引号，报“缺少 )”等假语法错。
- 规则：给 Windows PowerShell 的脚本一律 `utf-8-sig` + CRLF；Python 脚本用无 BOM UTF-8。
- 证据：`scripts/check_links.ps1` 加 BOM 后从 ParseException 变为正常输出。

### 2026-11-30 递归遍历要跳过 junction
- 坑：资料库里的目录 junction 被 `Get-ChildItem -Recurse` 跟进，146 个文件被扫成 13,618 个。
- 规则：自写递归时检查 `Attributes -band ReparsePoint` 并跳过；或用 `-Attributes !ReparsePoint`。
- 证据：修正后 `markdown_files: 108`（与库内 md 数一致）。

### 2026-11-30 死链基线：47 条，其中 40 条在归档区
- 事实：`scripts/check_links.ps1` 首跑结果 108 个 md / 47 条失效链接。
- 规则：归档区（`90-归档/`）的历史死链不修，属快照；只修非归档区。
- 待办：`30-Skill/00-索引/双Skill更新记录.md` 有 7 条指向已移动目录，需单独处理。
