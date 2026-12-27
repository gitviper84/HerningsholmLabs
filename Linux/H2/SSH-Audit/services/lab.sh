#!/bin/sh
set -eu
cd "$(dirname "$0")"
umask 077
export LAB_UID="$(id -u)" LAB_GID="$(id -g)"
prepare() {
  test ! -L .lab_state
  mkdir -p .lab_state
  chmod 0700 .lab_state
  for f in admin_password student_password pgpass; do test ! -L ".lab_state/$f"; done
  if [ ! -e .lab_state/admin_password ] && [ ! -e .lab_state/student_password ] && [ ! -e .lab_state/pgpass ]; then
    od -An -N24 -tx1 /dev/urandom | tr -d ' \n' > .lab_state/admin_password
    od -An -N24 -tx1 /dev/urandom | tr -d ' \n' > .lab_state/student_password
    printf 'database:5432:lab:student:%s\n' "$(cat .lab_state/student_password)" > .lab_state/pgpass
  fi
  test -s .lab_state/admin_password && test -s .lab_state/student_password && test -s .lab_state/pgpass
  chmod 0600 .lab_state/admin_password .lab_state/pgpass
  # The database process reads this through its own bind; host directory stays 0700.
  chmod 0444 .lab_state/student_password
}
case "${1:-}" in
  up)
    export LAB_PROFILE="${2:-baseline}"
    case "$LAB_PROFILE" in baseline|hardened) ;; *) exit 2 ;; esac
    prepare
    docker compose --profile tools build
    docker compose up -d --wait --force-recreate web database
    ;;
  scan)
    docker compose run --rm analyst nmap -Pn -sT --host-timeout 20s -p 8080,5432 web database
    ;;
  web)
    shift
    docker compose run --rm analyst curl -i "http://web:8080/${1:-}"
    ;;
  sql)
    shift
    docker compose run --rm analyst psql -w -h database -U student -d lab "$@"
    ;;
  down) docker compose down ;;
  *) echo "Usage: sh lab.sh up [baseline|hardened]|scan|web [path]|sql [psql args]|down" >&2; exit 2 ;;
esac
