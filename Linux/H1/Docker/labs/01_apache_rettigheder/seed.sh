#!/bin/sh
set -eu
# Opretter starttilstand i den navngivne Docker volume ved første start.
root=/srv/demo
mkdir -p "$root"/ok "$root"/forkert-gruppe "$root"/forkert-mappe "$root"/forkert-fil "$root"/alt-for-aaben
cat > "$root/index.html" <<'HTML'
<!doctype html>
<html lang="da"><head><meta charset="utf-8"><title>Apache og rettigheder</title>
<style>body{font:18px system-ui;max-width:780px;margin:3rem auto;line-height:1.55;padding:0 1rem}li{margin:1rem 0}</style></head>
<body><h1>Apache: Find fejlen</h1><p>En side virker korrekt. Tre sider giver HTTP 403. En side virker, men er usikkert sat op.</p>
<ol>
<li><a href="/ok/">OK: Korrekt opsaetning</a></li>
<li><a href="/forkert-gruppe/">Fejl 1: En side virker ikke</a></li>
<li><a href="/forkert-mappe/">Fejl 2: En side virker ikke</a></li>
<li><a href="/forkert-fil/">Fejl 3: En side virker ikke</a></li>
<li><a href="/alt-for-aaben/">Fejl 4: Siden virker, men er den sikker?</a></li>
</ol><p>Find årsagerne og kør testscriptet. I skal have fem beståede tests.</p></body></html>
HTML
for folder in ok forkert-gruppe forkert-mappe forkert-fil alt-for-aaben; do
  cat > "$root/$folder/index.html" <<HTML
<!doctype html><html lang="da"><head><meta charset="utf-8"><title>$folder</title></head>
<body><h1>${folder}: siden virker!</h1><p>Apache kan nu laese filen.</p></body></html>
HTML
done
chown -R root:www-data "$root"
chmod 755 "$root"
chmod 644 "$root/index.html"
chmod 750 "$root"/ok "$root"/forkert-gruppe "$root"/forkert-mappe "$root"/forkert-fil "$root"/alt-for-aaben
chmod 640 "$root"/ok/index.html "$root"/forkert-gruppe/index.html "$root"/forkert-mappe/index.html "$root"/forkert-fil/index.html "$root"/alt-for-aaben/index.html
# Bevidste fejl til undervisning
chgrp -R apache_demo_lukket "$root/forkert-gruppe"
chmod 740 "$root/forkert-mappe"
chmod 600 "$root/forkert-fil/index.html"
chmod 777 "$root/alt-for-aaben"
chmod 666 "$root/alt-for-aaben/index.html"
printf '%s\n' 'lab_01_seeded' > "$root/.initialized"
chmod 600 "$root/.initialized"
