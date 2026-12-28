#!/usr/bin/env bash
#
# datasource-health 子命令：检查指定数据源健康状态（只读）。

cmd_datasource_health() {
  local __inst="" __json=0 __arg="" __chk="" __uid="" __name="" __raw="" __health="" __status="" __msg=""
  cli_opt_init
  cli_opt __inst --instance -i 1
  cli_opt __json --json
  cli_opts "$@" || return $?
  app_conf_load || return $?
  grafana_instance_load "$__inst" || return $?
  grafana_require_jq || return $?
  __arg=${SK_OPTS_LEFT[0]:-}
  [ -n "$__arg" ] || { log_error "用法: grafanatoolbox datasource-health NAME_OR_UID [-i INSTANCE] [--json]"; return "$SK_USAGE"; }
  # 数据源显示名允许空格（如 "Kylin Insights"）；仍拒绝空白参数与 shell/控制字符。
  __chk=${__arg// /}
  case "$__chk" in
    '' | *[!A-Za-z0-9_.-]*) log_error "数据源参数非法: $__arg"; return "$SK_USAGE" ;;
  esac
  __raw=$(grafana_http_get "${GFTB_I_URL}/api/datasources") || return $?
  __uid=$(printf '%s' "$__raw" | jq -r --arg q "$__arg" '.[] | select(.name == $q or .uid == $q) | .uid' | awk 'NR==1')
  __name=$(printf '%s' "$__raw" | jq -r --arg q "$__arg" '.[] | select(.name == $q or .uid == $q) | .name' | awk 'NR==1')
  if [ -z "$__uid" ]; then
    log_error "数据源不存在: $__arg"
    if [ "$__json" = "1" ]; then printf '{"available":false,"datasource":"%s"}\n' "$(grafana_json_escape "$__arg")"; fi
    return "$SK_PRECOND"
  fi
  __health=$(grafana_http_get "${GFTB_I_URL}/api/datasources/uid/$__uid/health") || return $?
  __status=$(printf '%s' "$__health" | jq -r '.status // ""')
  __msg=$(printf '%s' "$__health" | jq -r '.message // ""')
  if [ "$__json" = "1" ]; then
    printf '{"instance":"%s","uid":"%s","name":"%s","status":"%s","message":"%s"}\n' \
      "$(grafana_json_escape "$GFTB_I_NAME")" "$(grafana_json_escape "$__uid")" "$(grafana_json_escape "$__name")" \
      "$(grafana_json_escape "$__status")" "$(grafana_json_escape "$__msg")"
  else
    printf 'instance: %s\n' "$GFTB_I_NAME"
    printf 'datasource: %s (uid=%s)\n' "$__name" "$__uid"
    printf 'status: %s\n' "$__status"
    printf 'message: %s\n' "$__msg"
  fi
  return 0
}

gftb_cmd datasource-health "检查数据源健康状态（只读）" "datasource-health NAME_OR_UID [-i INSTANCE] [--json]" \
  --group "巡检与诊断" --risk low
