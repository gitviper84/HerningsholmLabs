#!/bin/sh
set -eu
cd "$(dirname "$0")"
umask 077
export LAB_UID="$(id -u)" LAB_GID="$(id -g)"
case "${1:-}" in
  up)
    test ! -L .lab_state
    mkdir -p .lab_state
    chmod 0700 .lab_state
    if [ ! -e .lab_state/student ] && [ ! -e .lab_state/student.pub ]; then
      ssh-keygen -q -t ed25519 -N '' -f .lab_state/student
    fi
    test -f .lab_state/student && test ! -L .lab_state/student
    test -f .lab_state/student.pub && test ! -L .lab_state/student.pub
    chmod 0600 .lab_state/student
    chmod 0644 .lab_state/student.pub
    docker compose --profile tools build
    docker compose up -d --wait target
    ;;
  scan)
    docker compose run --rm analyst nmap -Pn -sT -sV -p 2222 target
    ;;
  ssh)
    shift
    docker compose run --rm analyst ssh -i /keys/student -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/tmp/known_hosts -p 2222 student@target "$@"
    ;;
  logs) docker compose logs target ;;
  down) docker compose down ;;
  *) echo "Usage: sh lab.sh up|scan|ssh [command]|logs|down" >&2; exit 2 ;;
esac
