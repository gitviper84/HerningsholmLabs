#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
case "${1:-}" in
  rettigheder) folder=01_apache_rettigheder ;;
  porte) folder=02_port ;;
  konfiguration) folder=03_konfiguration ;;
  *) printf 'Brug: bash test.sh {rettigheder|porte|konfiguration}\n' >&2; exit 2 ;;
esac
command -v curl >/dev/null || { echo 'Installer curl paa Ubuntu Server for at teste.' >&2; exit 2; }
compose=(docker compose -p "h1_${folder}" -f "labs/$folder/compose.yaml")
if [[ "$folder" == '01_apache_rettigheder' ]]; then
  root=/srv/demo
  cases=(ok forkert-gruppe forkert-mappe forkert-fil alt-for-aaben)
  passed=0
  temp="$(mktemp)"
  trap 'rm -f -- "$temp"' EXIT
  echo 'Apache og rettigheder: test af fem sider'
  for item in "${cases[@]}"; do
    code=''
    if code="$(curl --silent --show-error --connect-timeout 3 --max-time 8 -o "$temp" -w '%{http_code}' "http://127.0.0.1:8088/${item}/" 2>/dev/null)"; then
      if [[ "$code" == '200' ]] && grep -Fq "<h1>${item}: siden virker!</h1>" "$temp"; then
        http_ok=1
      else
        http_ok=0
      fi
    else
      http_ok=0
    fi
    dir_mode="$("${compose[@]}" exec -T -u root web stat -c '%a %U:%G' "$root/$item" 2>/dev/null || true)"
    file_mode="$("${compose[@]}" exec -T -u root web stat -c '%a %U:%G' "$root/$item/index.html" 2>/dev/null || true)"
    if (( http_ok )) && [[ "$dir_mode" == '750 root:www-data' ]] && [[ "$file_mode" == '640 root:www-data' ]]; then
      echo "OK    $item"
      ((passed += 1))
    else
      echo "FEJL  $item (HTTP, ejer, gruppe eller rettigheder skal undersøges)"
    fi
  done
  printf 'Resultat: %s ud af 5 tests bestået.\n' "$passed"
  if (( passed == 5 )); then
    echo 'Alle fem tests er bestået, både HTTP og rettigheder.'
  else
    echo 'Undersøg fejlene og kør testen igen.'
    exit 1
  fi
elif [[ "$folder" == '02_port' ]]; then
  if curl --silent --fail --show-error --connect-timeout 3 --max-time 8 'http://127.0.0.1:8092/' | grep -Fq '<h1>Lab 02: Porttest</h1>'; then
    echo 'OK: Port 8092 og korrekt hjemmeside virker.'
  else
    echo 'FEJL: Webserveren svarer ikke som forventet på port 8092.' >&2
    exit 1
  fi
else
  if curl --silent --fail --show-error --connect-timeout 3 --max-time 8 'http://127.0.0.1:8093/' | grep -Fq '<h1>Lab 03: Apache konfiguration</h1>'; then
    echo 'OK: Apache starter og viser den rigtige hjemmeside på port 8093.'
  else
    echo 'FEJL: Apache eller hjemmesiden fungerer ikke som forventet.' >&2
    exit 1
  fi
fi
