#!/usr/bin/env bash
#
# datasources 子命令：列出数据源（不输出密码等敏感字段，只读）。

cmd_datasources() {
  local __inst="" __json=0 __raw=""
  cli_opt_init
  cli_opt __inst --instance -i 1
  cli_opt __json --json
  cli_opts "$@" || return $?
  app_conf_load || return $?
  grafana_instance_load "$__inst" || return $?
  grafana_require_jq || return $?
  __raw=$(grafana_http_get "${GFTB_I_URL}/api/datasources") || return $?
  if [ "$__json" = "1" ]; then
    printf '%s' "$__raw" | jq -c '[.[] | {name:.name, type:.type, url:.url, uid:.uid, isDefault:(.isDefault // false), readOnly:(.readOnly // false)}]'
  else
    printf 'NAME\tTYPE\tUID\tDEFAULT\tURL\n'
    printf '%s' "$__raw" | jq -r '.[] | "\(.name)\t\(.type)\t\(.uid)\t\(.isDefault // false)\t\(.url)"'
  fi
  return 0
}

gftb_cmd datasources "列出数据源（不输出敏感字段，只读）" "datasources [-i INSTANCE] [--json]" \
  --group "巡检与诊断" --risk low
