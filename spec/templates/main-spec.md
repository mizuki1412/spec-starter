# [能力名称] Specification

<!--
  主规格模板：spec/specs/<capability>/spec.md，描述系统"当前"的样子。
  由 spec-archive 在归档时从 delta 合并维护；也可人工起草、人审后入库。
  主规格中不得出现 ADDED/MODIFIED/REMOVED/RENAMED 等 delta 节头。
-->

## Purpose

[这个能力存在的目的，1-2 句。回答"系统为什么需要它"。]

## Requirements

### Requirement: [需求名称]

系统 SHALL [可验证的行为陈述，不含实现细节]。

#### Scenario: [正常路径场景]

- **WHEN** [触发动作/条件]
- **THEN** [可观察的预期结果]

#### Scenario: [边界/异常场景]

- **GIVEN** [前置状态，可选]
- **WHEN** [触发动作]
- **THEN** [预期结果]

<!-- 每条需求至少一个场景；按需增加更多 Requirement 块 -->