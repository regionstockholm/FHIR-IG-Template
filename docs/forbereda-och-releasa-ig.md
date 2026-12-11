# Förbereda en IG och skapa en release

Den här sidan beskriver hur en Implementation Guide (IG) skapas från mallen, byggs och förbereds för publicering. Nuvarande releaseflöde är avsiktligt frikopplat från `regionstockholm/pub`: det läser eller skriver inte det repot. Publiceringsfilerna hämtas från en GitHub Release och förs över manuellt.

## Så hänger delarna ihop

| Del | Plats | Funktion |
|---|---|---|
| IG-källkod och arbetsflöden | IG-repot, skapat från `regionstockholm/fhir-ig-template` | FSH, dokumentation, metadata, CI och releaseförberedelse |
| Grafisk profil | `regionstockholm/fhir-graphic-profile` | Region Stockholms visuella utformning i IG Publisher |
| Delade arbetsflöden | `regionstockholm/fhir-ig-workflows` | Återanvändbara Actions som anropas från IG-repot |
| Förberedd release | GitHub Release i IG-repot | Versionsbyggd webbplats, FHIR-paket och publicerings-ZIP |
| Avsedd webbpublicering | `regionstockholm/pub`, `docs/fhir/implementationguide/<namn>/` | Målet för ett separat manuellt överförings- och granskningssteg |

En ändring i själva mallen kopieras inte automatiskt till redan skapade IG-repon. Delade workflowändringar kan användas av alla IG-repon som anropar den uppdaterade workflow-versionen.

## Första gången: skapa och konfigurera IG-repot

1. Skapa ett nytt repo från mallen med **Use this template**.
2. Byt ut mallens identitet i `sushi-config.yaml`: `id`, `canonical`, `name`, `title`, `description` och eventuell kontaktinformation.
3. Använd en stabil canonical-URL. För den avsedda publiceringsplatsen är mönstret `https://pub.regionstockholm.se/fhir/implementationguide/<namn>`. Samma `<namn>` används som mappnamn i `pub`. Bestäm URL:en innan första releasen eftersom den är en del av IG:ns identitet.
4. Ändra raden `ig` i `ig.ini` så att filnamnet slutar med samma paket-id som `sushi-config.yaml`. Mallen pekar på Region Stockholms grafiska profil.
5. Ersätt exempelprofilen och exempelinstansen i `input/fsh/`, fyll i sidorna i `input/pagecontent/` och anpassa menyn.
6. Uppdatera länken till paketet i `input/pagecontent/downloads.md` och motsvarande förväntade QA-varning i `input/ignoreWarnings.txt`.
7. Anpassa `publication-request.json`: `title`, `introduction`, `ci-build`, `desc`, `mode` och eventuella registry-metadata. Nuvarande releaseworkflow använder framför allt `desc` och `mode`; övriga fält förbereder metadata för framtida publiceringssteg.
8. Kontrollera att `package-list.json` inte ligger i källrepot.
9. Slå på GitHub Actions skrivbehörighet för repot och aktivera GitHub Pages från `gh-pages` / `(root)` efter första lyckade branchbygget.
10. Skapa branchen `develop` från `main` om ni följer den rekommenderade branchmodellen.

Anropen till delade workflows och releaseflödets setup-action använder `@v1`. Den versionstaggen måste finnas i `regionstockholm/fhir-ig-workflows` innan Actions-anropen kan köras. Den grafiska profilen pekar i nuläget på `main`; byt till en versionsreferens när en sådan finns.

## Vardagligt arbetsflöde

1. Skapa en feature-branch från `develop` och pusha ändringar.
2. `validate.yml` kör SUSHI. `publish.yml` bygger guiden och publicerar branchbygget till IG-repots egna GitHub Pages.
3. Öppna en pull request. `pr-qa.yml` bygger IG:n och lämnar en QA-sammanfattning som kommentar. Läs rapporten; jobbets status ensam ersätter inte granskningen.
4. Merga först när ändringen, QA-resultatet och eventuella nya varningar har granskats. När en branch tas bort rensar `cleanup.yml` dess Pages-katalog.

Branchbyggen publiceras bara på IG-repots egna Pages, normalt `https://regionstockholm.github.io/<repo>/` för `main` och under `branches/` för övriga brancher. De publiceras inte till `pub`.

## Inför varje release

Gör följande ändringar på den branch och commit som ska släppas:

| Fil | Ändring |
|---|---|
| `sushi-config.yaml` | Sätt den nya `version`. |
| `input/pagecontent/version-history.md` | Lägg till versionsnummer, datum och ändringar. |
| `publication-request.json` | Ange en ny `desc` och rätt `mode`: `milestone` eller `working`. |
| `sushi-config.yaml`, `dependencies` | Lås beroenden till publicerade versioner; använd inte `current` i en release. |
| Profiler i FSH | Uppdatera profilernas `^version` enligt den versionspolicy IG:n använder. |

Kör **Actions → Prepare IG release → Run workflow** på en branch för att skapa granskningsbara workflow-artefakter utan att skapa en GitHub Release.

## Skapa den versionerade GitHub-releasen

Taggen måste exakt motsvara `version` i `sushi-config.yaml`, utan prefixet `v`:

```bash
git fetch origin
git tag -a 1.0.0 -m "1.0.0"
git push origin 1.0.0
```

Taggen startar `release.yml`, som:

1. kontrollerar att tagg och versionsnummer stämmer, att `publication-request.json` har en beskrivning och att `package-list.json` saknas;
2. kör SUSHI och IG Publisher;
3. paketerar den genererade webbplatsen med sökvägar under `docs/fhir/implementationguide/<namn>/`;
4. skapar en GitHub Release i IG-repot med webb-ZIP, `.tgz`-paket och behandlad `publication-request.json`.

Vid `mode: milestone` innehåller ZIP-filen både `.../<namn>/<version>/` och en kopia i `.../<namn>/`, tänkt för den aktuella versionen på IG:ns rot. Vid `mode: working` innehåller den bara versionskatalogen. I båda fallen ändras ingenting i `pub` av Actions.

## Manuell överföring till `pub`

Efter att GitHub-releasen har skapats:

1. Ladda ner `<paket-id>-<version>-publication.zip` från releasen.
2. Packa upp den från roten av en checkout av `regionstockholm/pub`.
3. Granska filerna under `docs/fhir/implementationguide/<namn>/`.
4. Skicka in ändringarna enligt `pub`-repots gransknings- och mergeprocess. Om du saknar skrivrättighet, be en ägare/förvaltare av repot att granska och föra in dem.

Detta steg publicerar endast de statiska filer som finns i ZIP-filen. Den nuvarande releaseworkflowen skapar eller uppdaterar inte `package-list.json`, `history.html`, en katalogsida eller FHIR:s externa IG-register. Versionshistorik och kataloghantering behöver lösas separat innan flera releaser har lagts till. Det långsiktiga målet är att automatisera publiceringen till `pub`, när åtkomst och förvaltningsansvar är ordnade.

## Felsökning

| Symtom | Trolig orsak och åtgärd |
|---|---|
| Taggen matchar inte versionen | Uppdatera `sushi-config.yaml` och tagga rätt commit med exakt samma versionssträng. |
| Saknar `desc` eller felaktigt `mode` | Lägg till en kort beskrivning och använd `milestone` eller `working`. |
| Publisher hittar inte ImplementationGuide | Kontrollera att `ig.ini` pekar på den genererade fil som motsvarar `id` i `sushi-config.yaml`. |
| Länk till package.tgz ger varning | Kontrollera canonical-URL, länken i `downloads.md` och den förväntade varningen i `ignoreWarnings.txt`. |
| Action kan inte hitta `@v1` | Säkerställ att `v1` finns i `regionstockholm/fhir-ig-workflows`. |
| Builden lyckas men ingen publik version syns | GitHub Release är bara förberedd. Överför och merga ZIP-innehållet i `pub` separat. |
