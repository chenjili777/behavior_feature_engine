# Contributing

欢迎补充事件、特征模板、调度适配和 SQL 方言适配。

## 本地检查

提交前请运行：

```bash
./scripts/preflight_check.sh
```

这个脚本会执行：

```text
JSON 格式校验
配置校验
Python 单元测试
daily SQL 编译
hourly SQL 编译
```

## 修改事件注册表

修改 [configs/event_registry.json](configs/event_registry.json) 时，请尽量补齐：

```text
name
aliases
business_meaning
category 或 semantic_group
polarity，特殊行为建议填写
```

## 修改特征模板

修改 [configs/feature_spec.json](configs/feature_spec.json) 时，请注意：

```text
特征名必须稳定、可读、可追踪
组合行为必须明确 first_event 和 second_event / without_event
窗口必须在 windows 中声明
涉及结果类事件时，必须确认不会造成标签泄漏
```

## 代码风格

- Python 代码保持无外部运行依赖。
- 手写 SQL 生成逻辑要优先保持可读和可审计。
- 文档用中文描述业务语义，代码标识符保持英文。

