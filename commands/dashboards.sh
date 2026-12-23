#!/usr/bin/env bash
#
# dashboards 子命令：搜索/列出仪表盘（只读）。

cmd_dashboards() {
  local __inst="" __json=0 __limit=20 __raw=""
  cli_opt_init
  cli_opt __inst --instance -i 1
  cli_opt __limit --limit 1
  cli_opt __json --json
  cli_opts "$@" || return $?
  app_conf_load || return $?
  grafana_instance_load "$__inst" || return $?
  grafana_require_jq || return $?
  grafana_is_number "$__limit" || { log_error "limit 必须为非负整数: $__limit"; return "$SK_USAGE"; }
  __raw=$(grafana_http_get "${GFTB_I_URL}/api/search?type=dash-db&limit=$__limit") || return $?
  if [ "$__json" = "1" ]; then
    printf '%s' "$__raw" | jq -c '[.[] | {uid:.uid, title:.title, folderTitle:(.folderTitle // ""), url:.url, starred:(.starred // false)}]'
  else
    printf 'UID\tTITLE\tFOLDER\tURL\n'
    printf '%s' "$__raw" | jq -r '.[] | "\(.uid)\t\(.title)\t\(.folderTitle // "-")\t\(.url)"'
  fi
  return 0
}

gftb_cmd dashboards "搜索/列出仪表盘（只读）" "dashboards [--limit N] [-i INSTANCE] [--json]" \
  --group "巡检与诊断" --risk low
