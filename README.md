# tim-18
# Race Direction

Mobilna i web aplikacija za marshale i direkciju MotoGP trke: marshali na stazi prijavljuju incidente (i bez internet veze), a direkcija ih razmatra, spaja duplirane prijave i izriče kazne i kaznene poene vozačima.

## Tim

| Ime i prezime | Broj indeksa | GitHub nalog |
| --- | --- | --- |
| Emilija Mićović | 120/24 SI | [emilija212](https://github.com/emilija212) |
| Katarina Rakić | 101/24 SI | [katarinaRakic](https://github.com/katarinaRakic) |

## Opis sistema

Race Direction digitalizuje prijavu i obradu incidenata na MotoGP trci. Marshal sa mobilnog telefona prijavljuje incident (pad, nedozvoljeno preticanje, prelazak granica staze) sa opisom, vozačem i lokacijom na stazi. Direkcija trke na velikom ekranu vidi sve prijave, razmatra ih i određuje kaznu. Kazneni poeni se skupljaju kroz celu sezonu, a kad vozač pređe prag, server automatski dodeljuje kaznu (na primer long lap penalty), a o izrečenoj kazni server obaveštava tim vozača kroz spoljni servis (za sada lažna implementacija). Javni deo aplikacije prikazuje izrečene kazne i stanje kaznenih poena po vozaču.

## Ispunjenost zahteva

### 1. Uloge korisnika

Postoje dve uloge: **marshal**, koji sa mobilnog šalje prijave incidenata, i **direkcija trke** (osoblje), koja prijave razmatra i odlučuje o kaznama. Svaka uloga vidi samo ono što joj treba za posao.

### 2. Glavni pojam i njegova stanja

Glavni pojam je **incident**, koji prolazi kroz stanja: prijavljen → potvrđen → u razmatranju → kazna izrečena / odbačen. Prelazi između stanja su ograničeni, na primer kazna ne može biti izrečena za incident koji nije prošao razmatranje.

### 3. Pravilo koje zavisi od podataka drugih korisnika

Kazneni poeni jednog vozača skupljaju se iz incidenata koje su prijavili različiti marshali, pa server, a ne klijent, računa ukupan broj poena i automatski dodeljuje kaznu kad se pređe prag. Server takođe spaja duplirane prijave istog incidenta koje stignu od više marshala.

Pravila žive u zajedničkom domenskom paketu (`packages/domain`), a oba klijenta ih samo pozivaju:

- opis incidenta ima od 10 do 300 znakova, a krivina je broj od 1 do 30;
- kazneni poeni jedne kazne su od 0 do 3, a odbacivanje incidenta traži razlog;
- zbir kaznenih poena vozača računa se nad listom incidenata, a prag za long lap je 4 poena;
- moguć duplikat je prijava istog vozača, krivine i vrste incidenta u razmaku do 5 minuta; mobilna aplikacija na to upozori pre slanja, a backoffice pokazuje moguće duplikate uz svaki incident.

Konačnu odluku o poenima i duplikatima donosi server (KT2); klijenti prikazuju izračunavanje nad podacima koje vide.

### 4. Rad bez internet veze

Na stazi signal često nestaje, pa marshal može da kreira prijavu incidenta i bez veze. Prijava se čuva lokalno u aplikaciji i sinhronizuje sa serverom čim se veza vrati, a server tada proverava duplikate i primenjuje pravila. Detaljno u odeljku [Rad bez mreže (KT3)](#rad-bez-mreže-kt3).

### 5. Posao za osoblje na velikom ekranu

Direkcija trke koristi web aplikaciju na velikom ekranu u kojoj vidi tabelu svih incidenata trke, filtrira ih po stanju i vozaču, razmatra ih i izriče kazne.

### 6. Javno dostupan sadržaj

Javne stranice bez prijave prikazuju listu izrečenih kazni i stanje kaznenih poena po vozaču, pa ih navijači i pretraživači mogu otvoriti direktno.

## Rad bez mreže (KT3)

Pravila sinhronizacije (ponavljanje, ključ operacije, sukob, odbijanje, odjava) zapisana su u [docs/sinhronizacija.md](docs/sinhronizacija.md).

### Izabrani klijent: mobilna aplikacija marshala

**Čiji posao staje bez mreže i koliko dugo.** Staje posao marshala. Marshal stoji na svom postu pored krivine, daleko od zgrade staze. Za vreme trkačkog vikenda mobilnu mrežu deli i desetine hiljada gledalaca, pa signal na pojedinim krivinama nestaje ili je preopterećen. Prekid traje od nekoliko minuta do cele sesije (trening ili trka, 40–45 minuta), a na udaljenim delovima staze i ceo dan. Incident se pri tome ne ponavlja: ako marshal ne zabeleži pad ili preticanje kada se dogodi, ta prijava je izgubljena.

**Šta marshal tada mora da vidi i uradi.**
- Mora da prijavi incident u trenutku kada se dogodio, sa tim vremenom, jer je vreme dokaz za direkciju i za proveru duplikata.
- Mora da vidi svoje prijave i njihovo stanje kakvo je bilo pri poslednjem osvežavanju, i koje prijave još nisu stigle do direkcije.
- Mora da može da povuče pogrešnu prijavu.
- Mora da zna da li je povezan i od kada su podaci na ekranu.

**Koliko uređaja menja iste podatke.**
- Svaki marshal menja samo svoje prijave, i to sa svog telefona: pravi ih ili povlači.
- Direkcija (jedan do tri računara u race control-u) menja stanje svih prijava.
- Isti zapis menjaju najviše dvoje: marshal koji ga je prijavio (povlačenje) i direkcija (odluke). To je sukob iz stavke 3. Dva marshala mogu da prijave isti događaj, ali to su dva zapisa, a ne sukob.

**Zašto nije izabran backoffice.**
- Direkcija radi u race control-u, u zgradi staze, na žičanoj mreži, na istoj lokalnoj mreži sa serverom. Tu prekid nije uobičajeno stanje kao na stazi.
- Važnije je da direkcija bez servera ne sme ni da odlučuje. Kazneni poeni vozača sabiraju se iz prijava više marshala, a prag za long lap mora da proveri server u trenutku odluke (KT2). Odluka doneta nad zastarelim podacima mogla bi da dodeli kaznu dvaput ili da propusti prijavu koja je u međuvremenu stigla.
- Zato backoffice (desktop i pregledač) radi samo uz mrežu i kaže kada veze nema („Server nije dostupan…“, uz dugme „Pokušaj ponovo“).

**Šta bi se promenilo da je izabran backoffice.**
- Zajednički kôd ostaje isti: `Outbox`, `RetryPolicy`, `OfflineIncidentFeed` i portovi `OperationQueue` i `LocalIncidentStore` su u `packages/blocs`.
- Drift baza i adapteri prešli bi u `apps/backoffice` (samo za desktop; u pregledaču bez baze, uslovnim importom).
- U red bi išle odluke direkcije (`DecisionDto`) umesto prijava.
- Sukob bi bio između dva računara direkcije (dve odluke o istom incidentu, `InvalidTransition`).
- Mobilna aplikacija bi radila samo uz mrežu.

### Šta radi bez mreže i šta se čuva na telefonu

| Ekran | Bez mreže |
| --- | --- |
| lista mojih prijava (`/incidents`) | da, samo iz lokalne baze (SQLite, drift) |
| detalj prijave (`/incidents/:id`) | da, iz iste baze |
| nova prijava (`/incidents/new`) | da, prijava ide u red na telefonu |
| povlačenje prijave (na detalju) | da, ide u red; server odlučuje (pravilo sukoba) |
| prijava korisnika (`/login`) | namerno samo uz mrežu: lozinku proverava server, a na telefonu se ne čuva |

Na telefonu se čuva:
- poslednje stanje prijava ovog marshala, kakvo ih je poslao server (`IncidentDto` kao JSON, tabela `stored_incidents`);
- vreme poslednjeg uspešnog osvežavanja;
- red neposlatih i odbijenih operacija (`queued_operations`);
- prijava korisnika (token), u Keychain-u.

Unapred se ne preuzima ništa drugo: marshalu trebaju samo njegove prijave, a spisak vozača je u aplikaciji.

Ekran stalno pokazuje stanje veze i vreme poslednjeg osvežavanja. Kada osvežavanje ne uspe, podaci ostaju na ekranu, uz razlog.

**Istekla prijava** ne briše ništa: red staje i nastavlja posle nove prijave istog korisnika.

**Odjava**, i bez mreže, briše prijave i vreme osvežavanja, ali ne i neposlate operacije. Ako ih ima, aplikacija pre odjave kaže koliko ih je i da će biti poslate kada se isti marshal ponovo prijavi.

**Drugi korisnik** na istom telefonu ne vidi tuđe podatke ni tuđe neposlate operacije, i one se ne šalju njegovom prijavom.

### Sopstveni plugin: pozicija marshala (`plugins/marshal_location`)

Prijava nosi poziciju marshala u trenutku prijave, da direkcija vidi gde je incident prijavljen (backoffice je prikazuje u bočnom panelu). GPS radi i bez mreže.

- Nativni kôd je u Swift-u, nad CoreLocation-om: `plugins/marshal_location/ios/marshal_location/Sources/marshal_location/MarshalLocationPlugin.swift`. Plugin pita za dozvolu prvi put, zatim traži jednu svežu poziciju i čeka je najviše 15 s.
- Veza Darta i Swift-a definisana je na jednom mestu, u Pigeon-u: `plugins/marshal_location/pigeons/location_api.dart`. Generisani fajlovi su `lib/src/location_api.g.dart` i `LocationApi.g.swift`.
- Aplikacija koristi mogućnost kroz port `MarshalLocator` iz `packages/blocs` (i `LocationBloc`). Plugin je samo adapter (`apps/mobile/lib/data/plugin_marshal_locator.dart`), a da li je pozicija dovoljno tačna odlučuje domen (`MarshalPosition.parse`, najviše 500 m).
- Na platformi bez implementacije (Android, pregledač, macOS) aplikacija radi i na formi piše „Lokacija nije dostupna na ovom uređaju. Prijava ide bez pozicije.“ Isto tako kaže kada je dozvola odbijena ili je lokacija isključena. Prijava nikad ne čeka na poziciju.

Na iOS simulatoru se pozicija zadaje u meniju **Features → Location** (na primer **Custom Location…**).

### Kako se proverava rad bez mreže

Pošto se šema baze promenila (`db/init/004_offline.sql`), bazu treba jednom napraviti iznova:

    docker compose down -v && docker compose up --build

Marshal (`marshal1`) radi u mobilnoj aplikaciji na iOS simulatoru, a direkcija (`director1`) u backoffice-u na macOS-u.

**Prekid veze.** Server se zaustavlja sa `docker compose stop server`, a pokreće sa `docker compose start server`. Na simulatoru avionski režim i isključen Wi-Fi ne prekidaju vezu do `localhost`-a. Zato u debug build-u meni na listi incidenata (⋮) ima i **Prekini vezu (demo)**: mobilna aplikacija tada nema vezu, a server i backoffice rade dalje, što treba za sukob. Na pravom telefonu (`--dart-define=API_URL=http://<ip računara>:8080`) isto radi avionski režim.

1. **Lokalna baza kao izvor.** Kad se veza prekine i ekran osveži, traka na vrhu kaže „Nema veze sa serverom · prikazani su podaci od …“, a lista ostaje.
   Aplikaciju zatim treba ugasiti i pokrenuti bez veze: otvara se sa prijavljenim marshalom i poslednjim podacima.
2. **Operacija bez mreže, tačno jednom.** Bez veze treba prijaviti incident: odmah je na listi sa oznakom „Čeka slanje“, a iznad liste piše koliko operacija čeka i zašto. Zatim aplikaciju treba ugasiti, pokrenuti je ponovo (operacija je i dalje tu) i vratiti vezu. Red šalje sam, najkasnije za 60 s (ili odmah na „Pošalji sada“).
   U bazi je jedan zapis:

       docker compose exec db psql -U race -d race_direction -c "select id, reported_at from incidents order by reported_at desc limit 3"
       docker compose exec db psql -U race -d race_direction -c "select user_id, key, status from idempotency_keys"

   Isti zahtev dvaput sa istim ključem (isti odgovor, jedan zapis) i isti ključ sa drugim telom proverava `./scripts/smoke.sh`, deo „KT3“.
3. **Sukob.** U mobilnoj aplikaciji treba prekinuti vezu, otvoriti jednu od prijava `i-16`–`i-19` i povući je (oznaka „Povlačenje čeka slanje“). U backoffice-u direkcija za to vreme potvrdi istu prijavu. Kada se veza vrati, povlačenje je odbijeno: na listi i na detalju stoji „Povlačenje prijave nije prihvaćeno“ sa razlogom („Direkcija je u … potvrdila ovu prijavu, pre nego što je povlačenje stiglo. Prijava ostaje.“), a oba klijenta prikazuju istu, potvrđenu prijavu. Poruka ostaje i posle gašenja aplikacije, dok marshal ne pritisne „U redu“.
4. **Odjava sa neposlatim operacijama.** Bez veze treba prijaviti incident pa se odjaviti: aplikacija kaže da operacija ostaje. Zatim se prijavljuje `marshal2` (uz vezu): ne vidi tuđu prijavu i ne šalje je. Posle ponovne prijave `marshal1` prijava odlazi.
5. **Plugin.** Na simulatoru se pozicija prikazuje na formi. Ako se dozvola odbije (Settings → Privacy → Location na simulatoru), forma to kaže. Mobilna aplikacija u pregledaču, gde plugin nema implementaciju, kaže da lokacija nije dostupna:

       cd apps/mobile && flutter run -d chrome -t lib/main_fake.dart

## Pokretanje

Potrebno: Flutter 3.47.7, Docker Desktop (baza i server) i Xcode sa iOS simulatorom. Razvijamo na macOS-u. Projekat je pub workspace, pa se paketi razrešavaju jednom iz korena.

### Server i baza (iz čistog klona)

    git clone <URL>
    cd tim-18
    cp .env.example .env
    docker compose up --build
    flutter pub get

`.env.example` sadrži razvojne vrednosti i radi bez izmena. Docker Compose podiže PostgreSQL sa šemom i početnim podacima (15 incidenata, 5 vozača, tri naloga) i server na `http://localhost:8080`. Terminal ostaje otvoren dok server radi.

Provera servera pozivima mimo aplikacija (curl): `./scripts/smoke.sh`. Zaustavljanje: `Ctrl+C`. Baza se pravi iznova sa `docker compose down -v` (početni podaci se učitavaju samo pri prvom podizanju).

### Klijenti (u drugom terminalu)

Mobilna aplikacija (marshal) na iOS simulatoru:

    xcrun simctl boot <id simulatora>
    cd apps/mobile
    flutter run -d <id uređaja>

Backoffice (direkcija), na macOS-u i u pregledaču:

    cd apps/backoffice
    flutter run -d macos
    flutter run -d chrome

Id uređaja se dobija sa `flutter devices`. Aplikacije traže server na `localhost:8080` (Android emulator koristi `10.0.2.2`), a drugu adresu zadaje `--dart-define=API_URL=http://<adresa>:8080`.

### Demo nalozi

Lozinka za sve naloge je `demo1234` (u bazi samo kao bcrypt heš).

| Nalog | Uloga | Aplikacija |
| --- | --- | --- |
| `marshal1` | marshal | mobilna |
| `marshal2` | marshal | mobilna |
| `director1` | direkcija | backoffice |

Prijava u pogrešnu aplikaciju je odbijena sa objašnjenjem ("Backoffice je za osoblje trke."). Prijava ostaje posle ponovnog pokretanja (bezbedno skladište platforme) i ističe posle vremena iz `SESSION_MINUTES` u `.env`.

### Bez servera

Obe aplikacije mogu da rade i nad lažnim podacima u memoriji (KT1), bez izmene ekrana:

    cd apps/mobile && flutter run -t lib/main_fake.dart
    cd apps/backoffice && flutter run -d macos -t lib/main_fake.dart

U gornjem meniju se tada mogu izazvati greška sledećeg zahteva i prazna lista, da se vide sva stanja ekrana.

### Testovi

    cd packages/domain && dart test -p vm,chrome
    cd packages/blocs && dart test -p vm,chrome
    cd packages/contract && dart test -p vm,chrome
    cd packages/mapping && dart test -p vm,chrome
    cd packages/api_client && dart test
    cd apps/server && dart test                 # testovi sa bazom traže: docker compose up -d db
    cd plugins/marshal_location && flutter test
    cd apps/mobile && flutter test
    cd apps/backoffice && flutter test

Posle izmene tabela u `apps/mobile/lib/data/app_database.dart` ili Pigeon definicije plugina generisani kôd se pravi iznova:

    cd apps/mobile && dart run build_runner build --delete-conflicting-outputs
    cd plugins/marshal_location && dart run pigeon --input pigeons/location_api.dart && dart format .

Backoffice ima prečice na tastaturi (spisak na F1).
