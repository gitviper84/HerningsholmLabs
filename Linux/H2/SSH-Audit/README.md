# H2: Kort indledende SSH-simulering – CVE-2026-123158

Dette er en introduktionsøvelse på 2–3 lektioner. Start det samlede to-ugers forløb i [undervisningsplanen](COURSE.md), der også omfatter rigtig SSH, web og database.

**Scenarie:** Du er sikkerhedsmedarbejder for en fiktiv virksomhed. En ny SSH-sårbarhed er meldt ud, og tre fjernadministrationssystemer skal vurderes. Virksomheden har brug for en prioriteret beslutning, ikke blot en scanning med røde og grønne markeringer.

**Læringsmål:** Afgræns en scanning; fortolk service- og versionsfund; sammenhold installationspakke, effektiv konfiguration og leverandørinformation; skeln mellem sårbarhed, eksponering, kompenserende kontrol og mulig hændelse; dokumentér og retest afhjælpning. Arbejd i par, ca. 2–3 lektioner.

## Krav og sikker afgrænsning

Ubuntu Server fra jeres Linux-forløb med Docker Engine, Docker Compose, Git og Nmap. Internet til at hente kilde og den fastbundne Python-base første gang. Dette lab er en **simulering af SSH-inventar og revisionsbeviser**, ikke en sårbar SSH-server. De tre tjenester leverer kun en identifikationslinje og lukker forbindelsen. De implementerer hverken login, adgangskoder, shell eller reel sårbarhed. Data og logs er fiktive; ingen angrebstest på skolens net eller andre systemer.

Kør på jeres egen Ubuntu Server. Portene 2201–2203 bindes kun til loopback (127.0.0.1) på en separat Docker bridge. Labprogrammet tager ikke udgående forbindelser og har ingen loginfunktion; Docker bridge er ikke i sig selv et generelt egress-filter. Brug ikke skolens, andre elevers eller internettets IP-adresser. Ingen docker.sock, privileged container, host network eller adgang til andre projekter.

## 1. Start og afgræns

Efter den godkendte udgivelse:
```bash
git clone https://github.com/gitviper84/HerningsholmLabs.git
cd HerningsholmLabs/Linux/H2/SSH-Audit
docker compose up -d --build
docker compose ps
```

Hvis en port er optaget, stop labbet og afklar konflikten med underviseren; stop ikke andre projekter. Kør nedenstående scanning **kun** fra den Ubuntu Server, der kører labbet.

## 2. Undersøg og dokumentér

1. Notér tidspunkt, scope, tool/version og det præcise mål for scanningen.
2. Foretag en afgrænset service- og versionsscanning med Nmap, f.eks.:
   ```bash
   nmap -sT -sV -Pn -p 2201-2203 127.0.0.1 -oN scan-before.txt
   ```
3. Knyt derefter port 2201 til A, 2202 til B og 2203 til C. Hent separate simulerede revisionsbeviser:
   ```bash
   docker compose exec -T audit python /app/main.py --evidence A
   docker compose exec -T audit python /app/main.py --evidence B
   docker compose exec -T audit python /app/main.py --evidence C
   ```
4. Vurder, hvorfor et banner/versionsnummer alene ikke afgør, om en distribution er ramt. Find CVE og præcis distributionspakke i leverandørkilder, herunder rettet version for Alpine 3.24. Dokumentér kilde og dato.
5. Udarbejd et fund for hver tjeneste, også når konklusionen er 'afhjulpet' eller 'kompenserende kontrol'. Hvilken ekstra evidens ville I kræve på en rigtig server? Hvilket fund skal organisationen håndtere først? Hvilke loghændelser kræver opfølgning, og hvad kan de ikke alene bevise?

## 3. Afhjælp og retest

Undlad at ændre originalfilen `cases.json`. I `changes.json` findes to mulige *simulerede* kontrolændringer per system: `vendor_update` og `disable_password_login`. Vælg mindst nødvendige relevante ændringer ud fra jeres vurdering og forklar konsekvenser, herunder risiko for at låse legitime administratorer ude. På en rigtig server skal nøglebaseret adgang verificeres før ændring og den kørende tjeneste genstartes kontrolleret. Ingen ændring af Ubuntu Serverens faktiske SSH-tjeneste.

Byg og start jeres eget lab igen:
```bash
docker compose up -d --build
docker compose ps
nmap -sT -sV -Pn -p 2201-2203 127.0.0.1 -oN scan-after.txt
docker compose exec -T audit python /app/main.py --evidence all
```

Sammenlign før/efter: er banneret ændret? Har evidensen ændret sig? Er CVE-status og eksponering ændret? Hvad er stadig historiske hændelser, selv efter afhjælpning? Dokumentér jeres retest og evt. restrisiko.

## 4. Aflevering

Brug [rapportskabelonen](report_template.md). Aflever før/efter-scanning, relevant evidens, tre individuelle fund med begrundelse, prioriteret afhjælpningsplan, ændrings- og retestbevis samt en kort ledelsesopsummering. En CVSS-score må ikke forveksles med lokal risiko.

**Vurderingskriterier:** scope og dokumentation (20%), faglig vurdering med leverandørkilder (35%), prioritering og begrundet afhjælpning (25%), retest og formidling (20%). Underviserfacit er ikke i elevrepository.

## 5. Afslutning

```bash
docker compose down
```

Kun dette labprojekt stoppes. Originaldata i `cases.json` er uændrede; `changes.json` er jeres egen arbejdsfil. Til ny gennemgang kan I gendanne den fra jeres egen Git-kopi. Undgå globale Docker prune-kommandoer.

## Primære kilder

- [Alpine sikkerhedsmeddelelse, 5. november 2026](https://www.alpinelinux.org/posts/2026-11-05-openssh-password-authentication-bypass/)
- [Alpine Security Tracker – CVE-2026-123158](https://security.alpinelinux.org/vuln/CVE-2026-123158)
- [OpenSSH release notes, 10.6p2](https://www.openssh.org/releasenotes.html#10.6p2)

Snapshotdatoen er fiktiv og fast, så klassen arbejder med samme materiale; tjek kildernes aktuelle status. Labbet er afgrænset til *vurdering og afhjælpning*, ikke udnyttelse.

## Praktisk udvidelse til H2

[Alpine SSH-lab](alpine/README.md): rigtig, patchet OpenSSH-server og elev-login fra isoleret analyst-container; den historiske SSHole-case vurderes med beviser, ingen aktiv autentifikationsomgåelse. [To-ugers undervisningsplan](COURSE.md).

[Web- og databaselab](services/README.md): rigtig HTTP og PostgreSQL på internt net, baseline med syntetisk information og for omfattende læseadgang, referenceprofil til retest.
