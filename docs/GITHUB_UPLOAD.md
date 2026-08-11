# GitHub 上传说明

这个目录可以作为一个独立 GitHub 仓库上传。

## 推荐上传范围

应上传：

```text
behavior_feature_engine/
configs/
docs/
orchestration/
scripts/
tests/
visuals/
README.md
LICENSE
CONTRIBUTING.md
pyproject.toml
.github/
.gitignore
.gitattributes
```

不建议上传：

```text
build/
tmp/
ppt/
node_modules/
__pycache__/
.DS_Store
```

这些目录都是本地生成物或缓存，已经写入 `.gitignore`。

## 初始化独立仓库

注意：当前上层目录还有其它行为数据资料。如果只想上传本模块，请进入本目录再初始化 Git。

```bash
cd /path/to/自动化行为埋点特征生成模块
git init
git add .
git status
git commit -m "Initial behavior feature automation module"
git branch -M main
git remote add origin git@github.com:<your-org>/<your-repo>.git
git push -u origin main
```

如果你使用 HTTPS：

```bash
git remote add origin https://github.com/<your-org>/<your-repo>.git
```

## 上传前检查

```bash
./scripts/preflight_check.sh
```

确认输出里包含：

```text
OK: registry and feature spec are valid.
Ran 2 tests
ddl_sql / feature_sql / quality_sql / lineage_json
```

## 首次开源前建议确认

- `configs/event_registry.json` 里是否包含内部不应公开的真实表名或埋点名。
- `docs/` 是否包含业务敏感口径。
- `visuals/` 的图是否可以公开。
- `orchestration/airflow_behavior_feature_dag.py` 中的项目路径是否已替换成生产环境路径。

