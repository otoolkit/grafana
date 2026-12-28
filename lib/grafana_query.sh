#!/usr/bin/env bash
#
# grafana_query.sh —— Grafana 领域辅助层：实例装载、Bearer 凭证安全请求、JSON 解析。

grafana_which() {
  local __t=${1:-} __base="" __cand=""
  [ -n "$__t" ] || return 1
  case "$__t" in
    */*) [ -x "$__t" ] && { printf '%s\n' "$__t"; return 0; }; return 1 ;;
  esac
  for __base in "${OTOOLKIT_DEPS_DIR:-}" "${GFTB_HOME:-}/deps" "$(grafana_conf GFTB_DEPS_DIR "")"; do
    [ -n "$__base" ] || continue
    __cand="$__base/bin/$__t"
    if [ -x "$__cand" ]; then printf '%s\n' "$__cand"; return 0; fi
  done
  __cand=$(command -v "$__t" 2>/dev/null) || __cand=""
  if [ -n "$__cand" ]; then printf '%s\n' "$__cand"; return 0; fi
  return 1
}

grafana_instance_load() {
  local __want=${1:-} __cur="" __name="" __file=""
  if [ -n "$__want" ]; then __name="$__want"; else
    __cur=$(grafana_instance_current 2>/dev/null) || { log_error "未设置当前实例（grafanatoolbox instance use NAME）"; return "$SK_PRECOND"; }
    __name="$__cur"
  fi
  __file=$(grafana_instance_file "$__name") || { log_error "实例名非法: $__name"; return "$SK_USAGE"; }
  [ -r "$__file" ] || { log_error "实例不存在: $__name"; return "$SK_PRECOND"; }
  GFTB_I_NAME="$__name"
  GFTB_I_FILE="$__file"
  GFTB_I_URL=$(grafana_profile_get "$__file" GFTB_URL "http://127.0.0.1:3000")
  GFTB_I_URL=${GFTB_I_URL%/}
  GFTB_I_CRED=$(grafana_profile_get "$__file" GFTB_CREDENTIAL_FILE "")
  GFTB_I_ENV=$(grafana_profile_get "$__file" GFTB_ENV "")
  return 0
}

# grafana_http_get URL —— Grafana HTTP API；Token 通过 curl --config 临时文件传入，不进命令行参数/日志
grafana_http_get() {
  local __url=${1:-} __bin="" __cfg="" __token="" __out="" __rc=0
  [ -n "$__url" ] || return "$SK_USAGE"
  __bin=$(grafana_which "$(grafana_conf GFTB_CLIENT curl)") || { log_error "缺少工具: curl"; return "$SK_PRECOND"; }
  local __auth=""
  if [ -n "${GFTB_I_CRED:-}" ]; then
    [ -r "$GFTB_I_CRED" ] || { log_error "凭证文件不可读: $GFTB_I_CRED"; return "$SK_PRECOND"; }
    __token=$(head -n 1 "$GFTB_I_CRED" 2>/dev/null | tr -d '\r\n')
    case "$__token" in
      '' | *\"* | *$'\n'*) log_error "凭证文件格式无效"; return "$SK_PRECOND" ;;
    esac
    # 第一行含冒号视为 user:password → Basic 认证（Server Admin 的 orgs 等接口需要）；
    # 否则按 Bearer Token 处理。
    case "$__token" in
      *:*)
        if ! __auth=$(printf '%s' "$__token" | base64 2>/dev/null | tr -d '\r\n'); then
          log_error "缺少 base64，无法生成 Basic 认证头"
          return "$SK_PRECOND"
        fi
        __auth="Authorization: Basic $__auth"
        ;;
      *) __auth="Authorization: Bearer $__token" ;;
    esac
  fi
  if [ -n "$__auth" ]; then
    __cfg=$(mktemp "${TMPDIR:-/tmp}/gftb-curl.XXXXXX") || return "$SK_ERR"
    chmod 600 "$__cfg"
    printf 'header = "%s"\n' "$__auth" >"$__cfg"
    __out=$(run_timeout "${GFTB_QUERY_TIMEOUT:-10}" "$__bin" -fsS --max-time 8 --config "$__cfg" "$__url" 2>/dev/null) || __rc=$?
    rm -f "$__cfg"
  else
    __out=$(run_timeout "${GFTB_QUERY_TIMEOUT:-10}" "$__bin" -fsS --max-time 8 "$__url" 2>/dev/null) || __rc=$?
  fi
  [ "$__rc" -eq 0 ] || { log_error "Grafana 请求失败: ${__url}（rc=${__rc}）"; return "$SK_NET"; }
  printf '%s' "$__out"
  return 0
}

grafana_require_jq() {
  if ! grafana_which jq >/dev/null 2>&1; then
    log_error "缺少工具: jq（可通过 deps base 依赖包安装）"
    return "$SK_PRECOND"
  fi
  return 0
}
