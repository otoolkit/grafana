#!/usr/bin/env bash
#
# rules 子命令：列出 Grafana 告警规则（只读）。

cmd_rules() {
  local __inst="" __json=0 __raw=""
  cli_opt_init
  cli_opt __inst --instance -i 1
  cli_opt __json --json
  cli_opts "$@" || return $?
  app_conf_load || return $?
  grafana_instance_load "$__inst" || return $?
  grafana_require_jq || return $?
  __raw=$(grafana_http_get "${GFTB_I_URL}/api/v1/provisioning/alert-rules") || return $?
  if [ "$__json" = "1" ]; then
    printf '%s' "$__raw" | jq -c '[.[] | {uid:.uid, title:.title, ruleGroup:(.ruleGroup // ""), folderUID:(.folderUID // ""), provenance:(.provenance // "")}]'
  else
    printf 'UID\tTITLE\tGROUP\tFOLDER\n'
    printf '%s' "$__raw" | jq -r '.[] | "\(.uid)\t\(.title)\t\(.ruleGroup // "-")\t\(.folderUID // "-")"'
  fi
  return 0
}

gftb_cmd rules "列出 Grafana 告警规则（只读）" "rules [-i INSTANCE] [--json]" \
  --group "巡检与诊断" --risk low
