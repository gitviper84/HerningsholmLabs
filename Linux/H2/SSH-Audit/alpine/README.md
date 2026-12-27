# H2 - Nordfjord Services: SSHole med rigtig SSH

Et isoleret Alpine-miljo til den praktiske del af sårbarhedsvurdering. Dette er **rigtig OpenSSH-adgang** til en uprivilegeret elevkonto, ikke kun et banner. Den historiske SSHole-hændelse er en fiktiv case med versions- og konfigurationsbeviser. Den faktiske server bruger en rettet pakke og nøglelogin, ikke en aktiv adgangsomgåelse.

## Start og undersøg

Kør i denne mappe på egen Linux-labmaskine med Docker Compose, OpenSSH-klient og netadgang til officielle Alpine-pakker ved build:

```sh
sh lab.sh up
sh lab.sh scan
sh lab.sh ssh
```

Der oprettes en lokal, disponibel elevnøgle i .lab_state (ignoreret af Git). Ingen privat nøgle overføres til serveren eller GitHub. Analyst-containeren og målet har et internt Docker-net, ingen publicerede porte, ingen host-Docker-socket og ingen adgang til værtsmaskinens data. SSH-værtsnøglen er ny ved hver genstart; første forbindelse accepterer kun den lokale, isolerede lab-identitet. Brug aldrig disse klientindstillinger mod eksterne værter.

Brug elevkontoen til at identificere OS, installationspakker, service og konfigurationsbeviser i /srv/lab. Kontrollér brugeridentitet og adgangsgrænse. Undersøg `sh lab.sh logs` fra den lokale ejerterminal. Sammenhold fund med [Alpines advisory](https://www.alpinelinux.org/posts/2026-11-05-openssh-password-authentication-bypass/) og [security tracker](https://security.alpinelinux.org/vuln/CVE-2026-123158). Vurder, om version, distribution, konfiguration og eksponering er tilstrækkelig dokumentation for en sårbarhed. Et banner alene er ikke bevis.

## Før/efter og retest

Brug det eksisterende simulationslab i mappen ovenfor til de historiske, ikke-eksekverbare fund. Den virkelige SSH-container er retest-målet. Dokumentér hvilken version leverandøren har rettet, hvilken adgangspolitik er aktiv, hvilke hændelser der skal undersøges, og hvad du vil ændre på det historiske system. Bevis at lovligt nøglelogin stadig fungerer, og at root og password-login er deaktiveret; brug ikke bypassforsøg. Kør kun scanning af den udleverede lab.

Stop miljøet med `sh lab.sh down`. Gem elevrapporten uden private nøgler, credentials eller host-oplysninger. Se [to-ugers plan](../COURSE.md).
