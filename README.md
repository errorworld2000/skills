# 个人技能库

在 Windows 上为 Codex、Antigravity 和 Claude Desktop 的本地 Code 会话共用一份技能源码。应用内置技能、插件、模型设置和 MCP 连接由各应用管理。

## 使用

在仓库根目录运行 PowerShell 7.2 或更高版本。

```powershell
./scripts/Sync.ps1
./scripts/Sync.ps1 -Check
```

- 在 `matt/`、`blender/` 或 `custom/` 下按 `技能名/SKILL.md` 放置技能。新增前检查说明和脚本，确保名称全局唯一，且与目录名一致。
- 修改现有技能后新开会话。新增技能后重新运行同步脚本。脚本只补齐缺失的链接和清单，遇到同名冲突会停止。
- 移除或改名时，先核对并移除两个应用目录中指向该技能的目录联接，再移出源码目录。脚本不会主动删除旧链接。移动仓库后须同步调整联接和清单中的绝对路径。
- 用 Git 审阅上游更新，保留许可证并同步下表。避免在应用目录内运行会覆盖共享源码的安装器。

## 接入方式

| 应用                                                                    | 用户级入口                                      |
| ----------------------------------------------------------------------- | ----------------------------------------------- |
| [Codex](https://learn.chatgpt.com/docs/build-skills)                    | `~/.agents/skills/<技能名>` 目录联接            |
| [Antigravity](https://antigravity.google/docs/customization-discovery/) | `~/.gemini/config/skills.json` 直接扫描三个目录 |
| [Claude Desktop 本地 Code](https://code.claude.com/docs/en/skills)      | `~/.claude/skills/<技能名>` 目录联接            |

Claude Chat、Cowork 和云端线程不会自动读取这些个人目录。各客户端对手动调用、子代理和命令的支持不同。共享技能不会自动安装或连接 Blender MCP。

## 来源

| 目录       | 上游版本                                                                                                                                                       | 许可证                 |
| ---------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------- |
| `matt/`    | [mattpocock/skills · 2237a04](https://github.com/mattpocock/skills/tree/2237a047bd95abfd1427df94f65165c39e24d3c1/skills) 中的 engineering 和 productivity 精选 | [MIT](matt/LICENSE)    |
| `blender/` | [scenario-labs/skills · 91caa01](https://github.com/scenario-labs/skills/tree/91caa011e13774a220aba7136309b49964104040/skills/dcc/blender) 精选                | [MIT](blender/LICENSE) |
| `custom/`  | 个人技能                                                                                                                                                       | 按各技能声明           |
