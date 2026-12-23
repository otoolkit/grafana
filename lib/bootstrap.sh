#!/usr/bin/env bash
#
# bootstrap.sh —— GrafanaToolbox 基础层入口（给别人引用的唯一入口）。
# 只装配能力，不装配界面；公开 API（grafana_* / gftb_*）破坏性改动会升 GFTB_API_VERSION。

__gftb_self=${BASH_SOURCE[0]}
while [ -L "$__gftb_self" ]; do
  __gftb_linkdir=$(cd -P "$(dirname "$__gftb_self")" &>/dev/null && pwd)
  __gftb_self=$(readlink "$__gftb_self")
  case "$__gftb_self" in
    /*) ;;
    *) __gftb_self="$__gftb_linkdir/$__gftb_self" ;;
  esac
done
GFTB_ROOT="$(cd -P "$(dirname "$__gftb_self")/.." &>/dev/null && pwd)"
export GFTB_ROOT
unset __gftb_self __gftb_linkdir

GFTB_HOME="${GFTB_HOME:-$GFTB_ROOT}"
export GFTB_HOME

GFTB_API_VERSION=1
export GFTB_API_VERSION

. "$GFTB_ROOT/lib/find_shellkit.sh"
if ! load_shellkit "$GFTB_ROOT" "$GFTB_HOME"; then
  return 3 2>/dev/null || exit 3
fi

. "$GFTB_ROOT/lib/grafana.sh"
. "$GFTB_ROOT/lib/grafana_query.sh"
. "$GFTB_ROOT/lib/registry.sh"

if ! declare -F _t >/dev/null 2>&1; then
  _t() { printf '%s' "${1:-}"; }
fi
