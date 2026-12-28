# GrafanaToolbox

[![OToolkit 官网](https://img.shields.io/badge/🌐-OToolkit%20官网-0d7a5f)](https://otoolkit.github.io/)

离线可用、可交互、可扩展的 Grafana 运维工具箱。

> 当前版本 **0.3.1**：在 0.2.0 只读诊断基础上新增数据源健康检查（datasource-health）、仪表盘导出（export）与组织角色权限审计（permissions）。

> 统一官网：[OToolkit 工具箱矩阵](https://otoolkit.github.io/toolboxes/) · 人工使用：[离线使用指南](https://otoolkit.github.io/usage/) · 可选 AI：[AI 使用指南](https://otoolkit.github.io/ai-guide/) / [llms.txt](https://otoolkit.github.io/llms.txt) · 所属组织：[OToolkit](https://github.com/otoolkit)

> 离线、无 AI 也能完整使用：直接运行 `grafanatoolbox` 进入交互菜单，`grafanatoolbox --help` / `doctor` / `cheat` 均随包提供。

## 快速开始

    ./bin/grafanatoolbox --help
    ./bin/grafanatoolbox version
    ./bin/grafanatoolbox doctor
    ./bin/grafanatoolbox llms

    ./bin/grafanatoolbox instance add demo --url http://127.0.0.1:3000
    ./bin/grafanatoolbox instance use demo
    ./bin/grafanatoolbox instance validate demo
    ./bin/grafanatoolbox info
    ./bin/grafanatoolbox ping

    ./bin/grafanatoolbox status --json
    ./bin/grafanatoolbox datasources --json
    ./bin/grafanatoolbox dashboards --json
    ./bin/grafanatoolbox rules --json
    ./bin/grafanatoolbox orgs --json
    ./bin/grafanatoolbox users --json
    ./bin/grafanatoolbox folders --json
    ./bin/grafanatoolbox related --json

    ./bin/grafanatoolbox datasource-health Prometheus --json
    ./bin/grafanatoolbox export UID -o /tmp/dashboard.json
    ./bin/grafanatoolbox permissions --json

## 命令

| 命令 | 说明 |
|---|---|
| `version` | 打印工具箱、API 与 ShellKit 版本 |
| `doctor` | 运行环境与工具链自检 |
| `llms` | 打印离线 AI 参考（docs/llms.txt） |
| `ai [guide\|commands\|recipes]` | AI Agent 机器接口 |
| `cheat [list\|show TOPIC]` | 离线命令速查 |
| `instance` | 实例配置管理（list/path/show/add/use/current/remove/validate） |
| `info [-i NAME]` | 工具箱与实例概况（只读） |
| `ping [-i NAME]` | 实例连通性/可用性探测 |
| `health [scope] [--json]` | 基础健康巡检（退出码 1 表示有 FAIL） |
| `status [-i NAME] [--json]` | Grafana 健康与版本信息 |
| `datasources [-i NAME] [--json]` | 列出数据源（不输出密码/敏感字段） |
| `dashboards [--limit N] [--json]` | 搜索/列出仪表盘 |
| `rules [-i NAME] [--json]` | 列出告警规则 |
| `orgs [-i NAME] [--json]` | 列出组织 |
| `users [-i NAME] [--json]` | 列出当前组织用户 |
| `folders [--limit N] [--json]` | 列出文件夹 |
| `related [--json]` | OToolkit 生态相关工具箱与联动提示 |
| `datasource-health NAME_OR_UID [--json]` | 检查数据源健康状态（只读） |
| `export UID [-o FILE] [--json]` | 导出仪表盘 JSON（可写本地文件） |
| `permissions [--json]` | 组织用户与角色权限审计（只读） |
| `extend` | 扩展管理（list/path/new/doc） |
| `embed` | 嵌出基础库到其他工程（to DIR / api） |
| `api` | 打印公开 API |

## 安全约定

- 新命令均为只读 HTTP API 查询，不修改 Grafana 配置。
- 若配置了实例凭证文件，第一行作为 Bearer Token（若为 `user:password` 形式则使用 Basic 认证，可访问 `orgs` 等需要 Grafana Server Admin 的接口），通过 `curl --config` 临时文件（600 权限，用后删除）传递，不出现在命令行参数与日志中。
- `datasources` 只输出 name/type/url/uid/isDefault/readOnly 字段，不返回 password/basicAuthPassword/secureJsonData 等敏感字段。
- 依赖 `jq` 解析 JSON；工具查找顺序遵循 deps 约定：`$OTOOLKIT_DEPS_DIR/bin` → `<home>/deps/bin` → `GFTB_DEPS_DIR/bin` → `PATH`。
- `datasource-health` 先查数据源清单再调用健康接口，不输出敏感字段；`export -o FILE` 将仪表盘 JSON 写入本地文件；`permissions` 仅汇总组织用户角色与 admin 登录名，不返回凭据。

## 与 OToolkit 生态联动

- 离线依赖：`otoolkit/deps` v0.1.0 提供 `jq`/`curl` 等基础工具；设置 `OTOOLKIT_DEPS_DIR` 后可被优先发现。
- 相关工具箱：`prometheus`（指标与告警数据源）、`k8s`（集群监控栈）、`linux`（宿主机巡检）；运行 `grafanatoolbox related --json` 查看安装状态。
- 跨项目文档：[工具箱矩阵](https://otoolkit.github.io/toolboxes/) · [离线使用指南](https://otoolkit.github.io/usage/) · [AI 指南](https://otoolkit.github.io/ai-guide/)。

## 典型使用场景

1. 实例体检：`status --json` 查看数据库/版本/commit，`datasources --json` 核对 Prometheus 数据源。
2. 资产盘点：`dashboards --json` + `folders --json` 列出看板与目录，`rules --json` 盘点告警规则。
3. 权限巡检：`orgs --json` 与 `users --json` 核对组织与成员角色。
4. 健康与导出：`datasource-health Prometheus --json` 检查数据源连通性，`export UID -o dashboard.json` 导出看板。
5. 权限审计：`permissions --json` 输出用户数、Admin/Editor/Viewer 数量与 admin 登录名。
6. 生态联动：`related --json` 给出 prometheus/k8s/linux/deps 联动建议。

## 实例配置

实例配置保存在 `~/.grafanatoolbox/instances/<name>.conf`，只使用 `KEY=VALUE`，不 `source`。
示例：

    GFTB_ENGINE=grafana
    GFTB_ENV=production
    GFTB_URL=http://127.0.0.1:3000
    GFTB_ENV=production
    GFTB_SERVICE=grafana-server
    GFTB_DEPLOYMENT=systemd

配置文件只保存凭证文件引用，不在命令行传明文口令。

## 工程结构

    bin/grafanatoolbox             入口
    lib/bootstrap.sh       基础层入口（embed / use_toolbox 引用这一层）
    lib/grafana.sh        领域 API（grafana_*）
    lib/grafana_query.sh  领域查询辅助层（实例装载/安全请求）
    lib/registry.sh        命令元数据（gftb_cmd）
    lib/app.sh             应用装配层
    lib/interactive.sh     交互菜单 + REPL
    commands/*.sh          子命令（文件末尾 gftb_cmd 注册）
    ext/                   扩展
    docs/llms.txt          离线 AI 参考
    tests/                 测试
    vendor/shellkit/       ShellKit 1.15.0 副本

## 命名约定

- 仓库 / CLI: `grafanatoolbox`
- 产品名: `GrafanaToolbox`
- 工程变量前缀: `GFTB_*`；命令注册: `gftb_cmd`；领域 API: `grafana_*`
- 数据目录: `~/.grafanatoolbox/`；日志: `~/.local/share/grafanatoolbox/logs`

## 开发

    make test        # 全部测试
    make lint        # shellcheck（装了才跑）
    make fmt         # shfmt 只检查不改
    make version     # 打印版本
    make completion  # 输出 bash 补全脚本

贡献前请先读 `AGENTS.md`。
