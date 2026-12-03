#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
case "${1:-}" in
  rettigheder) folder=01_apache_rettigheder ;;
  porte) folder=02_port ;;
  konfiguration) folder=03_konfiguration ;;
  *) printf 'Brug: bash reset.sh {rettigheder|porte|konfiguration}\n' >&2; exit 2 ;;
esac
printf 'Nulstilling vil slette data i Dockerprojektet %s.\n' "h1_${folder}"
read -r -p 'Skriv NULSTIL for at fortsætte: ' answer
[[ "$answer" == 'NULSTIL' ]] || { echo 'Afbrudt'; exit 0; }
docker compose -p "h1_${folder}" -f "labs/$folder/compose.yaml" down --volumes --remove-orphans
echo 'Labbet er nulstillet. Brug bash start.sh for at starte på ny.'
