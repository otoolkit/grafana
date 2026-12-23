#!/usr/bin/env bash
# grafana 领域命令测试：mock curl + fixtures；验证 JSON 契约、脱敏与凭证安全。
set -u
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/test_helper.sh"

ENTRY="$TEST_ROOT/bin/grafanatoolbox"
WORK=$(tmpdir)
export HOME="$WORK/home"
mkdir -p "$HOME" "$WORK/bin"
export GFTB_LOG_DIR="$WORK/logs"
export FAKE_LOG="$WORK/curl.log"
: >"$FAKE_LOG"

cat >"$WORK/bin/fake-curl" <<'SH'
#!/usr/bin/env bash
printf 'ARGS:%s\n' "$*" >>"$FAKE_LOG"
cfg=""
url=""
prev=""
for a in "$@"; do
  [ "$prev" = "--config" ] && cfg="$a"
  case "$a" in http://*|https://*) url="$a" ;; esac
  prev="$a"
done
if [ -n "$cfg" ] && grep -q '^header = "Authorization: Bearer ' "$cfg" 2>/dev/null; then
  printf 'AUTH=1\n' >>"$FAKE_LOG"
fi
case "$url" in
  */api/health) printf '%s\n' '{"commit":"abc123","database":"ok","version":"12.0.0"}' ;;
  */api/datasources) printf '%s\n' '[{"id":1,"name":"Prometheus","type":"prometheus","url":"http://127.0.0.1:9090","uid":"prom1","isDefault":true,"password":"gsecret","basicAuthPassword":"gsecret"}]' ;;
  */api/search*) printf '%s\n' '[{"uid":"dash1","title":"Node Overview","folderTitle":"Infra","url":"/d/dash1/node-overview","starred":true}]' ;;
  */api/v1/provisioning/alert-rules) printf '%s\n' '[{"uid":"rule1","title":"High CPU","ruleGroup":"node","folderUID":"fold1","provenance":""}]' ;;
  */api/org/users) printf '%s\n' '[{"userId":1,"login":"admin","email":"admin@example.com","role":"Admin"}]' ;;
  */api/orgs) printf '%s\n' '[{"id":1,"name":"Main Org."}]' ;;
  */api/folders*) printf '%s\n' '[{"uid":"fold1","title":"Infra"}]' ;;
  *) printf '{"message":"not found"}\n'; exit 22 ;;
esac
SH
chmod +x "$WORK/bin/fake-curl"
export GFTB_CLIENT="$WORK/bin/fake-curl"
TOKEN="$WORK/token"
printf 'fake-graf-token\n' >"$TOKEN"
chmod 600 "$TOKEN"

assert_exit_code 0 "$ENTRY" instance add demo --url http://127.0.0.1:3000 --credential-file "$TOKEN"
assert_exit_code 0 "$ENTRY" instance use demo

out=$("$ENTRY" status --json 2>/dev/null)
assert_contains "$out" '"database":"ok"' "status database"
assert_contains "$out" '"version":"12.0.0"' "status version"

out=$("$ENTRY" datasources --json 2>/dev/null)
assert_contains "$out" '"name":"Prometheus"' "datasources name"
assert_not_contains "$out" "gsecret" "datasources no password"
assert_not_contains "$out" "password" "datasources no password field"

out=$("$ENTRY" dashboards --json 2>/dev/null)
assert_contains "$out" '"uid":"dash1"' "dashboards uid"
assert_contains "$out" '"title":"Node Overview"' "dashboards title"

out=$("$ENTRY" rules --json 2>/dev/null)
assert_contains "$out" '"title":"High CPU"' "rules title"

out=$("$ENTRY" orgs --json 2>/dev/null)
assert_contains "$out" '"name":"Main Org."' "orgs name"

out=$("$ENTRY" users --json 2>/dev/null)
assert_contains "$out" '"login":"admin"' "users login"

out=$("$ENTRY" folders --json 2>/dev/null)
assert_contains "$out" '"title":"Infra"' "folders title"

out=$("$ENTRY" related --json 2>/dev/null)
assert_contains "$out" '"cli":"prometheustoolbox"' "related prometheus"

assert_not_contains "$(cat "$FAKE_LOG")" "fake-graf-token" "token not in argv/log"
assert_contains "$(cat "$FAKE_LOG")" "AUTH=1" "auth header via config file"
assert_exit_code 3 "$ENTRY" status -i no-such
assert_exit_code 2 "$ENTRY" dashboards --limit abc
