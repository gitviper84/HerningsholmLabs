#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
case "${1:-}" in
  rettigheder) folder=01_apache_rettigheder ;;
  porte) folder=02_port ;;
  konfiguration) folder=03_konfiguration ;;
  *) printf 'Brug: bash start.sh {rettigheder|porte|konfiguration}\n' >&2; exit 2 ;;
esac
command -v docker >/dev/null || { echo 'Docker er ikke installeret.' >&2; exit 2; }
docker compose version >/dev/null || { echo 'Docker Compose mangler.' >&2; exit 2; }
proj="h1_${folder}"
docker compose -p "$proj" -f "labs/$folder/compose.yaml" up -d --build
printf '\nLab startforsøgt. Undersøg eventuelle fejl med docker compose logs og docker compose ps.\n'
