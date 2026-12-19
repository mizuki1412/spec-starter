# spec-starter

一套**围绕 OpenSpec CLI 的规格驱动开发启动模板**。以 OpenSpec 为规格状态与校验引擎，本仓库提供中文工作流技能、自定义 schema、项目宪法与可复用资产，可作为**工程模板、原型模板与自定义规格存放地**，用来快速建立后续基于规格开发的项目。

任何能读取项目指令文件、读写文件并执行 shell 的 AI 编码助手（zcode、workbuddy、Claude Code、Codex 等）都能使用：中文意图由 `.agents/skills/` 技能路由，底层驱动 `openspec` 命令。

## 前提

安装 OpenSpec CLI（二选一）：

```bash
npm install -g @fission-ai/openspec@latest   # 需 Node ≥ 22.20
```

或官方独立安装脚本（见 https://github.com/Fission-AI/OpenSpec）。安装后 `openspec --version` 可用。

## 快速开始

**在本仓库直接试用**（已初始化 `openspec/`）：对 agent 说

- 「我想做 XX，但还没想清楚」→ `spec-explore`
- 「提案：给系统加 XX 功能」→ `spec-propose`
- 「开始实现 add-xx」→ `spec-apply`
- 「归档 add-xx」→ `spec-archive`

**建立一个新项目**（推荐用脚本）：

```powershell
.\new-project.bat <项目名> <放置路径> [系统描述] [技术栈] [-NoGit]
# 例（项目名用 kebab-case）：
.\new-project.bat my-system D:\codes "订单与库存管理系统" "Spring Boot 3 + Vue 3 + MySQL"
```

不带参数双击运行会进入交互式问答。脚本会复制模板（排除 `.git`、`.openidea`、`node_modules`、脚本自身与模板规格库），改写 `openspec/config.yaml`、`AGENTS.md`、`README.md`、`openspec/constitution.md`，重建空的 `openspec/specs/` 与 `openspec/changes/archive/`，并初始化 git 仓库、提交初始版本。

生成后仍需人工完成：

1. 补充 `openspec/constitution.md` 的附加约束，并把状态改为「已批准」。
2. 在 `assets/engineering/`、`assets/prototype/` 放入团队的工程与 UI 模板。
3. 在新项目对 agent 说「提案：init-<项目名>-spec」开始建立首个系统规格。

若不用脚本，也可手动把本目录内容复制到新项目根目录（排除 `.git`、`.openidea`），再按上述 1-3 步处理。

## 目录

```text
AGENTS.md              # agent 总纲：理念、目录约定、工作流路由、全局纪律
new-project.bat        # 一键生成新项目（调用 scripts/new-project.ps1）
scripts/               # 模板生成脚本（不会复制进新项目）
.agents/skills/        # 五个工作流技能（驱动 openspec 命令）
openspec/
├── config.yaml        # schema: default-sdd；context/rules 注入技术栈与宪法
├── constitution.md    # 项目宪法（先定制再用）
├── schemas/default-sdd/  # 自定义 schema + 中文模板（产物结构唯一来源）
├── specs/             # 主规格库：系统当前真相（归档时自动维护）
└── changes/           # 进行中的变更；archive/ 存历史
assets/
├── engineering/       # 工程模板存放地
└── prototype/         # 原型/UI 模板存放地
```

## 工作流一览

```text
explore(可选) → propose → [clarify] → 人工审阅 → [原型人审] → apply → 人工验收 → archive
                 │                                              │
                 └─ openspec new change/status/instructions     └─ openspec instructions apply
                    只写 openspec/changes/<name>/                  按 tasks 实现并勾选
                                                                 archive：delta 合并回 openspec/specs/，
                                                                 变更移入 changes/archive/YYYY-MM-DD-<name>/
```

## 自定义 schema：default-sdd

fork 自 OpenSpec 的 `spec-driven`，产物结构由 `openspec/schemas/default-sdd/` 定义：

- **proposal** → **specs**（delta）→ **design**（条件）→ **prototype**（可选，涉及 UI）→ **tasks** → **test-report**（可选，实现后）
- 模板为中文，对齐 OpenSpec 校验格式（Purpose / Reason / Migration / 四级场景标题）。
- prototype 须人审后才进实现；test-report 记录测试执行与规格覆盖。

## 定制

- 改产物结构：`openspec/schemas/default-sdd/templates/*.md` 与 `schema.yaml`（改后 `openspec schema validate default-sdd`）。
- 改技术约束/规则：`openspec/config.yaml` 的 context 与 rules。
- 改流程纪律：对应 `.agents/skills/*/SKILL.md`；全局纪律集中在 `AGENTS.md`。
- 改宪法：`openspec/constitution.md`。
- 加资产：`assets/engineering/`、`assets/prototype/`。

## 跨项目共享

- **复制脚手架**：本仓库即共享单元，复制到新项目即得同一工作流与约定。
- **共享 schema**：把 `default-sdd` 安装到用户级 `~/.local/share/openspec/schemas/`，多项目共用而无需逐项目复制。
- **共享规格库**（可选，beta）：用 OpenSpec Stores 把规格独立成仓库，多项目注册引用。

## 与 OpenSpec 的关系

本脚手架以 OpenSpec CLI 为引擎（规格状态、硬校验、归档），自身提供中文界面与团队定制层。OpenSpec 上游技能（`openspec-*`）未默认安装（`--tools none`），以避免与中文技能重复；如需可直接用 `openspec init --tools agents` 加装。来源与许可见 `NOTICE.md`。