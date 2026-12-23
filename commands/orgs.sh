#!/usr/bin/env bash
#
# orgs 子命令：列出 Grafana 组织（只读）。

cmd_orgs() {
  local __inst="" __json=0 __raw=""
  cli_opt_init
  cli_opt __inst --instance -i 1
  cli_opt __json --json
  cli_opts "$@" || return $?
  app_conf_load || return $?
  grafana_instance_load "$__inst" || return $?
  grafana_require_jq || return $?
  __raw=$(grafana_http_get "${GFTB_I_URL}/api/orgs") || return $?
  if [ "$__json" = "1" ]; then
    printf '%s' "$__raw" | jq -c '[.[] | {id:.id, name:.name}]'
  else
    printf 'ID\tNAME\n'
    printf '%s' "$__raw" | jq -r '.[] | "\(.id)\t\(.name)"'
  fi
  return 0
}

gftb_cmd orgs "列出 Grafana 组织（只读）" "orgs [-i INSTANCE] [--json]" \
  --group "巡检与诊断" --risk low
