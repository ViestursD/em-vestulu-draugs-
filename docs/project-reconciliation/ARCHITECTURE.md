# Projectu pirmkodu salīdzināšanas sistēma — pilotprojekts

## Mērķis

Izstrādāt atkārtojamu un drošu procesu, kas katram projektam reģistrē un salīdzina trīs neatkarīgus avotus:

1. lokālo projekta kopiju (Mac vai citu darba vidi);
2. GitHub repozitoriju, tā commit un branch vēsturi;
3. pagaidu R2 arhīvu, kas izveidots pirms salīdzināšanas.

Pirmais pilots ir **EM Vēstuļu Draugs** (ViestursD/em-vestulu-draugs-). Pēc pilota pārbaudīšanas to pašu mehānismu pielāgos pārējiem projektiem.

## Drošības principi

- Šis ir izstrādes/pārbaudes rīks. Tas nemaina un neizvieto Production Worker.
- Sākotnējie lokālie faili, GitHub branch un R2 arhīvi ir tikai lasāmi salīdzināšanas avoti.
- Nekādu automātisku merge, overwrite, push, deploy vai dzēšanas darbību.
- Atšķirība nav kļūda: katrs avots var saturēt unikālu, saglabājamu darbu.
- R2 arhīvus dzēš tikai pēc visu projektu salīdzināšanas, atjaunošanas pārbaudes un atsevišķa apstiprinājuma.
- Noslēpumi (.env, .dev.vars, API atslēgas, privātie sertifikāti) netiek ierakstīti D1, žurnālos vai GitHub. To klātbūtni reģistrē tikai kā sensitīvu failu metadatus.
- Nekāds saturs netiek nosūtīts uz ārējiem AI pakalpojumiem bez atsevišķas atļaujas.

## Avotu modelis

Katrs projekta avots tiek reģistrēts kā atsevišķs snapshot:

- local: lokālā mape un tās Git stāvoklis;
- github: repozitorijs, branch, commit SHA un failu koks;
- r2_archive: arhīva objekta atslēga, daļu saraksts, izmērs un kontrolsumma.

Snapshot ir nemainīgs novērojums konkrētā laikā. Ja avots mainās, izveido jaunu snapshot, nevis pārraksta veco.

## Salīdzināšanas loģika

1. Izveido projekta un avotu inventarizāciju.
2. Savāc failu ceļus, tipu, izmēru, Git blob SHA (ja pieejams) un SHA-256.
3. Atsevišķi reģistrē Git commit/branch informāciju.
4. Salīdzina failu identitāti un saturu starp avotiem.
5. Katram failam piešķir statusu: same, only_local, only_github, only_r2, different, sensitive_skipped vai unreadable.
6. Izveido pārskatāmu atšķirību sarakstu; neatrisinātās atšķirības paliek atvērtas.
7. Atjaunošanas pārbaude notiek izolētā pagaidu direktorijā, nevis virs darba kopijas.

SHA-256 ir galvenais satura salīdzināšanas kritērijs. Git blob SHA izmanto kā papildu Git identitātes pazīmi, nevis kā SHA-256 aizvietotāju.

## Datu glabāšana

- D1: projektu, avotu snapshot, failu metadatu, salīdzināšanas rezultātu un audita notikumu reģistrs.
- R2: oriģinālie arhīvi, lielie manifesti un, ja nepieciešams, atsevišķi salīdzināšanas artefakti.
- Lokālais disks: tikai darba kopijas un pagaidu atjaunošanas testi.

D1 nesaglabā pilnu pirmkodu. R2 saglabā arhīvu objektus; D1 glabā to atsauces un kontrolsummas.

## Pilotprojekta robežas

Pirmajā iterācijā tiek izstrādāta datu shēma, avotu inventarizācija, manifestu formāts un salīdzināšanas pārskats. Esošā EM Vēstuļu Draugs PHP lietotnes darbība un tās datubāze netiek mainīta. Jaunais rīks sākotnēji darbojas atsevišķi no publiskās lietotnes.

## Pieņemšanas kritēriji

- Katram no trim avotiem var izveidot snapshot.
- Viena un tā paša faila saturs visos avotos dod same.
- Atšķirīgs saturs dod different, nepārrakstot nevienu avotu.
- Trūkstošs fails tiek korekti identificēts kā only_*.
- Sensitīvu failu saturs netiek nolasīts vai saglabāts pārskatā.
- R2 arhīva daļas un kopējais arhīvs ir pārbaudāmi pēc kontrolsummām.
- Visas izmaiņas un apstiprinājumi ir auditējami.
- Nav nevienas automātiskas dzēšanas vai izvietošanas darbības.
