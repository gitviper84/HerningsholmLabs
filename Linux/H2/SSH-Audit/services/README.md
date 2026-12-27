# H2 - Nordfjord Services: web og data

Dette modul udvider SSHole-casen med to separate, rigtige servicer: en simpel intern HTTP-portal og PostgreSQL. Det er en fiktiv virksomhed med syntetiske oplysninger. Der er ingen kendt eksploiterbar softwarefejl indført i disse to servicer; opgaverne handler om eksponering, informationsklassifikation, unødvendig adgang, bevis og afhjælpning.

## Start

På egen Linux-labmaskine i denne mappe med Docker Compose:

```sh
sh lab.sh up baseline
sh lab.sh scan
sh lab.sh web
sh lab.sh sql
```

Der genereres tilfældige, lokalt opbevarede lab-passwords. Elever bruger kun den afgrænsede PostgreSQL-rolle student; ingen administrativ konto udleveres. Den interne analyst-container har kun netværksadgang til labmiljøet; ingen porte publiceres på host. Databasen er flygtig og kan nulstilles med stop/start. Der anvendes ingen virkelige data.

## Opgaver

1. Find de faktiske servicer, porte og versioner. Skeln mellem fund og antagelser.
2. Undersøg den fiktive portal, dataenes klassifikation og om adgang matcher formålet. Brug kun normale HTTP-kald.
3. Forbind som student med den udleverede klient. Undersøg rolle, tilladelser og tabeller ved almindelige SQL-forespørgsler. Find adgang, der er bredere end arbejdsopgaven. Ingen forsøg på at omgå autentifikation eller udvide rettigheder.
4. Skriv fundregister med teknisk bevis, risiko, konsekvens og forslag til least privilege.
5. Udarbejd ændringsplan. Gennemgå konfiguration og buildkilder. Start den isolerede referenceprofil og retest de samme normale forespørgsler:

```sh
sh lab.sh up hardened
```

Denne kommando nulstiller kun den fiktive, flygtige labdatabase. Dokumentér både afviste unødvendige opslag og fortsat fungerende legitim adgang. Stop med `sh lab.sh down`. Gem rapporten uden passwords.

Start ikke samme lab på produktionssystemer. [To-ugers plan](../COURSE.md).
