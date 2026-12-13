# AGENTS.md — spec-starter 工程总纲

本项目采用**规格驱动的变更工作流**：任何非琐碎的代码改动，先对齐规格，再实现，最后把规格合并回真相库。本文件是所有 AI 编码助手（zcode、workbuddy 等）在本仓库工作时的最高优先级指令。

## 核心理念

- 先对齐再写码：人和 AI 在规格上达成一致后，才动手实现。
- 流动而非瀑布：产物随时可改，没有阶段锁定；但"规划"与"实现"之间必须有用户的显式授权。
- 面向存量项目：主规格库描述系统**当前**的样子；每个变更用增量规格（delta）描述改动，归档时合并回去。
- 真相在文件里，不在聊天记录里：所有决策落到 Markdown 产物；开始任何工作前从磁盘重读相关文件，不依赖会话记忆。

## 目录约定

```text
AGENTS.md                  # 本文件：总纲与全局纪律
.agents/skills/            # 工作流技能（Agent Skills 格式，agent 无关）
│   ├── spec-explore/      # 探索：还不确定做什么时的思考搭档（只读）
│   ├── spec-propose/      # 提案：生成一个变更的全部规划产物（不写代码）
│   ├── spec-clarify/      # 澄清：消除规划产物中的歧义（不写代码）
│   ├── spec-apply/        # 实现：按 tasks.md 逐项实现并勾选
│   └── spec-archive/      # 归档：合并增量规格回主规格库，封存变更
spec/
├── constitution.md        # 项目宪法：不可妥协的工程原则，优先级高于其他约定
├── templates/             # 产物模板（proposal / delta-spec / main-spec / design / tasks）
├── specs/                 # 主规格库：系统当前真相，按能力（capability）组织
│   └── <capability>/spec.md
└── changes/               # 进行中的变更，每个变更一个文件夹
    ├── <change-name>/     # kebab-case 命名，如 add-dark-mode
    │   ├── proposal.md    # 为什么改、改什么（必需）
    │   ├── specs/         # 增量规格 delta（必需，按能力组织）
    │   │   └── <capability>/spec.md
    │   ├── design.md      # 技术方案（复杂变更才写）
    │   └── tasks.md       # 实现清单（必需，checkbox 跟踪）
    └── archive/           # 已归档变更：YYYY-MM-DD-<change-name>/
```

## 工作流路由

按用户意图选择技能，一次只运行一个工作流：

| 用户意图 | 技能 | 边界 |
| --- | --- | --- |
| 想法还不成熟，想讨论方案 | `spec-explore` | 只读代码，不写任何文件 |
| 明确要做某个功能/改动 | `spec-propose` | 只产出规划产物，禁止改项目代码 |
| 规格里有歧义、要补细节 | `spec-clarify` | 只更新规划产物 |
| 开始/继续实现某个变更 | `spec-apply` | 需要用户显式发起，按任务实现 |
| 实现完成，收尾入库 | `spec-archive` | 同步主规格 + 归档，需确认 |

典型顺序：explore（可选）→ propose →（clarify，可选）→ 用户审阅 → apply → 用户验收 → archive。允许跳步和回退：实现中发现设计问题，随时回头改产物。

琐碎改动（错别字、格式、一行修复等）不必走完整流程，直接做；拿不准就按变更走。

## 规格格式约定

主规格（`spec/specs/<capability>/spec.md`）结构见 `spec/templates/main-spec.md`：

- `### Requirement: <名称>` 描述一条需求，正文用 SHALL/MUST 陈述系统必须做什么。
- 每条需求至少一个 `#### Scenario: <名称>`，用 **WHEN / THEN**（可加 GIVEN/AND）描述可验证的行为。
- 需求描述"做什么"，不描述"怎么做"；实现细节属于 design.md。

增量规格（变更内 `specs/<capability>/spec.md`）结构见 `spec/templates/delta-spec.md`，只允许四种节：

- `## ADDED Requirements` — 新增需求（给全文）
- `## MODIFIED Requirements` — 修改需求（给修改后的全文，标题与原需求一致）
- `## REMOVED Requirements` — 删除需求（给标题 + 删除原因）
- `## RENAMED Requirements` — 重命名（FROM/TO 标题对）

能力路径（`<capability>`）保持一致：已有能力沿用其完整相对路径（如 `identity/user-auth`），新能力遵循主规格库既有组织方式。

## 全局纪律（所有技能通用）

1. **规划边界**：propose/clarify 只授权规划。即使触发请求里写着"帮我实现"，也必须在产物完成后停下，等用户新指令才能进入 apply。
2. **从磁盘重读**：写任何产物前，重读它依赖的文件（用户可能已改过）；不要凭会话记忆。
3. **歧义必问**：影响范围、对外行为、兼容性、验收标准的歧义，先问再做；次要细节可做合理假设，但必须记录在产物的"假设"节。
4. **最小改动**：实现严格贴合任务描述；发现超出规格的工作量，暂停并上报，绝不静默缩水、推迟或简化规格承诺的行为。
5. **诚实勾选**：任务只有在规格行为完整实现并验证后才标 `[x]`；部分完成不算完成。
6. **宪法优先**：`spec/constitution.md` 的原则高于本文件之外的一切惯例；冲突时指出冲突并遵守宪法。
7. **不越权初始化**：发现 `spec/` 结构缺失时报告并询问，不要静默重建目录或伪造主规格。