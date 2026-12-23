#!/usr/bin/env bash
#
# status 子命令：Grafana 健康与版本信息（只读）。

cmd_status() {
  local __inst="" __json=0 __raw="" __db="" __ver="" __commit=""
  cli_opt_init
  cli_opt __inst --instance -i 1
  cli_opt __json --json
  cli_opts "$@" || return $?
  app_conf_load || return $?
  grafana_instance_load "$__inst" || return $?
  grafana_require_jq || return $?
  __raw=$(grafana_http_get "${GFTB_I_URL}/api/health") || return $?
  __db=$(printf '%s' "$__raw" | jq -r '.database // ""')
  __ver=$(printf '%s' "$__raw" | jq -r '.version // ""')
  __commit=$(printf '%s' "$__raw" | jq -r '.commit // ""')
  if [ "$__json" = "1" ]; then
    printf '{"instance":"%s","database":"%s","version":"%s","commit":"%s"}\n' \
      "$(grafana_json_escape "$GFTB_I_NAME")" "$(grafana_json_escape "$__db")" "$(grafana_json_escape "$__ver")" "$(grafana_json_escape "$__commit")"
  else
    printf 'instance: %s\n' "$GFTB_I_NAME"
    printf 'database: %s\n' "$__db"
    printf 'version: %s\n' "$__ver"
    printf 'commit: %s\n' "$__commit"
  fi
  return 0
}

gftb_cmd status "Grafana 健康与版本信息（只读）" "status [-i INSTANCE] [--json]" \
  --group "巡检与诊断" --risk low
