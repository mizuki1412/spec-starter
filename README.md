# spec-starter

一套 **agent 无关的规格驱动开发脚手架**：不依赖任何 CLI，全部流程由 `.agents/skills/` 下的 Markdown 技能 + `AGENTS.md` 总纲驱动，任何能读取项目指令文件、读写文件并执行 shell 的 AI 编码助手（zcode、workbuddy、Claude Code、Codex 等）都能直接使用。

方法论融合自两个 MIT 开源项目（见 `NOTICE.md`）：

- [github/spec-kit](https://github.com/github/spec-kit)：产物模板（规格/方案/任务/宪法）与流程骨架
- [Fission-AI/OpenSpec](https://github.com/Fission-AI/OpenSpec)：变更文件夹结构、增量规格（delta）与"提案→实现→归档合并"的工作流纪律

## 快速开始

1. 把本目录的内容复制到你的项目根目录（或直接在项目里使用）。
2. 确认你的 agent 会读取 `AGENTS.md` 与 `.agents/skills/`：
   - 原生支持 Agent Skills 的工具：通常自动发现 `.agents/skills/`，无需配置。
   - 只支持 AGENTS.md 的工具：总纲已包含目录约定与路由，技能文件可被按路径引用读取；如工具支持自定义指令目录，在其配置中指向 `.agents/skills/`。
3. 编辑 `spec/constitution.md`，把示例原则替换成你团队的真实约束，并标记为已批准。
4. 对 agent 说：
   - 「我想做 XX，但还没想清楚」→ 触发 `spec-explore`
   - 「提案：给系统加 XX 功能」→ 触发 `spec-propose`
   - 「开始实现 add-xx」→ 触发 `spec-apply`
   - 「归档 add-xx」→ 触发 `spec-archive`

## 目录

```text
AGENTS.md              # agent 总纲：理念、目录约定、工作流路由、全局纪律
.agents/skills/        # 五个工作流技能（标准 SKILL.md 格式）
spec/
├── constitution.md    # 项目宪法（先定制再用）
├── templates/         # 产物模板：proposal / delta-spec / main-spec / design / tasks
├── specs/             # 主规格库：系统当前真相（归档时自动维护）
└── changes/           # 进行中的变更；archive/ 存历史
```

## 工作流一览

```text
explore(可选) → propose → [clarify] → 人工审阅 → apply → 人工验收 → archive
                 │                                  │
                 └── 只写 spec/changes/<name>/       └── 按 tasks.md 实现并勾选
                                                    archive：delta 合并回 spec/specs/，
                                                    变更移入 changes/archive/YYYY-MM-DD-<name>/
```

## 存量项目冷启动

主规格库允许为空。第一个变更通常是「为现有能力补规格」：用 propose 描述"为 XX 模块建立现状规格"，delta 全部用 ADDED，apply 阶段只做验证不改代码，archive 后主规格库就有了第一批真相。也可以让 agent 直接读代码起草主规格，由人审后入库。

## 定制

- 改模板：`spec/templates/*.md` 是唯一的模板来源，技能运行时从这里读取。
- 改流程：直接编辑对应 `SKILL.md`；全局纪律集中在 `AGENTS.md`，改一处即可影响所有技能。
- 加技能：在 `.agents/skills/` 下新建目录 + `SKILL.md`（frontmatter 含 name/description），并在 `AGENTS.md` 的路由表中登记。

## 与原版工具的关系

本脚手架是纯提示词实现，没有 CLI 的硬校验（schema 校验、依赖图、原子归档）。这些职责由技能中的守护规则 + 人工审阅承担；团队规模扩大后如需硬校验，可将 OpenSpec CLI 挂回来作为纯工具使用，不影响本目录结构。