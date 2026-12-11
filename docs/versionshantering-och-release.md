# Versionshantering, brancher och releaser

Den här sidan beskriver ett rekommenderat arbetssätt för FHIR-basversioner, brancher och versionerade releaser för IG:er från Region Stockholms mall. Praktiska förberedelser och överföringen till webbplatsen finns i [Förbereda en IG och skapa en release](forbereda-och-releasa-ig.md).

## Tre oberoende versionsnivåer

| Nivå | Exempel | Var den anges |
|---|---|---|
| FHIR-basversion | R4 (`4.0.1`), R5 | `fhirVersion` i `sushi-config.yaml` |
| IG-version | `1.2.0` | `version` i `sushi-config.yaml` och Git-taggen |
| Profilversion | `1.1.0` | `* ^version` i respektive FSH-profil |

En IG utan egen profilversion får normalt IG:ns version. Om profiler versionshanteras separat behöver varje profil en uttrycklig policy.

## FHIR-version och terminology server

Skapa separata IG-repon för olika FHIR-basversioner om de kräver olika beroenden och FHIR-paket. Mallen använder R4 som standard. För en R5-IG ändrar du `tx-server` till `https://tx.fhir.org/r5` i `publish.yml`, `pr-qa.yml` och `release.yml`. Rätt terminology server behövs för att undvika felaktig terminologivalidering.

## Branchmodell

En möjlig modell är:

```text
main          senaste godkända versionen
develop       integration av kommande ändringar
feature/*     kortlivade ändringsbrancher från develop
support/<M>.x underhåll av äldre majorversion, om det behövs
```

Tagga endast commits som är avsedda för release, vanligtvis på `main` eller en support-branch. Radera feature-brancher efter merge så att deras temporära Pages-byggen kan rensas.

## Vad CI publicerar

| Händelse | Resultat |
|---|---|
| Push till `main` | Branchbygge på IG-repots GitHub Pages-rot |
| Push till `develop` | Branchbygge under `branches/develop/` |
| Push till `feature/...` eller `support/...` | Branchbygge under en normaliserad mapp under `branches/` |
| Pull request | SUSHI-validering och IG Publisher QA; QA-rapport som PR-kommentar |
| Tagg `X.Y.Z` | Byggd GitHub Release med webb-ZIP och FHIR `.tgz` i IG-repot |
| Manuell körning av release på branch | Workflow-artefakter, men ingen GitHub Release |

Ingen av dessa körningar skriver automatiskt till `regionstockholm/pub`. Den taggade releasen är ett förberett paket som måste granskas och överföras separat.

## Versionsformat och release-läge

| Typ | Taggexempel | `mode` | Effekt i publicerings-ZIP |
|---|---|---|---|
| Stabil version | `1.2.0` | `milestone` | Versionerad katalog och kopia i IG-katalogens rot |
| Release candidate eller äldre supportversion | `1.3.1-rc1` eller `1.3.1` | `working` | Endast versionerad katalog |

Taggen saknar `v` och måste vara identisk med `version` i `sushi-config.yaml`. Releaseflödet markerar andra `mode` än `milestone` som prerelease i GitHub.

## Releaseflöde

1. Merga och granska ändringarna i den branch som ska släppas.
2. Uppdatera `version`, versionshistoriken, `publication-request.json` och eventuella profilversioner.
3. Kontrollera att beroenden är låsta till publicerade paket och att branchbygget är grönt.
4. Kör releaseworkflowen manuellt på en branch om du vill inspektera resultatet före taggning.
5. Skapa och pusha en tagg som motsvarar versionen, exempelvis:

   ```bash
   git tag -a 1.2.0 -m "1.2.0"
   git push origin 1.2.0
   ```

6. Granska GitHub Release i IG-repot. ZIP:ens filer ligger under `docs/fhir/implementationguide/<namn>/`.
7. För över och granska filerna i `regionstockholm/pub` separat. Webbplatsen uppdateras först när den ändringen har mergats där.

Den nuvarande lösningen genererar inte versionslistan (`package-list.json`/`history.html`) och uppdaterar inte IG-katalogen. Dessa delar måste hanteras när publiceringsprocessen för `pub` fastställs. Målet på sikt är att koppla releaseflödet till automatisk publicering där, efter att repoåtkomst och ansvar är ordnade.

## Versioneringsprinciper

Använd semantisk versionering som vägledning:

- `fix:` eller en kompatibel korrigering ger normalt patchversion.
- `feat:` eller en bakåtkompatibel utökning ger normalt minorversion.
- En inkompatibel ändring ger normalt majorversion.

Dokumentera ändringarna i `input/pagecontent/version-history.md`. Beroenden ska vara låsta till publicerade versioner, inte `current`, i en release.
