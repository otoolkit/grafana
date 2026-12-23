#!/usr/bin/env bash
#
# users 子命令：列出当前组织用户（只读）。

cmd_users() {
  local __inst="" __json=0 __raw=""
  cli_opt_init
  cli_opt __inst --instance -i 1
  cli_opt __json --json
  cli_opts "$@" || return $?
  app_conf_load || return $?
  grafana_instance_load "$__inst" || return $?
  grafana_require_jq || return $?
  __raw=$(grafana_http_get "${GFTB_I_URL}/api/org/users") || return $?
  if [ "$__json" = "1" ]; then
    printf '%s' "$__raw" | jq -c '[.[] | {userId:.userId, login:.login, email:.email, role:.role}]'
  else
    printf 'USER_ID\tLOGIN\tEMAIL\tROLE\n'
    printf '%s' "$__raw" | jq -r '.[] | "\(.userId)\t\(.login)\t\(.email)\t\(.role)"'
  fi
  return 0
}

gftb_cmd users "列出当前组织用户（只读）" "users [-i INSTANCE] [--json]" \
  --group "巡检与诊断" --risk low
