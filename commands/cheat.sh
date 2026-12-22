#!/usr/bin/env bash
#
# cheat 子命令：离线命令速查。动作：list（默认）| show TOPIC

cmd_cheat() {
  local __action=""
  cli_opt_init
  cli_opts "$@" || return $?
  __action=${SK_OPTS_LEFT[0]:-list}
  case "$__action" in
    list) cheat_list ;;
    show)
      if [ -z "${SK_OPTS_LEFT[1]:-}" ]; then
        log_error "用法: grafanatoolbox cheat show <topic>"
        return "$SK_USAGE"
      fi
      cheat_show "${SK_OPTS_LEFT[1]}"
      ;;
    *)
      grafana_suggest_action "$__action" list show
      return "$SK_USAGE"
      ;;
  esac
  return $?
}

cheat_list() {
  cat <<'EOF'
health     健康与版本
dashboards 面板清单与导出
datasources 数据源
users      组织与用户
alerts     告警与通知
EOF
  return 0
}

cheat_show() {
  local __topic=${1:-}
  case "$__topic" in
    health)
      cat <<'EOF'
curl -s http://127.0.0.1:3000/api/health
curl -s http://127.0.0.1:3000/api/frontend/settings
EOF
      ;;
    dashboards)
      cat <<'EOF'
curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" http://127.0.0.1:3000/api/search
curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" http://127.0.0.1:3000/api/dashboards/uid/UID
EOF
      ;;
    datasources)
      cat <<'EOF'
curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" http://127.0.0.1:3000/api/datasources
curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" http://127.0.0.1:3000/api/datasources/name/PROM
EOF
      ;;
    users)
      cat <<'EOF'
curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" http://127.0.0.1:3000/api/orgs
curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" http://127.0.0.1:3000/api/org/users
EOF
      ;;
    alerts)
      cat <<'EOF'
curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" http://127.0.0.1:3000/api/v1/provisioning/alert-rules
curl -s -H "Authorization: Bearer $GRAFANA_TOKEN" http://127.0.0.1:3000/api/v1/provisioning/contact-points
EOF
      ;;
    *)
      grafana_suggest_action "$__topic" health dashboards datasources users alerts
      return "$SK_USAGE"
      ;;
  esac
  return 0
}

gftb_cmd cheat "离线命令速查" "cheat [list|show TOPIC]" \
  --group "收集与工具" --risk low
