# Worker failu stāvokļa salīdzināšanas sistēma

## Mērķis

Noteikt, kādas Worker failu izmaiņas vēl nav nonākušas produkcijā, salīdzinot produkcijas arhīvu ar Mac mini, Mac un GitHub stāvokļiem.

Pirmais pilots ir **EM Vēstuļu Draugs** (ViestursD/em-vestulu-draugs-). Pēc pilota pārbaudīšanas mehānismu pielāgos pārējiem projektiem.

## Etalons — Production stāvoklis, kas saglabāts R2

**Production Worker failu stāvoklis jau ir eksportēts uz R2 2026-12-17.** Šis saglabātais eksports ir salīdzināšanas etalons (baseline). Šajā posmā nav vajadzības atkārtoti nolasīt Production Worker vai veikt jaunu eksportu.

Apstiprinātais arhīva novietojums:
- R2 bucket: `bisam-projects-dev`
- Prefix: `projects/cloudflare-workers-archive/2026-12-17/`
- Centrālais manifests: `manifest.json`
- Eksportā: 34 Worker, 101 R2 objekts, 23 093 980 baiti.
- Trīs lieli faili sadalīti 13 daļās; saglabāti 3 `.chunks.json` atjaunošanas apraksti.
- Visi 101 objekti tika nolasīti atpakaļ un pārbaudīti ar SHA-256.
- Noslēpumu binding vērtības eksportā nav iekļautas.
- Production Worker netika mainīti.

Arhīvs ir tikai lasāms etalons. Pirms salīdzināšanas jāpārbauda manifesta struktūra un jāizveido no tā normalizēts failu inventārs; nedrīkst pieņemt, ka visi arhīva objekti ir atsevišķi Worker faili — jāņem vērā sadalīto failu atjaunošanas apraksti.

## Četri salīdzināšanas avoti

1. **production_r2** — iepriekš eksportētais Production stāvoklis R2; etalons.
2. **mac_mini** — Mac mini lokālie projekta faili.
3. **mac** — Mac lokālie projekta faili.
4. **github** — GitHub repozitorija faili, branch, tags un commit.

Katram avotam izveido atsevišķu, laikā fiksētu snapshot. Pārskatā jāparāda katra avota atšķirības pret Production R2 etalonu un arī atšķirības starp Mac mini, Mac un GitHub.

## Salīdzināšanas loģika

1. Nolasīt R2 `manifest.json` un atjaunošanas aprakstus; rekonstruēt katra Worker pilno failu saturu tikai pagaidu, izolētā vidē.
2. Pārbaudīt rekonstruēto failu kontrolsummas pret arhīva metadatiem.
3. Izveidot atsevišķus snapshot no Mac mini, Mac un GitHub.
4. Katram failam savākt relatīvo ceļu, tipu, izmēru, SHA-256 un pieejamos avota metadatus.
5. Salīdzināt Mac mini, Mac un GitHub pret Production R2 etalonu.
6. Papildus salīdzināt Mac mini, Mac un GitHub savā starpā, lai identificētu izmaiņas, kas vēl nav produkcijā un var būt tikai vienā darba vidē.
7. Katram failam uzrādīt: identisks, pievienots, izmainīts, iztrūkst vai nav nolasāms; visām atšķirīgajām versijām saglabāt atsevišķus hash un avota norādes.
8. Izveidot pārskatu ar faila ceļu, avotu, statusu, hash un versijas/commit informāciju. Nekādas izmaiņas netiek automātiski pārnestas.

SHA-256 ir galvenais satura salīdzināšanas kritērijs. Git blob SHA ir papildu Git identitātes pazīme, nevis SHA-256 aizvietotājs.

## Drošības principi

- Production R2 eksports un visi sākotnējie avoti ir tikai lasāmi.
- Nekādu automātisku merge, overwrite, push, deploy vai dzēšanas darbību.
- Atšķirība nav kļūda: katrs avots var saturēt unikālu, saglabājamu darbu.
- Esošos R2 arhīvus un lokālās kopijas nedrīkst dzēst, kamēr visu projektu salīdzināšana, atjaunošanas pārbaude un rezultātu apstiprināšana nav pabeigta.
- Noslēpumi (.env, .dev.vars, API atslēgas, privātie sertifikāti un sensitīvas binding vērtības) netiek ierakstīti D1, žurnālos vai GitHub.
- Nekāds pirmkoda saturs netiek nosūtīts ārējiem AI pakalpojumiem bez atsevišķas atļaujas.

## Snapshot un datu glabāšana

Katrs snapshot ir nemainīgs novērojums konkrētā laikā. Ja avots mainās, izveido jaunu snapshot, nevis pārraksta veco.

- D1: projektu, avotu snapshot, failu metadatu, salīdzināšanas rezultātu un audita notikumu reģistrs.
- R2: oriģinālie arhīvi, lielie manifesti un salīdzināšanas artefakti.
- Lokālais disks: tikai pagaidu rekonstrukcija un atjaunošanas testi.

D1 nesaglabā pilnu pirmkodu; tas glabā atsauces un kontrolsummas.

## Pilotprojekta secība

1. Pārbaudīt un nolasīt jau esošo Production R2 manifestu un 34 Worker arhīvu struktūru.
2. Izveidot drošu R2 arhīva manifestu normalizētāju.
3. Izveidot Mac mini, Mac un GitHub inventarizāciju.
4. Izstrādāt četru avotu salīdzināšanas dzinēju un testus.
5. Sagatavot pārskatu ar visām neprodukcijas izmaiņām, neko nepārkopējot un neizvietojot.

Esošo Worker darbība un Production netiek mainīti. Jaunais rīks sākotnēji darbojas atsevišķi.

## Pieņemšanas kritēriji

- Production etalons tiek iegūts no jau esošā R2 eksporta, neveicot atkārtotu Production eksportu.
- R2 arhīva sadalītie faili tiek korekti rekonstruēti un kontrolsummas pārbaudītas.
- Katram Worker failam var noteikt, vai Mac mini, Mac un GitHub versija sakrīt ar Production.
- Pārskatā redzamas arī atšķirības starp Mac mini, Mac un GitHub.
- Vienāds saturs dod identisku SHA-256; atšķirīgs saturs tiek uzrādīts kā atšķirība.
- Trūkstošs vai papildus esošs fails tiek korekti identificēts.
- Sensitīvu vērtību saturs netiek nolasīts vai saglabāts pārskatā.
- R2 arhīvi paliek neskarti līdz atsevišķam apstiprinājumam.
- Nav automātiskas failu pārkopēšanas, dzēšanas, Git darbības vai izvietošanas.
