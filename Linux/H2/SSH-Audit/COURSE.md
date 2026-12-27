# H2 - Sårbarhedsvurdering over to uger

**Ramme:** To uger, praktisk undervisning i eget isolerede Docker-lab. Kerneproblem: Hvordan afgør vi, om et scannerfund faktisk betyder en risiko, og kan vi dokumentere at risikoen er reduceret? Alle fund baseres på egne labmål. Ingen scanning af skolen eller internettet.

## Start her

1. [Kort indledende SSH-simulering](README.md) (2–3 lektioner): beviser, versioner, CVE-vurdering og simuleret retest.
2. [Praktisk Alpine/OpenSSH](alpine/README.md): rigtig, patchet SSH-server med almindeligt elevlogin via nøgle og afgrænsede systemobservationer.
3. [Web og PostgreSQL](services/README.md): faktisk servicekortlægning, syntetiske oplysninger, læserettigheder og før/efter-retest.

Vent med elevudlevering, indtil underviseren har godkendt og frigivet den samlede version. Brug den udleverede Git-reference, så alle grupper arbejder med samme materiale.

## Uge 1 - Kortlæg, valider og prioriter

| Dag | Arbejdsopgave | Afleveringsbevis |
|---|---|---|
| 1 | Etablér eget scope, net, Docker-miljø, systemkort og arbejdsmåder. | Scope og assetliste, topologi, resetplan. |
| 2 | Service discovery; sammenlign TCP-scanning, banner og package inventory. | Rå scanneroutput og forklaret forskel på port, service og version. |
| 3 | SSHole-case: Alpine, vendor advisory, patchrevisioner, berørt eller ikke berørt. | CVE-kort med kilder, forudsætninger og begrundet konklusion. |
| 4 | Rigtig SSH med godkendt nøgle, kontroller brugerrettigheder og servicepolitik; gennemgå hændelsesbeviser. | Reproducerbare observationer og afgrænsede logfund. |
| 5 | Udfør en første samlet sårbarhedsvurdering; prioriter risiko, eksponering og konsekvens. | Fundregister med evidens, sandsynlighed, konsekvens og afhjælpning. |

## Uge 2 - Afhjælp, retest og aflever

| Dag | Arbejdsopgave | Afleveringsbevis |
|---|---|---|
| 6 | Planlæg afhjælpning; udvælg kilde-/konfigurationsændringer og rollback. | Ændringsplan med risiko og testkriterier. |
| 7 | Sammenlign historiske fund med det patchede SSH-retestmål; verificer package og adgangspolitik. | Før/efter-matrix, versionsbevis og kontrolleret normal funktion. |
| 8 | Undersøg web- og data-servicefund fra øvrige lærerudleverede mål; vurder falske positive og afgrænsning. | Tværgående fundregister; særskilte servicebeviser. |
| 9 | Afsluttende retest, dokumentér resterende risiko, og lav en kort peer review af en anden gruppes rapport. | Retest med reproducerbare kommandoer og korrekt evidens. |
| 10 | Præsentér dit beslutningsgrundlag som sikkerhedsansvarlig: hvad retter virksomheden nu, hvad afventer, og hvorfor? | Rapport, executive summary og demonstration af normal funktion. |

Vurdering: scope og systemforståelse 15%, reproducerbar kortlægning 20%, begrundet sårbarhedsvalidering/prioritering 25%, afhjælpning og retest 25%, formidling og dokumentation 15%. Bevis er vigtigere end antal fund. Lærerens facit hører ikke hjemme i elevrepository.

Aktuel leverance: de tre historiske SSH-fund og den rigtige Alpine SSH-server med analyst-container. Den færdige [web- og databasemodul](services/README.md) indeholder to reelle labservicer med syntetisk informationsudlevering og for brede læserettigheder samt en afhjulpen referenceprofil. Anvend kun de udleverede labmål.
