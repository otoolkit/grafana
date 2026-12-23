#!/usr/bin/env bash
#
# ai 子命令 —— 给 AI agent 的机器接口。动作：guide（默认）| commands | recipes

cmd_ai() {
  local __action=""
  cli_opt_init
  cli_opts "$@" || return $?
  __action=${SK_OPTS_LEFT[0]:-guide}
  case "$__action" in
    guide) ai_guide || return $? ;;
    commands) ai_commands || return $? ;;
    recipes) ai_recipes || return $? ;;
    *)
      grafana_suggest_action "$__action" guide commands recipes
      return "$SK_USAGE"
      ;;
  esac
  return 0
}

ai_guide() {
  cat <<'EOF'
# GrafanaToolbox AI 使用指南

- 机器可读命令清单: grafanatoolbox ai commands
- 任务配方: grafanatoolbox ai recipes
- 完整离线参考: grafanatoolbox llms
- 优先只读命令；变更类命令必须显式 --apply/--yes 并经过确认。
- stdout 只输出数据；日志与进度在 stderr。
- --json 输出为单行合法 JSON；巡检命令退出码 1 表示有 FAIL 项。
- 退出码: 0 成功 / 1 一般错误或巡检 FAIL / 2 用法错 / 3 前置不满足 / 4 网络失败 / 5 校验失败。
EOF
  return 0
}

ai_commands() {
  local __i=0 __total=0
  __total=${#GFTB_REG_NAME[@]}
  printf '# name\tgroup\trisk\trequires\tusage\tdesc\n'
  while [ "$__i" -lt "$__total" ]; do
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' \
      "${GFTB_REG_NAME[$__i]}" "${GFTB_REG_GROUP[$__i]}" \
      "${GFTB_REG_RISK[$__i]}" "${GFTB_REG_REQUIRES[$__i]}" \
      "${GFTB_REG_USAGE[$__i]}" "${GFTB_REG_DESC[$__i]}"
    __i=$((__i + 1))
  done
  return 0
}

ai_recipes() {
  cat <<'EOF'
# task	command	note
一屏概况	grafanatoolbox info	只读；输出当前实例与客户端信息
健康巡检	grafanatoolbox health all --json	退出码 1=有 FAIL 项；stdout 单行 JSON
注册实例	grafanatoolbox instance add prod-grafana --url http://127.0.0.1:3000	文件写入 ~/.grafanatoolbox/instances
连通性探测	grafanatoolbox ping -i prod-grafana	请求 /api/health
实例校验	grafanatoolbox instance validate prod-grafana	检查必填字段
离线速查	grafanatoolbox cheat show dashboards	输出面板导出 API 示例
状态总览	grafanatoolbox status --json	健康与版本
数据源	grafanatoolbox datasources --json	不输出敏感字段
仪表盘与目录	grafanatoolbox dashboards --json / folders --json	看板与文件夹清单
告警规则	grafanatoolbox rules --json	规则清单
组织用户	grafanatoolbox orgs --json / users --json	组织与成员角色
生态联动	grafanatoolbox related --json	prometheus/k8s/linux/deps
数据源健康	grafanatoolbox datasource-health NAME_OR_UID --json	解析数据源并检查健康
仪表盘导出	grafanatoolbox export UID -o FILE	导出 JSON 到文件或 stdout
权限审计	grafanatoolbox permissions --json	用户角色统计与 admin 列表
EOF
  return 0
}

gftb_cmd ai "AI 机器接口（guide/commands/recipes）" "ai [guide|commands|recipes]" \
  --group "扩展与基础" --risk low
