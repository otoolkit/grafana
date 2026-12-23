#!/usr/bin/env bash
#
# export 子命令：导出 Grafana 仪表盘 JSON（只读，可写本地文件）。

cmd_export() {
  local __inst="" __json=0 __output="" __uid="" __raw="" __dash="" __title="" __panels="0"
  cli_opt_init
  cli_opt __inst --instance -i 1
  cli_opt __output --output -o 1
  cli_opt __json --json
  cli_opts "$@" || return $?
  app_conf_load || return $?
  grafana_instance_load "$__inst" || return $?
  grafana_require_jq || return $?
  __uid=${SK_OPTS_LEFT[0]:-}
  [ -n "$__uid" ] || { log_error "用法: grafanatoolbox export UID [-o FILE] [-i INSTANCE] [--json]"; return "$SK_USAGE"; }
  case "$__uid" in *[!A-Za-z0-9_-]*) log_error "仪表盘 UID 非法: $__uid"; return "$SK_USAGE" ;; esac
  __raw=$(grafana_http_get "${GFTB_I_URL}/api/dashboards/uid/$__uid") || return $?
  __dash=$(printf '%s' "$__raw" | jq -c '.dashboard // empty')
  if [ -z "$__dash" ]; then log_error "仪表盘不存在或返回无效: $__uid"; return "$SK_PRECOND"; fi
  __title=$(printf '%s' "$__dash" | jq -r '.title // ""')
  __panels=$(printf '%s' "$__dash" | jq -r '(.panels // []) | length')
  if [ -n "$__output" ]; then
    printf '%s\n' "$__dash" | jq . >"$__output" || { log_error "写入导出文件失败: $__output"; return "$SK_ERR"; }
    log_ok "仪表盘已导出: $__output"
  fi
  if [ "$__json" = "1" ]; then
    printf '{"instance":"%s","uid":"%s","title":"%s","panels":%s,"file":"%s"}\n' \
      "$(grafana_json_escape "$GFTB_I_NAME")" "$(grafana_json_escape "$__uid")" "$(grafana_json_escape "$__title")" "$__panels" "$(grafana_json_escape "$__output")"
  elif [ -n "$__output" ]; then
    printf 'exported: %s\n' "$__output"
  else
    printf '%s\n' "$__dash" | jq .
  fi
  return 0
}

gftb_cmd export "导出 Grafana 仪表盘 JSON" "export UID [-o FILE] [-i INSTANCE] [--json]" \
  --group "巡检与诊断" --risk low
