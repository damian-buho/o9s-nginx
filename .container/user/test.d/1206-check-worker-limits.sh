#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 Damián Búho <damian.buho@proton.me>
#
# SPDX-License-Identifier: MIT

# Lock worker limits: auto fits the hard open-file limit, an explicit value wins.

set -eou pipefail

SCRIPT=/entrypoint.d/0710-compute-worker-limits.sh

for CASE in 'auto auto 8193 8192 4096' 'auto auto 8192 8192 4096' 'auto auto 8191 8191 4095' 'auto auto 1024 1024 512' '2048 auto 1024 2048 1024' 'auto 100 1024 1024 100'
do
  read -r RLIMIT CONNS HARD WANT_RLIMIT WANT_CONNS <<<"${CASE}"
  if [[ "$(ulimit -Hn)" != unlimited ]] && (( HARD > $(ulimit -Hn) ))
  then
    echo "skip hard=${HARD}: this shell's hard limit is $(ulimit -Hn) and cannot rise"
    continue
  fi
  GOT="$(
    ulimit -Sn "${HARD}"
    ulimit -Hn "${HARD}"
    O9S_NGINX_WORKER_RLIMIT_NOFILE="${RLIMIT}" O9S_NGINX_WORKER_CONNECTIONS="${CONNS}"
    # shellcheck source=/dev/null
    . "${SCRIPT}"
    echo "${O9S_NGINX_WORKER_RLIMIT_NOFILE} ${O9S_NGINX_WORKER_CONNECTIONS}"
  )"
  if [[ "${GOT}" != "${WANT_RLIMIT} ${WANT_CONNS}" ]]
  then
    echo "FATAL: rlimit=${RLIMIT} connections=${CONNS} hard=${HARD} gave '${GOT}', want '${WANT_RLIMIT} ${WANT_CONNS}'" >&2
    exit 1
  fi
  echo "rlimit=${RLIMIT} connections=${CONNS} hard=${HARD} resolves to ${GOT}"
done
