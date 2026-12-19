# 增量规格：[能力名称]

## Purpose

<!-- 仅新能力：1-2 句（50+ 字）说明该能力存在的目的。已有能力删除本节。 -->

## ADDED Requirements

### Requirement: [需求名称]

系统 SHALL [可验证的行为陈述，≤500 字，不含实现细节]。

#### Scenario: [正常路径场景]

- **WHEN** [触发动作/条件]
- **THEN** [可观察的预期结果]

#### Scenario: [边界/异常场景]

- **GIVEN** [前置状态，可选]
- **WHEN** [触发动作]
- **THEN** [预期结果]

## MODIFIED Requirements

<!-- 标题须与主规格现有需求完全一致；给修改后的完整需求全文（含全部场景），不是 diff 片段。 -->

### Requirement: [现有需求名称]

系统 SHALL [修改后的完整需求描述]。

#### Scenario: [场景名称]

- **WHEN** [触发动作]
- **THEN** [修改后的预期结果]

## REMOVED Requirements

### Requirement: [被删除的需求名称]

**Reason**: [为什么不再需要]
**Migration**: [迁移路径/替代方案]

## RENAMED Requirements

- FROM: `### Requirement: [旧名称]`
- TO: `### Requirement: [新名称]`