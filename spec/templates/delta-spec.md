# 增量规格（Delta Spec）：[能力名称]

<!--
  本模板用于变更文件夹内的 specs/<capability>/spec.md。
  只描述"这次改了什么"，不复制主规格全文。
  只允许以下四种节，按需保留，删掉不用的节。
  归档（spec-archive）时按节合并回 spec/specs/<capability>/spec.md。
-->

## ADDED Requirements

### Requirement: [需求名称]

系统 SHALL [描述系统必须做什么，可验证、不含实现细节]。

#### Scenario: [场景名称]

- **WHEN** [触发动作/条件]
- **THEN** [可观察的预期结果]

#### Scenario: [边界/异常场景名称]

- **GIVEN** [前置状态，可选]
- **WHEN** [触发动作]
- **THEN** [预期结果]

## MODIFIED Requirements

<!--
  标题必须与主规格中的现有需求完全一致。
  正文给"修改后的完整需求全文"（含全部场景），不是 diff 片段；
  未提及的场景视为保留，但建议全文给出以避免歧义。
-->

### Requirement: [现有需求名称]

系统 SHALL [修改后的完整需求描述]。

#### Scenario: [场景名称]

- **WHEN** [触发动作]
- **THEN** [修改后的预期结果]

## REMOVED Requirements

### Requirement: [被删除的需求名称]

**删除原因**: [为什么不再需要]

## RENAMED Requirements

- FROM: `### Requirement: [旧名称]`
- TO: `### Requirement: [新名称]`