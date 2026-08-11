# 自动化行为埋点特征生成模块

把 GIO 行为明细、页面时长小时表和事件语义配置，自动编译成连续可运行的用户行为特征 SQL。

这个项目的目标不是一次性写死字段，而是形成一套可持续扩展、可回放、可审计的特征生成机制：

- 常规行为特征：曝光、点击、搜索、提交、借款申请、支付等。
- 特殊行为特征：截图、切后台、退出、页面后退、深滑动、长停留、长时间未操作、疑似卸载等。
- 组合行为特征：点击后退出、进入页面后后退、支付页退出、优惠券截图、长停留未提交等。
- 连续自动化：支持日级和小时级编译，输出建表 DDL、特征 SQL、质量校验 SQL 和血缘 JSON。

![自动化行为埋点特征生成逻辑图](visuals/行为埋点特征生成逻辑图.png)

## 核心能力

```text
事件注册表       normal_events / special_events / semantic_groups
特征模板层       count / active_days / recency / distinct / rate
组合行为模板     A 后 N 秒发生 B，或 A 后 N 秒未发生 B
连续运行         daily / hourly 两种粒度
质量与血缘       quality SQL + lineage JSON
```

## 目录结构

```text
behavior_feature_engine/   Python SQL 编译器
configs/                   事件注册表和特征模板配置
docs/                      设计、运行和质量说明
orchestration/             调度接入模板
scripts/                   本地/调度脚本
tests/                     冒烟测试
visuals/                   架构图和可编辑 HTML 源稿
```

`build/`、`tmp/`、`ppt/` 等目录是本地生成产物，默认不会上传到 GitHub。

## 快速开始

要求：

```text
Python >= 3.9
无需额外 Python 依赖
```

校验配置：

```bash
python3 -m behavior_feature_engine.cli \
  --registry configs/event_registry.json \
  --spec configs/feature_spec.json \
  check-config
```

编译某天的日级特征：

```bash
python3 -m behavior_feature_engine.cli \
  --registry configs/event_registry.json \
  --spec configs/feature_spec.json \
  compile \
  --run-date 20260810 \
  --grain daily \
  --out-dir build/sql
```

编译某小时的小时级特征：

```bash
python3 -m behavior_feature_engine.cli \
  --registry configs/event_registry.json \
  --spec configs/feature_spec.json \
  compile \
  --run-date 20260810 \
  --grain hourly \
  --run-hour 13 \
  --out-dir build/sql
```

也可以使用脚本：

```bash
RUN_DATE=20260810 GRAIN=daily ./scripts/compile_features.sh
RUN_DATE=20260810 GRAIN=hourly RUN_HOUR=13 ./scripts/compile_features.sh
```

上传前本地检查：

```bash
./scripts/preflight_check.sh
```

## 产出文件

每次编译会生成四类产物：

```text
create_behavior_features_*.sql      建表 DDL
generate_behavior_features_*.sql    特征产出 SQL
check_behavior_features_*.sql       质量校验 SQL
behavior_features_lineage_*.json    特征血缘和字段清单
```

默认输出目录是 `build/sql/`，该目录被 `.gitignore` 忽略，可随时重新生成。

## 默认数据源

默认事件明细来源：

```text
dwd.dwd_custom_event_detail
mid_reg / time / eventname / sessionid / page / eventvariable / data_date
```

默认页面时长来源：

```text
dws.dws_loan_gio_cust_event_mid_page_duration_h
```

如果线上字段名不同，只改 [configs/event_registry.json](configs/event_registry.json) 里的 `sources.columns`，不需要改编译器。

## 如何扩展

新增事件：

1. 在 `event_registry.json` 的 `normal_events` 或 `special_events` 里补事件。
2. 给特殊行为补 `semantic_group`，例如 `friction_signal` 或 `exit_signal`。
3. 在 `feature_spec.json` 里增加普通、特殊或组合特征模板。
4. 跑 `check-config` 和 `compile`。

新增组合特征：

```json
{
  "name": "payment_view_then_exit",
  "first_event": "payment_page_view",
  "second_event": "app_exit",
  "within_seconds": 30,
  "same_session": true,
  "aggregations": ["count", "rate"]
}
```

新增“未发生”组合：

```json
{
  "name": "long_stay_without_submit",
  "first_event": "long_stay",
  "without_event": "form_submit",
  "within_seconds": 60,
  "same_session": true,
  "aggregations": ["count", "rate"]
}
```

## 设计文档

- [事件模型与特征模板](docs/事件模型与特征模板.md)
- [连续自动化运行方案](docs/连续自动化运行方案.md)
- [特征质量与防泄漏](docs/特征质量与防泄漏.md)
- [GitHub 上传说明](docs/GITHUB_UPLOAD.md)

## 注意事项

- 所有特征窗口都严格使用 `feature_time` 之前的数据，避免标签泄漏。
- `app_uninstall_suspected` 是推断信号，不应当当作客户端实时绝对事实。
- 现有时长逻辑里 `common_appActivityStatus` 是后台/退出边界；如果后续能拿到状态字段，建议拆成 `app_background` 和 `app_exit` 两类。
- 当前输出是 Hive/Spark 风格 SQL，若要切 Presto，可在编译器中替换时间函数适配层。

