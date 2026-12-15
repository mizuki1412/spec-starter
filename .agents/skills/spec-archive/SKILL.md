---
name: spec-archive
description: 规格工作流的归档阶段：把变更的增量规格合并回主规格库，并将变更文件夹封存到 archive。当用户说"归档"、"收尾入库"、"spec archive <变更名>"或某个变更实现验收完成时使用。合并与移动前需向用户确认。基于 OpenSpec CLI 检查完成度并校验。
---

# spec-archive — 合并规格并归档变更

把变更的增量规格同步进 `openspec/specs/`，然后将变更移入 `openspec/changes/archive/YYYY-MM-DD-<change-name>/`。采用 agent 驱动的语义合并 + OpenSpec CLI 硬校验（官方建议 agent 用此流程，CLI 确定性合并已进维护模式）。

## 步骤

1. **选定变更**：用户给了名字就用；只有一个活跃变更就自动选；有歧义用 `openspec list --json` 列候选（不含 archive）让用户选。宣布："正在归档：<name>"。
   - `openspec instructions archive --change "<name>" --json` 取 context/guidance（advisory，失败不阻断归档）。

2. **完成度检查**（从磁盘读）：
   - `openspec status --change "<name>" --json` 查产物完成度；有非 done/skipped 产物：列警告并询问是否仍要归档。
   - `openspec list --json` 找 name 精确匹配项，读 `totalTasks`/`completedTasks`（只 x/X 算完成）；有未完成任务：列警告并询问。警告不阻断，但必须让用户知情。

3. **确定归档目标名**：变更名已带 `YYYY-MM-DD-` 前缀就原样用；否则加当天日期前缀，不叠加第二个日期。若 `openspec/changes/archive/<目标名>/` 已存在：停下报告冲突，建议改名，不动任何文件。

4. **增量同步评估**：以 status 的 `artifactPaths.specs.existingOutputPaths` 为唯一 delta 来源，与主规格 `openspec/specs/<capability>/spec.md` 逐一比对：
   - 主规格存在 → 列出将发生的 ADDED/MODIFIED/REMOVED/RENAMED 明细。
   - 主规格不存在（新能力）→ 只有 ADDED 可创建新主规格；含 MODIFIED/RENAMED 却无主规格：该能力**同步受阻**，如实报告。
   - 无 delta → 跳过同步。
   汇总所有能力一次性展示，然后询问：有受阻项→"跳过同步直接归档"/"取消"；有可同步项→"立即同步（推荐）"/"跳过同步归档"/"取消"；已同步→"直接归档"/"取消"。用户答"取消"就停。

5. **执行同步**（用户选择同步时，在移动文件夹之前）：
   - `openspec instructions specs --change "<name>" --json` 取 rules（仅约束本次合并产出的主规格内容）。
   - 按主规格结构合并：ADDED 追加 Requirement 块（标题重复停下询问）；MODIFIED 按标题整体替换为 delta 全文（找不到停下报告）；REMOVED 删除对应块（删空最后一条需求时询问是否退役整个能力，须 .openspec.yaml 声明 retire_capabilities: true 才删 spec.md）；RENAMED 改标题内容不动。新能力创建 `# <capability> Specification` + `## Purpose`（复制 delta 的 Purpose）+ `## Requirements`（仅 ADDED）。
   - 已有主规格的 Purpose 与 delta 未涉及内容**一字不动**；合并后主规格不得残留 delta 节头。

6. **同步验证**：`openspec validate --specs`（失败视为同步失败，停下不归档）；重读每份被同步主规格对照 delta 逐条确认（ADDED 已在、MODIFIED 生效、REMOVED 消失、RENAMED 新名在旧名不在、无 delta 节头、无关内容未动）。任何不符：报告差异并停止，不归档。

7. **执行归档**：确保 `openspec/changes/archive/` 存在；移动前再查目标路径不存在；将整个 changeRoot 移动为 `openspec/changes/archive/<目标名>/`（内部文件含 .openspec.yaml 原样保留）。

8. **汇报**：
```text
## 归档完成：<change-name>
归档位置：openspec/changes/archive/<目标名>/
规格同步：<✓ 已同步 N 个能力（列明细） / 跳过（原因） / 无增量>
校验：openspec validate --specs <结果>
警告：<未完成任务等，没有则写无>
主规格库已更新，可以开始下一个变更。
```

## 守护规则

- 同步在前、验证通过后才移动；同步失败绝不归档。
- 所有破坏性动作（覆盖需求、删需求、删能力、移动文件夹）前必须已获用户确认。
- 只按 delta 明示的内容改主规格；未提及的内容一字不动。
- 目标名冲突、标题对不上、能力受阻：停下报告，不猜、不绕。
- 归档不修改变更内的历史产物——它们是当时的真实记录。
- 绝不在同步仍在进行时移动 changeRoot。