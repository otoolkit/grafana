#!/usr/bin/env bash
# grafana 0.3.0 测试：datasource-health / export / permissions（mock curl）。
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
url=""
prev=""
for a in "$@"; do
  case "$a" in http://*|https://*) url="$a" ;; esac
  prev="$a"
done
case "$url" in
  */api/datasources/uid/prom1/health) printf '%s\n' '{"status":"OK","message":"Data source is working"}' ;;
  */api/datasources/uid/kylin-insights/health) printf '%s\n' '{"status":"OK","message":"Kylin datasource works"}' ;;
  */api/datasources) printf '%s\n' '[{"id":1,"name":"Prometheus","type":"prometheus","url":"http://127.0.0.1:9090","uid":"prom1","isDefault":true,"password":"gsecret"},{"id":2,"name":"Kylin Insights","type":"kylin-kylin-insights-datasource","url":"","uid":"kylin-insights","isDefault":false}]' ;;
  */api/dashboards/uid/dash1) printf '%s\n' '{"meta":{"slug":"node-overview"},"dashboard":{"uid":"dash1","title":"Node Overview","panels":[{"id":1},{"id":2}]}}' ;;
  */api/org/users) printf '%s\n' '[{"userId":1,"login":"admin","email":"admin@example.com","role":"Admin"},{"userId":2,"login":"editor","email":"e@example.com","role":"Editor"},{"userId":3,"login":"viewer","email":"v@example.com","role":"Viewer"}]' ;;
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

out=$("$ENTRY" datasource-health Prometheus --json 2>/dev/null)
assert_contains "$out" '"status":"OK"' "datasource-health status"
assert_contains "$out" '"uid":"prom1"' "datasource-health uid"
out=$("$ENTRY" datasource-health "Kylin Insights" --json 2>/dev/null)
assert_exit_code 0 "$ENTRY" datasource-health "Kylin Insights" --json
assert_contains "$out" '"uid":"kylin-insights"' "datasource-health accepts display name with space"
assert_contains "$out" '"name":"Kylin Insights"' "datasource-health echoes spaced name"
assert_exit_code 2 "$ENTRY" datasource-health 'bad;name'
assert_exit_code 3 "$ENTRY" datasource-health missing

out=$("$ENTRY" export dash1 --json 2>/dev/null)
assert_contains "$out" '"title":"Node Overview"' "export title"
assert_contains "$out" '"panels":2' "export panels"
out=$("$ENTRY" export dash1 -o "$WORK/dash.json" 2>/dev/null)
assert_contains "$out" "exported:" "export writes file"
assert_contains "$(cat "$WORK/dash.json")" '"title": "Node Overview"' "export file content"
out=$("$ENTRY" export dash1 2>/dev/null)
assert_contains "$out" '"title": "Node Overview"' "export stdout json"
assert_exit_code 2 "$ENTRY" export 'bad;uid'

out=$("$ENTRY" permissions --json 2>/dev/null)
assert_contains "$out" '"users":3' "permissions users"
assert_contains "$out" '"admins":1' "permissions admins"
assert_contains "$out" '"editors":1' "permissions editors"
assert_contains "$out" '"viewers":1' "permissions viewers"
assert_contains "$out" '"admin_logins":["admin"]' "permissions admin logins"
assert_not_contains "$out" "gsecret" "permissions no secret"
