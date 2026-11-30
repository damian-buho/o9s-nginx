#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 Damián Búho <damian.buho@proton.me>
#
# SPDX-License-Identifier: MIT

# Resolve `auto` worker file and connection limits against the hard open-file limit

set -euo pipefail

_wl_hard="$(ulimit -Hn)"
[[ "${_wl_hard}" == unlimited ]] && _wl_hard=1048576
if [[ "${O9S_NGINX_WORKER_RLIMIT_NOFILE:-auto}" == auto ]]
then
  export O9S_NGINX_WORKER_RLIMIT_NOFILE=$(( _wl_hard < 8192 ? _wl_hard : 8192 ))
fi
if [[ "${O9S_NGINX_WORKER_CONNECTIONS:-auto}" == auto ]]
then
  export O9S_NGINX_WORKER_CONNECTIONS=$(( O9S_NGINX_WORKER_RLIMIT_NOFILE / 2 < 4096 ? O9S_NGINX_WORKER_RLIMIT_NOFILE / 2 : 4096 ))
fi
b19-log debug "WORKER_LIMITS" "hard=${_wl_hard} rlimit_nofile=${O9S_NGINX_WORKER_RLIMIT_NOFILE} connections=${O9S_NGINX_WORKER_CONNECTIONS}"
unset _wl_hard
