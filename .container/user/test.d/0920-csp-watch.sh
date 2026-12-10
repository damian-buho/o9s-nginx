#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 Damián Búho <damian.buho@proton.me>
#
# SPDX-License-Identifier: MIT

# Lock the policy watch: arming never reloads, a staged swap reloads once, a
# token edit alone never reloads ahead of the swap, a flat token or _redirects edit reloads.
set -eou pipefail

WORKDIR="$(mktemp --directory)"
trap 'rm --recursive --force "${WORKDIR}"' EXIT

mkdir -p "${WORKDIR}/bin" "${WORKDIR}/state" "${WORKDIR}/parent/real1" "${WORKDIR}/parent/real2" "${WORKDIR}/csp" "${WORKDIR}/flat"
export PATH="${WORKDIR}/bin:${PATH}"
export MARKER="${WORKDIR}/calls.txt"
export B19_HOME="${WORKDIR}"
export B19_RUNTIME_PATH="${WORKDIR}/run-staged"  # own b19-exec claims: the container's csp-watch keeps its name

cat > "${WORKDIR}/bin/parallel-j2" <<'EOF'
#!/usr/bin/env bash
echo "render $1" >> "${MARKER}"
EOF
cat > "${WORKDIR}/bin/nginx" <<'EOF'
#!/usr/bin/env bash
echo "nginx $*" >> "${MARKER}"
if [ "${1}" = "-t" ]; then
  if [ "${NGINX_TEST_OK:-Y}" = "Y" ]; then
    echo "nginx: configuration file test is successful"
    exit 0
  fi
  echo "nginx: configuration file test failed" >&2
  exit 1
fi
if [ "${1}" = "-s" ]; then
  echo "policy ${O9S_NGINX_CSP_SCRIPT_SRC:-}" >> "${MARKER}"
fi
exit 0
EOF
chmod +x "${WORKDIR}/bin/parallel-j2" "${WORKDIR}/bin/nginx"

b19-log() { printf '%s %s %s\n' "$1" "$2" "${3:-}"; }
# Polls until an inotifywait on $1 holds a watch: the watcher has taken its baseline and armed
wait_armed() {
  local deadline=$((SECONDS + 60)) proc
  while [ "${SECONDS}" -lt "${deadline}" ]; do
    for proc in /proc/[0-9]*; do
      [ "$(cat "${proc}/comm" 2>/dev/null)" = "inotifywait" ] || continue
      grep --quiet --no-messages --text --fixed-strings "$1" "${proc}/cmdline" || continue
      if grep --quiet --no-messages '^inotify wd:' "${proc}"/fdinfo/*; then
        echo "armed: ${proc#/proc/} watches $1 after ${SECONDS}s"
        return 0
      fi
    done
    sleep 0.2
  done
  echo "FATAL: no inotify watch on $1 within 60s" >&2
  exit 1
}
# shellcheck disable=SC2059 # stub replays the gettext format contract
_p() { printf -- "$1" "${@:2}"; }

mkdir --parents "${B19_RUNTIME_PATH}"
echo "$$" > "${B19_RUNTIME_PATH}/nginx.pid"

ln -s "real1" "${WORKDIR}/parent/link"
echo "one" > "${WORKDIR}/parent/real1/page.html"
echo "'sha256-AAA='" > "${WORKDIR}/csp/script-src.txt"

export O9S_NGINX_CSP_SCRIPT_SRC="'self'"
export O9S_NGINX_CSP_DIR="${WORKDIR}/csp"
export O9S_NGINX_PUBLIC_PATH="${WORKDIR}/parent/link"
export O9S_NGINX_CSP_WATCH_ENABLED=Y
export O9S_NGINX_CSP_WATCH_INTERVAL=1
export O9S_NGINX_CSP_WATCH_DEBOUNCE=1

# shellcheck source=/dev/null
. /entrypoint.d/0900-csp-hashes.sh
# shellcheck source=/dev/null
. /entrypoint.d/0920-csp-watch.sh
trap 'b19-exec --stop csp-watch || true; trap - HUP; rm --recursive --force "${WORKDIR}"' EXIT

wait_armed "${WORKDIR}/parent"
if [ -f "${MARKER}" ]; then
  echo "FATAL: watcher reloaded at arm time instead of baselining" >&2
  exit 1
fi

echo "'sha256-BBB='" > "${WORKDIR}/csp/script-src.txt"
sleep 3
if [ -f "${MARKER}" ]; then
  echo "FATAL: token edit reloaded ahead of the staged swap" >&2
  exit 1
fi

ln -s "real2" "${WORKDIR}/parent/link.new"
mv -T "${WORKDIR}/parent/link.new" "${WORKDIR}/parent/link"

deadline=$((SECONDS + 15))
while ! grep --quiet --fixed-strings "nginx -s reload" "${MARKER}" 2>/dev/null && [ "${SECONDS}" -lt "${deadline}" ]; do
  sleep 1
done
if ! grep --quiet --fixed-strings "nginx -s reload" "${MARKER}" 2>/dev/null; then
  echo "FATAL: staged swap did not trigger a reload" >&2
  exit 1
fi
if ! grep --quiet --fixed-strings "policy 'self' 'sha256-BBB='" "${MARKER}" 2>/dev/null; then
  echo "FATAL: reload served stale tokens" >&2
  exit 1
fi

reloads="$(grep --count --fixed-strings "nginx -s reload" "${MARKER}" || true)"
sleep 3
if [ "$(grep --count --fixed-strings "nginx -s reload" "${MARKER}" || true)" != "${reloads}" ]; then
  echo "FATAL: settled state kept reloading" >&2
  exit 1
fi

if ! b19-exec --stop csp-watch; then
  echo "FATAL: staged watcher did not stop" >&2
  exit 1
fi
trap - HUP

rm -f "${MARKER}"
export O9S_NGINX_PUBLIC_PATH="${WORKDIR}/flat"
export B19_RUNTIME_PATH="${WORKDIR}/run-flat"  # flat watcher claims its own dir, like the staged one
mkdir --parents "${B19_RUNTIME_PATH}"
echo "$$" > "${B19_RUNTIME_PATH}/nginx.pid"

# shellcheck source=/dev/null
. /entrypoint.d/0920-csp-watch.sh
trap 'b19-exec --stop csp-watch || true; trap - HUP; rm --recursive --force "${WORKDIR}"' EXIT

wait_armed "${WORKDIR}/flat"
if [ -f "${MARKER}" ]; then
  echo "FATAL: flat watcher reloaded at arm time" >&2
  exit 1
fi

echo "'sha256-CCC='" > "${WORKDIR}/csp/script-src.txt"

deadline=$((SECONDS + 15))
while ! grep --quiet --fixed-strings "nginx -s reload" "${MARKER}" 2>/dev/null && [ "${SECONDS}" -lt "${deadline}" ]; do
  sleep 1
done
if ! grep --quiet --fixed-strings "nginx -s reload" "${MARKER}" 2>/dev/null; then
  echo "FATAL: flat token edit did not trigger a reload" >&2
  exit 1
fi
if ! grep --quiet --fixed-strings "policy 'self' 'sha256-CCC='" "${MARKER}" 2>/dev/null; then
  echo "FATAL: flat reload served stale tokens" >&2
  exit 1
fi

reloads="$(grep --count --fixed-strings "nginx -s reload" "${MARKER}" || true)"
echo "/old/ /new/" > "${WORKDIR}/flat/_redirects"
deadline=$((SECONDS + 15))
while [ "$(grep --count --fixed-strings "nginx -s reload" "${MARKER}" || true)" = "${reloads}" ] && [ "${SECONDS}" -lt "${deadline}" ]; do
  sleep 1
done
if [ "$(grep --count --fixed-strings "nginx -s reload" "${MARKER}" || true)" = "${reloads}" ]; then
  echo "FATAL: flat _redirects edit did not trigger a reload" >&2
  exit 1
fi
