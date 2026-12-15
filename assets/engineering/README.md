# 工程模板存放地（assets/engineering）

存放可复用的**工程脚手架模板**，供变更实现阶段（design / tasks）引用，让新项目快速获得统一的前后端与部署结构。

## 约定

- 按技术栈/用途分子目录，例如：
  - `backend-fastapi/`、`backend-springboot/` — 后端脚手架
  - `frontend-react-antd/`、`frontend-vue-element/` — 前端脚手架
  - `deploy-docker/` — docker-compose / 线上部署配置模板
- 每个模板目录建议含：`README.md`（适用场景、技术栈、如何套用）、脚手架文件、部署/环境配置样例。
- 模板须与 `openspec/config.yaml` context 中声明的技术栈约束一致。
- 实现阶段在 design.md 的"技术上下文/代码结构"与 tasks.md 中显式引用所用模板路径。

## 状态

占位目录，待团队按真实技术栈补充具体脚手架。补充后在本 README 登记模板清单。

| 模板 | 技术栈 | 适用场景 |
| --- | --- | --- |
| （待补充） | | |