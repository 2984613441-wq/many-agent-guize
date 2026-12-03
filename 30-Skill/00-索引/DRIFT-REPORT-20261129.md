# Skill 包级漂移报告（2026-11-29）

- 范围：`.agents`、`.claude`、`.cc-switch`、`.dsh` 真实目录 + 库内暂存；只比较真实目录，不跟随 junction。
- 包数：200；same=131，different=67，single=2。
- 说明：这是包级树哈希报告，不自动覆盖；`.claude` 已知有多处同名不同内容。
- 全量：`DRIFT-REPORT-20261129.json`

## 差异包（前 40）

| 包 | 状态 | 存在的副本（hash 前 8） |
|---|---|---|
| 2analysis-modeling | different | agents:27dae8e9 claude:3b9877b9 ccswitch:d3ce560b |
| 3coding-visual | different | agents:d9210f15 claude:d95532ad ccswitch:cdbd64fc |
| 4-role-dev-pipeline | different | agents:af47a8a6 claude:85c52a3b ccswitch:af47a8a6 |
| 4drawio | different | agents:229321d3 claude:e45d0ee3 ccswitch:9e1ffe7e |
| 5writing | different | agents:c9180cff claude:c245040e ccswitch:c757c074 |
| 6verity | different | agents:3018cd43 claude:459fa17f ccswitch:3018cd43 dsh:3018cd43 |
| _references | different | agents:5a766ef0 claude:397f5871 ccswitch:5a766ef0 dsh:5a766ef0 |
| _shadow | different | agents:ebacc35d claude:a39cb383 |
| _shared | different | agents:4892e228 claude:cd1364ba |
| academic-skills | different | agents:10957de1 claude:dc848b29 |
| adaptive-dispatch | different | agents:ff2cf05e claude:15e17a72 ccswitch:15e17a72 dsh:15e17a72 |
| agent-bus | different | agents:b5720af3 claude:8b2ac9b1 ccswitch:8b2ac9b1 dsh:8b2ac9b1 |
| ai-kingdom | different | agents:2b31bba0 claude:ad430c73 ccswitch:7c92f028 |
| aihot | different | agents:be9a2ffa claude:0c1f1e82 ccswitch:0c1f1e82 |
| ascetic-breaker | different | agents:dc8eeab3 claude:15e56eda ccswitch:15e56eda |
| cangjie-skill | different | agents:fec5fc62 claude:e7ce4156 ccswitch:e7ce4156 |
| capability-dispatch | different | agents:fa3c9978 claude:10011f7a ccswitch:10011f7a dsh:10011f7a |
| code-review | different | agents:20e8f86f claude:64bdfcb3 ccswitch:64bdfcb3 |
| deep-reflect | different | agents:2f81962e claude:13de9199 ccswitch:13de9199 |
| docx | different | agents:5da708cb claude:8a4179fd ccswitch:8a4179fd |
| drawio | different | agents:3584ec16 claude:192e240a ccswitch:192e240a |
| experience-capture | different | agents:1a9f8cbc claude:0453072c ccswitch:0453072c dsh:0453072c |
| experience-retrieve | different | agents:f1bb2383 claude:c16ac438 ccswitch:c16ac438 dsh:c16ac438 |
| finishing-a-development-branch | different | agents:17c828c0 claude:518be8e8 ccswitch:aff8a89d |
| hv-analysis | different | agents:1d6454d0 claude:89abf670 ccswitch:89abf670 |
| json-canvas | different | agents:0079dfe1 claude:af39d843 ccswitch:0079dfe1 |
| khazix-writer | different | agents:fe963428 claude:7946710e ccswitch:7946710e |
| math-modeling-algorithms | different | agents:4a427216 claude:d6038f55 ccswitch:4a427216 |
| math-modeling-code-library | different | agents:ef25ac8a claude:7f98d1ad ccswitch:7f98d1ad |
| math-modeling-figures | different | agents:87453260 claude:303d1308 ccswitch:303d1308 |
| morph-ppt | different | agents:41dd67fb claude:41dd67fb ccswitch:d60622c4 |
| morph-ppt-3d | different | agents:a3e3001b claude:a3e3001b ccswitch:f34efe93 |
| nature-downloader | different | agents:bf1d7ee1 claude:3885ade1 ccswitch:3885ade1 dsh:3885ade1 |
| neat-freak | different | agents:13ed097a claude:8dc5b668 ccswitch:8dc5b668 |
| obsidian-bases | different | agents:7d530099 claude:9eae4678 ccswitch:7d530099 |
| obsidian-cli | different | agents:1b0cc284 claude:a3652604 ccswitch:1b0cc284 |
| obsidian-markdown | different | agents:b2651037 claude:b0122af3 ccswitch:b2651037 |
| officecli-academic-paper | different | agents:756b38cf claude:756b38cf ccswitch:b4eec68d |
| officecli-data-dashboard | different | agents:897de682 claude:897de682 ccswitch:87e1e0e0 |
| officecli-docx | different | agents:f22ae217 claude:f22ae217 ccswitch:1b4632b5 |
