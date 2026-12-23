#!/usr/bin/env bash
#
# permissions 子命令：组织用户与角色权限审计（只读）。

cmd_permissions() {
  local __inst="" __json=0 __raw="" __summary=""
  cli_opt_init
  cli_opt __inst --instance -i 1
  cli_opt __json --json
  cli_opts "$@" || return $?
  app_conf_load || return $?
  grafana_instance_load "$__inst" || return $?
  grafana_require_jq || return $?
  __raw=$(grafana_http_get "${GFTB_I_URL}/api/org/users") || return $?
  __summary=$(printf '%s' "$__raw" | jq -c --arg inst "$GFTB_I_NAME" '
    . as $u |
    {
      instance: $inst,
      users: ($u | length),
      admins: ([$u[] | select(.role == "Admin")] | length),
      editors: ([$u[] | select(.role == "Editor")] | length),
      viewers: ([$u[] | select(.role == "Viewer")] | length),
      admin_logins: [$u[] | select(.role == "Admin") | .login]
    }')
  if [ "$__json" = "1" ]; then
    printf '%s\n' "$__summary"
  else
    printf '%s\n' "$__summary" | jq -r '"instance: \(.instance)\nusers: \(.users)\nadmins: \(.admins)\neditors: \(.editors)\nviewers: \(.viewers)\nadmin_logins: \(.admin_logins | join(","))"'
  fi
  return 0
}

gftb_cmd permissions "组织用户与角色权限审计（只读）" "permissions [-i INSTANCE] [--json]" \
  --group "安全审计" --risk low
