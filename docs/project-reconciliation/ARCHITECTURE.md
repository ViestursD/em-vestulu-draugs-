# Worker failu stāvokļa salīdzināšanas sistēma

## Mērķis

Izstrādāt atkārtojamu un drošu procesu, kas nosaka, kādas izmaiņas projektu Worker failos vēl nav nonākušas produkcijā, salīdzinot četrus neatkarīgus avotus.

Pirmais pilots ir **EM Vēstuļu Draugs** (ViestursD/em-vestulu-draugs-). Pēc pilota pārbaudīšanas mehānismu pielāgos pārējiem projektiem.

## Galvenais princips — Production ir etalons

**Produkcijā faktiski izvietotais Worker failu stāvoklis ir pareizais sākuma stāvoklis (baseline).** Salīdzināšanu sākam no Production, nevis pieņemam, ka GitHub vai kāda lokālā kopija automātiski ir pareiza.

Jāfiksē arī produkcijā izvietotā versija/tag un Worker identifikators, ja šie dati ir pieejami. GitHub tags vai branch nosaukums pats par sevi nav pierādījums tam, kas patiešām ir izvietots Production.

## Četri salīdzināšanas avoti

1. **production** — faktiski izvietotie Worker faili; etalons.
2. **mac_mini** — Mac mini lokālie projekta faili.
3. **mac** — Mac lokālie projekta faili.
4. **github** — GitHub repozitorija faili, branch, tags un commit.

Katram avotam izveido atsevišķu, laikā fiksētu snapshot. Salīdzināšanas pārskatā jāparāda gan katra avota atšķirības pret Production, gan atšķirības starp pārējiem avotiem, lai nezaudētu izmaiņas, kas vēl nav produkcijā.

## Salīdzināšanas loģika

1. Nolasīt Production faktisko Worker failu stāvokli un izvietojuma metadatus.
2. Izveidot atsevišķus snapshot no Mac mini, Mac un GitHub.
3. Katram failam savākt relatīvo ceļu, tipu, izmēru, SHA-256 un pieejamos avota metadatus.
4. Salīdzināt katru avotu ar Production etalonu.
5. Papildus salīdzināt Mac mini, Mac un GitHub savā starpā.
6. Katram failam uzrādīt, vai tas ir identisks Production, pievienots, izmainīts vai dzēsts attiecīgajā avotā; ja avoti savā starpā atšķiras, uzrādīt visas versijas atsevišķi.
7. Izveidot pārskatu ar faila ceļu, avotu, statusu, hash un versijas/commit informāciju. Nekādas izmaiņas netiek automātiski pārnestas.

SHA-256 ir galvenais failu satura salīdzināšanas kritērijs. Git blob SHA ir papildu Git identitātes pazīme, nevis SHA-256 aizvietotājs.

## R2 arhīvu loma

R2 arhīvi ir **papildu rezerves un atjaunošanas avots**, nevis aizvietotājs četriem pamatavotiem. Tos var izmantot, lai pārbaudītu vai atjaunotu agrāku lokālās vides stāvokli un atrastu arhivētas izmaiņas.

Esošos R2 arhīvus un lokālās kopijas nedrīkst dzēst, kamēr visu projektu salīdzināšana, atjaunošanas pārbaude un rezultātu apstiprināšana nav pabeigta.

## Drošības principi

- Production ir tikai lasāms etalons. Šis rīks neveic deploy un nemaina Production Worker.
- Mac mini, Mac un GitHub avoti sākotnēji ir tikai lasāmi.
- Nekādu automātisku merge, overwrite, push, deploy vai dzēšanas darbību.
- Atšķirība nav kļūda: katrs avots var saturēt unikālu, saglabājamu darbu.
- R2 arhīvus dzēš tikai pēc visu projektu salīdzināšanas, atjaunošanas pārbaudes un atsevišķa apstiprinājuma.
- Noslēpumi (.env, .dev.vars, API atslēgas, privātie sertifikāti) netiek ierakstīti D1, žurnālos vai GitHub. To klātbūtni reģistrē tikai kā sensitīvu failu metadatus.
- Nekāds pirmkoda saturs netiek nosūtīts ārējiem AI pakalpojumiem bez atsevišķas atļaujas.

## Snapshot un datu glabāšana

Katrs snapshot ir nemainīgs novērojums konkrētā laikā. Ja avots mainās, izveido jaunu snapshot, nevis pārraksta veco.

- D1: projektu, avotu snapshot, failu metadatu, salīdzināšanas rezultātu un audita notikumu reģistrs.
- R2: oriģinālie arhīvi, lielie manifesti un salīdzināšanas artefakti, ja nepieciešams.
- Lokālais disks: darba kopijas un pagaidu atjaunošanas testi.

D1 nesaglabā pilnu pirmkodu. D1 glabā atsauces un kontrolsummas.

## Pilotprojekta robežas un secība

Pirmajā iterācijā tiek izstrādāts manifestu formāts un lokālo/GitHub avotu salīdzināšanas dzinējs ar testiem. Pēc tam tiek pievienota Production Worker faktiskā stāvokļa nolasīšana, lai Production kļūtu par salīdzināšanas etalonu. Mac mini un Mac tiek reģistrēti kā atsevišķi avoti.

Esošās lietotnes darbība un tās datubāze netiek mainīta. Jaunais rīks sākotnēji darbojas atsevišķi.

## Pieņemšanas kritēriji

- Katram no četriem avotiem var izveidot atsevišķu snapshot.
- Production snapshot satur faktiskās izvietotās versijas identifikāciju, ja platforma to nodrošina.
- Katram failam var noteikt, vai tas sakrīt ar Production.
- Pārskatā redzamas arī atšķirības starp Mac mini, Mac un GitHub.
- Vienāds saturs dod identisku SHA-256; atšķirīgs saturs tiek uzrādīts kā atšķirība.
- Trūkstošs vai papildus esošs fails tiek korekti identificēts.
- Sensitīvu failu saturs netiek nolasīts vai saglabāts pārskatā.
- R2 arhīvi paliek neskarti līdz atsevišķam apstiprinājumam.
- Nav nevienas automātiskas failu pārkopēšanas, dzēšanas, Git darbības vai izvietošanas.
