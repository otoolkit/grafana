#!/usr/bin/env bash
#
# folders 子命令：列出 Grafana 文件夹（只读）。

cmd_folders() {
  local __inst="" __json=0 __limit=100 __raw=""
  cli_opt_init
  cli_opt __inst --instance -i 1
  cli_opt __limit --limit 1
  cli_opt __json --json
  cli_opts "$@" || return $?
  app_conf_load || return $?
  grafana_instance_load "$__inst" || return $?
  grafana_require_jq || return $?
  grafana_is_number "$__limit" || { log_error "limit 必须为非负整数: $__limit"; return "$SK_USAGE"; }
  __raw=$(grafana_http_get "${GFTB_I_URL}/api/folders?limit=$__limit") || return $?
  if [ "$__json" = "1" ]; then
    printf '%s' "$__raw" | jq -c '[.[] | {uid:.uid, title:.title}]'
  else
    printf 'UID\tTITLE\n'
    printf '%s' "$__raw" | jq -r '.[] | "\(.uid)\t\(.title)"'
  fi
  return 0
}

gftb_cmd folders "列出 Grafana 文件夹（只读）" "folders [--limit N] [-i INSTANCE] [--json]" \
  --group "巡检与诊断" --risk low
