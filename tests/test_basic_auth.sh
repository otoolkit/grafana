#!/usr/bin/env bash
# 凭证文件第一行 user:password 时使用 Basic 认证（Server Admin 接口 orgs 需要）。
set -u
. "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/test_helper.sh"

ENTRY="$TEST_ROOT/bin/grafanatoolbox"
WORK=$(mktemp -d "${TEST_TMP_ROOT}/graf-basic.XXXXXX")
export HOME="$WORK/home"
mkdir -p "$HOME" "$WORK/bin"
export GFTB_LOG_DIR="$WORK/logs"
export FAKE_LOG="$WORK/curl.log"
: >"$FAKE_LOG"

cat >"$WORK/bin/fake-curl" <<'SH'
#!/usr/bin/env bash
printf 'ARGS:%s\n' "$*" >>"${FAKE_LOG:?}"
cfg=""; url=""; prev=""
for a in "$@"; do
  [ "$prev" = "--config" ] && cfg="$a"
  case "$a" in http://*|https://*) url="$a" ;; esac
  prev="$a"
done
if [ -n "$cfg" ] && [ -r "$cfg" ]; then
  if grep -q 'Authorization: Basic YWRtaW46c2VjcmV0MTIz' "$cfg" 2>/dev/null; then
    printf 'CFG_BASIC=1\n' >>"${FAKE_LOG:?}"
  fi
fi
case "$url" in
  */api/orgs) printf '[{"id":1,"name":"Main Org."}]\n' ;;
  *) printf '{}\n' ;;
esac
SH
chmod +x "$WORK/bin/fake-curl"
export GFTB_CLIENT="$WORK/bin/fake-curl"

printf 'admin:secret123\n' > "$WORK/basic.cred"
chmod 600 "$WORK/basic.cred"
assert_exit_code 0 "$ENTRY" instance add basic --url http://127.0.0.1:3000 --credential-file "$WORK/basic.cred"
assert_exit_code 0 "$ENTRY" instance use basic

out=$("$ENTRY" orgs --json 2>/dev/null)
assert_exit_code 0 "$ENTRY" orgs --json
assert_contains "$out" '"name":"Main Org."' "orgs lists org with basic auth"
log=$(cat "$FAKE_LOG")
assert_contains "$log" "--config" "basic auth uses curl config"
assert_contains "$log" "CFG_BASIC=1" "basic header is base64 user:password"
assert_not_contains "$log" "secret123" "password never appears in argv/log"
assert_not_contains "$log" "admin:secret123" "raw basic credential never appears in argv/log"
