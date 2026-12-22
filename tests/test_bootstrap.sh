#!/usr/bin/env bash
# 基础层：只 source bootstrap.sh 就能拿到领域 API 与注册表 API。
set -u
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/test_helper.sh"

out=$(bash -c 'set -eu; . "$1/lib/bootstrap.sh"; declare -F grafana_conf >/dev/null; declare -F gftb_cmd >/dev/null; declare -F grafana_instance_file >/dev/null; printf ok' _ "$TEST_ROOT" 2>/dev/null)
assert_eq "ok" "$out" "bootstrap exposes grafana_* and gftb_* APIs"

out=$(bash -c 'set -eu; . "$1/lib/bootstrap.sh"; grafana_conf GFTB_LOG_DIR "fallback"' _ "$TEST_ROOT" 2>/dev/null)
assert_eq "fallback" "$out" "grafana_conf falls back to default"
