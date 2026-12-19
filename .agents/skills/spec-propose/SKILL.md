---
name: spec-propose
description: 规格工作流的提案阶段：为一个变更生成全部规划产物（proposal、增量规格、design、可选 prototype、tasks）。当用户说"提案"、"我要加XX功能"、"spec propose <名称>"或明确描述要构建/修改什么时使用。只产出规划文件，严禁修改项目代码；完成后停下等待用户显式发起实现。通过 OpenSpec CLI 创建变更并校验。
---

# spec-propose — 创建变更提案

为一个变更创建规划产物，由 OpenSpec CLI（默认 schema `default-sdd`）管理状态与校验。

**规划边界（不可违反）**：触发本工作流的请求只授权规划。即使用户说"帮我实现XX"，也只做完规划产物就停下，同一轮不得开始实现、不得编辑项目代码。产物呈现后，等用户新指令再进入 spec-apply。

## 步骤

1. **理解请求**
   - 输入应含变更名（kebab-case）或需求描述；从描述推导变更名，如"加用户认证"→ `add-user-auth`。
   - 影响范围、对外行为、兼容性、验收标准的歧义：**先问再建**；次要细节做合理假设并记入产物。
   - 同名变更已存在：询问继续还是新建，不覆盖。

2. **项目检查与上下文**（从磁盘读，不凭记忆）
   - `openspec list --json` 读 `root`：有 root 对象说明已初始化；`root: null` 则停下报告，不要静默 `openspec init` 或手建 openspec/ 文件。
   - `openspec instructions create --json` 取项目 context（旧 CLI 无此命令则用 `openspec context --json`，再退回各产物 instructions 的 context）。
   - 读 `openspec/constitution.md`；`openspec list --specs` 调研既有能力，复用确切路径。
   - **查看相关代码**：实现、邻近测试、配置、文档，只读、与变更规模相称；确定真实文件路径与技术约束。

3. **创建变更**
   ```bash
   openspec new change "<name>"
   ```
   默认用 config 的 default-sdd；用户显式指定其他 schema 时加 `--schema <name>`。失败则报告并停下。

4. **取构建序**
   ```bash
   openspec status --change "<name>" --json
   ```
   解析 `applyRequires`、`artifacts`（含 `status` 与 `requires` 依赖边）、`changeRoot`、`artifactPaths`。

5. **按依赖序生成产物**（用 todo 跟踪）
   对每个 `ready` 的产物：
   - `openspec instructions <artifact-id> --change "<name>" --json` 取 `template`/`rules`/`instruction`/`resolvedOutputPath`/`dependencies`。
   - 重读已完成的依赖产物（用户可能改过）；按需查看代码。
   - 以 `template` 为结构写产物到 `resolvedOutputPath`（glob 时按 instruction 在 changeRoot 内选具体路径）。`context`/`rules` 是约束，**不得复制进产物正文**。
   - 写后确认文件存在，简报"已创建 <产物>"，重跑 status。
   - **条件产物**：design、prototype 按其 instruction 判定是否创建——不需要则跳过并告知用户（design 仅复杂变更；prototype 仅涉及 UI/需演示）。被跳过的条件依赖不阻塞后续产物。
   - test-report 不在 apply 依赖闭包内，**提案阶段不生成**（实现并测试后产出）。
   - 直到 apply 所需的全部产物（沿 requires 传递闭包）均 done/skipped。

6. **终检与汇报**
   - `openspec validate "<name>" --type change`（必要时 `--strict`）；失败则修复后再报。
   - 交叉检查：tasks 覆盖所有 delta 需求；proposal 能力清单与 specs/ 目录一致。

## 结束输出

```text
## 提案就绪：<change-name>
位置：openspec/changes/<change-name>/
- proposal.md — <一句话>
- specs/<capability>/ — <N 条需求增量>
- design.md — <一句话；跳过则说明原因>
- prototype.md — <一句话；跳过则说明原因>
- tasks.md — <N 个任务，M 个分组>
校验：openspec validate <通过/问题>
待澄清：<NEEDS CLARIFICATION 清单，没有则写无>
规划产物已就绪，请审阅。确认后对我说「开始实现 <change-name>」进入 spec-apply。
```

## 守护规则

- 规划边界高于一切：本轮不实现、不改项目代码。
- 有重大歧义先问；假设必须记录；未决问题最多 3 个。
- 产物间引用一致：能力路径、需求标题、任务分组互相对得上。
- 不把模板注释、context/rules、本技能指令复制进产物。
- 同名变更已存在时先问，不覆盖；不静默初始化项目。