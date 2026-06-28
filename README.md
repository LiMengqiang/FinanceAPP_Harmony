# FinanceAPP_Harmony

HarmonyOS / ArkTS 实现的期货期权行情 App 学习 Demo，用于验证 Harmony 技术栈下金融行情页面、自选管理和基础服务拆分的实现方式。

## 功能

- 行情页：展示期货连续合约行情，并支持行情刷新。
- 自选页：支持合约添加、移除和本地状态保存。
- 数据源页：展示交易所公开数据入口和风险提示。
- 基础分层：包含 model、service、page、entryability 等模块。

## 技术栈

- HarmonyOS
- ArkTS
- ArkUI
- PersistentStorage / 本地状态管理
- HTTP 请求与行情数据解析

## 运行方式

1. 使用 DevEco Studio 打开项目根目录。
2. 等待依赖同步完成。
3. 选择模拟器或真机运行 `entry` 模块。

## 学习重点

- ArkTS 页面开发和 ArkUI 组件组织。
- Harmony 项目结构、入口 Ability 和页面路由。
- 行情数据服务、自选存储服务和模型层拆分。
- 与 iOS、React Native、Flutter 实现进行对比。

## 说明

本项目仅用于移动端技术学习和 Demo 展示，行情数据来自公开网络数据源，不保证实时性、完整性和可用性，不构成任何投资建议。
