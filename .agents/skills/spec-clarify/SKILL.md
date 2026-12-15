---
name: spec-clarify
description: 规格工作流的澄清阶段：识别并消除变更规划产物中的歧义与未决问题。当用户说"澄清"、"规格里有不清楚的地方"、"spec clarify <变更名>"，或提案后存在 NEEDS CLARIFICATION 标记时使用。只更新规划产物，不写项目代码。基于 OpenSpec CLI 定位产物并复校。
---

# spec-clarify — 澄清规划产物

对变更的规划产物做歧义扫描与定向澄清，把答案落回文件，并用 OpenSpec CLI 复校。

**边界**：只修改规划产物（proposal / specs / design / prototype / tasks），不改项目代码，不开始实现。

## 步骤

1. **选定变更**：用户给了名字就用；只有一个活跃变更就自动选；有歧义用 `openspec list --json` 列候选让用户选。宣布："正在澄清：<name>"。

2. **扫描歧义**：用 `openspec status --change "<name>" --json` 与 `openspec instructions apply --change "<name>" --json` 定位产物路径，从磁盘重读全部产物，按维度找问题：
   - 显式标记：所有 `[NEEDS CLARIFICATION: ...]`
   - 功能范围：需求边界模糊、非目标缺失
   - 对外行为：接口语义、错误处理、边界条件未定义
   - 数据与兼容：实体关系、迁移、破坏性变更未声明
   - 验收：场景不可验证、成功标准缺失
   - 一致性：proposal / delta / design / tasks 之间的矛盾

3. **提问**：最多 5 个，按影响排序，**一次一个**。每个问题给出上下文（引用产物原文位置）、尽量提供 2-4 个选项 + 各自影响 + 推荐；开放式仅在无法枚举时用。用户回答后立即落盘再问下一个；用户说"跳过/你定"记为假设。

4. **落盘更新**（每得到一个答案就更新，保持一致）：
   - 属于行为 → 更新对应 delta 的 Requirement/Scenario，移除标记
   - 属于技术取舍 → 更新 design 决策表
   - 属于范围 → 更新 proposal 的 What/Non-Goals/Impact
   - 影响任务 → 同步增删改 tasks（未开始的任务才可改；已勾选任务受影响时报告，不静默改动）
   - 假设 → 写入 proposal"假设与未决问题"

5. **终检汇报**：`openspec validate "<name>" --type change` 复校；重读全部产物确认无残留标记、无新矛盾。

## 结束输出

```text
## 澄清完成：<change-name>
- 已解决：<N 个问题，各一句话>
- 记录为假设：<清单，没有则写无>
- 仍待澄清：<清单及原因，没有则写无>
- 产物更新：<列出被修改的文件>
- 校验：<openspec validate 结果>
产物已一致。审阅后可进入 spec-apply。
```

## 守护规则

- 一次一个问题，不轰炸用户。
- 只问影响范围/行为/兼容性/验收的问题；琐碎细节自行假设并记录。
- 每次修改前从磁盘重读目标文件。
- 不静默改动已勾选完成的任务；受影响时上报。