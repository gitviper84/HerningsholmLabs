# Linux H1: Fejlfinding i Docker

Tre separate labs til dag 6. Alle ændringer skal foregå i jeres eget miljø. Begynd med Apache og rettigheder, og vælg derefter et af de to andre labs. Det sidste er frivilligt.

## Krav

* Ubuntu Server med Docker Engine og Docker Compose fra dag 5
* Internet til at hente images og bygge labbet første gang
* `curl` på Ubuntu Server til de lokale tests
* Plads på port 8088, 8092 og 8093 på Ubuntu Server

## Start

Hent det offentlige repository til Ubuntu Server og gå ind i Docker mappen:

```bash
git clone https://github.com/gitviper84/HerningsholmLabs.git
cd HerningsholmLabs/Linux/H1/Docker
```

Kør et lab ad gangen:

```bash
bash start.sh rettigheder
bash test.sh rettigheder
```

Andre labs:

```bash
bash start.sh porte
bash test.sh porte

bash start.sh konfiguration
bash test.sh konfiguration
```

Åbn fra Ubuntu Desktop med Ubuntu Serverens IP adresse:

* Rettigheder: `http://SERVER_IP:8088/`
* Porte: `http://SERVER_IP:8092/`
* Konfiguration: `http://SERVER_IP:8093/`

Det er normalt, at nogle af siderne ikke virker ved starten.

Undersøg symptomer, containerstatus, logs, porte, filer og rettigheder. Ret fejlen og test igen. I skal selv finde fremgangsmåden. Undgå at bruge `chmod 777` som standardløsning.

## Labbene

| Lab | Hvad I skal opnå |
| --- | --- |
| `rettigheder` | Få alle fem tests til at bestå. Kontroller også, om rettighederne er sikre. |
| `porte` | Få webserveren til at svare på port 8092 på Ubuntu Server. |
| `konfiguration` | Få webserveren til at starte og svare på port 8093. |

## Sådan afslutter I

Beskriv kort, hvad I observerede, hvordan I undersøgte fejlen, og hvilken rettelse der virkede i jeres procesrapport.

Til at stoppe en bestemt lab uden at slette data:

```bash
bash stop.sh rettigheder
```

Til at nulstille en lab (sletter også labbets egne data):

```bash
bash reset.sh rettigheder
```

Nulstilling påvirker kun det valgte labprojekt. Undgå at ændre andre Dockerprojekter, og lad skolens øvrige tjenester være i fred.

Bemærk: Rettelser af rettigheder i lab 1 gemmes i en Docker volume og overlever genstart og genskabelse af selve containeren. Hvis volumen slettes med nulstilling, starter labbet forfra.

## Til underviseren

Dette repository indeholder kun elevmateriale. Lærerfacit opbevares separat.
