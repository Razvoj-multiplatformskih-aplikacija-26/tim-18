# Sinhronizacija: red operacija, ponavljanje, sukob i odbijanje

Ovaj dokument je pravilo po kome radi kôd. Kad se pravilo promeni, menjaju se i dokument i kôd:

| Šta | Gde u kodu |
| --- | --- |
| pravilo ponavljanja | `packages/blocs/lib/src/outbox/retry_policy.dart` (`RetryPolicy`) |
| red na telefonu | `packages/blocs/lib/src/outbox/outbox.dart` (`Outbox`), tabela `QueuedOperations` u `apps/mobile/lib/data/app_database.dart` |
| ključ operacije na serveru | `apps/server/lib/src/api.dart` (`_once`), tabela `idempotency_keys` u `db/init/004_offline.sql` |
| pravilo sukoba | `packages/domain/lib/src/incident/withdrawal.dart` (`withdrawIncident`) i zaključavanje reda u `Api._withdraw` / `Api._decide` |
| testovi | `packages/blocs/test/outbox_test.dart`, `apps/server/test/offline_sync_test.dart` |

## Koje operacije rade bez mreže

| Operacija | Bez mreže? | Zašto |
| --- | --- | --- |
| prijava incidenta (marshal) | da | Marshal je na stazi i signal nestaje. Prijava pripada samo njemu, ne zauzima ništa o čemu odlučuje server, a id i vreme pravi telefon. |
| povlačenje sopstvene prijave (marshal) | da, uz pravilo sukoba ispod | Menja samo njegov zapis, ali direkcija u međuvremenu može da postupi po prijavi. |
| odluke direkcije (potvrda, razmatranje, kazna, odbacivanje) | ne | Backoffice radi samo uz mrežu. Kazneni poeni se sabiraju iz prijava više marshala, a prag za long lap mora da proveri server u trenutku odluke. |

## Red na telefonu

1. Operacija se prvo upiše u tabelu `queued_operations` u SQLite bazi na telefonu, pa se tek onda šalje. Ekran je odmah prikazuje (lista i detalj iz baze), uz oznaku „Čeka slanje“ ili „Povlačenje čeka slanje“.
2. Kad uđe u red, operacija dobija ključ (UUID v4, `newOperationKey()`). Ključ se čuva u redu i šalje se uz svaki pokušaj, u zaglavlju `Idempotency-Key`.
3. Operacije se šalju po redosledu kojim su napravljene. Dok prva ne prođe, sledeće čekaju, jer povlačenje mora da stigne posle prijave na koju se odnosi.
4. Prijava koja nikad nije poslata (0 pokušaja) povlači se samo uklanjanjem iz reda, pa server za nju nikad ne sazna. Prijava koja je bar jednom poslata možda je već stigla na server, pa se povlačenje šalje serveru posle nje.

## Pravilo ponavljanja

Ponovo se šalju:

- odgovor nije stigao: nema mreže, server je ugašen ili nije odgovorio za 10 s (`ApiClient.timeout`);
- greške servera `5xx`;
- odgovor koji aplikacija ne ume da pročita (na primer HTML stranica prijave na Wi-Fi mrežu staze);
- `409 idempotency_key_in_use`: prvi pokušaj sa istim ključem se još obrađuje.

Vreme između pokušaja: 2 s posle prvog neuspeha, zatim svaki put duplo duže (4, 8, 16, 32 s), najviše 60 s.

Slanje počinje bez akcije korisnika:

- pri pokretanju aplikacije i posle svake prijave (sve što je ostalo od ranije);
- odmah posle nove operacije;
- po tajmeru iz pravila ponavljanja;
- kad osvežavanje uspe da dobije odgovor od servera (veza se vratila);
- kad se aplikacija vrati u prvi plan.

Korisnik može da pritisne i „Pošalji sada“.

Red staje kada:

- je prazan;
- server odbije operaciju (`4xx` sa pravilom): operacija izlazi iz reda i nikad se više ne šalje (pogledati odbijanje ispod);
- prijava istekne (`401`): ništa se ne šalje dok se isti korisnik ponovo ne prijavi, a operacije ostaju u redu.

Prolazne greške nikad ne brišu operaciju.

Poseban slučaj je povlačenje koje dobije `404 not_found`: prijave više nema, što je i bila namera, pa se računa kao uspeh.

## Ključ na serveru (Idempotency-Key)

- Ključ pripada korisniku: par (korisnik, ključ). Isti ključ drugog korisnika je novi zahtev.
- Isti ključ i isto telo (isti metod, putanja i telo, SHA-256): server vraća sačuvan odgovor, sa zaglavljem `idempotent-replayed: true`, i ne pravi novi efekat. To važi i za odbijanje: isti zahtev dobija isto odbijanje.
- Isti ključ sa drugim telom: `422 idempotency_key_reused`. To je greška klijenta, ne ponavlja se.
- Isti ključ dok se prvi zahtev još obrađuje: `409 idempotency_key_in_use`, pa klijent pokuša kasnije. Ako prvi pokušaj nije završen ni posle 60 s (na primer server je stao usred obrade), ključ se oslobađa.
- Odgovor `5xx` se ne pamti, pa sledeći pokušaj radi ponovo.
- Server pamti ključ 72 sata, od petka (trening) do nedelje (trka). Prijava poslata posle toga ipak se ne upisuje dvaput: server je prepoznaje po id-ju (`ON CONFLICT (id) DO NOTHING`) i vraća postojeću.

## Čije vreme važi

- Vreme incidenta je vreme na telefonu, kada je marshal napravio prijavu, a ne vreme kada je prijava stigla. Prijava napravljena bez signala u 14:05 ostaje prijava od 14:05. Zato provera duplikata (isti vozač, krivina i vrsta u razmaku do 5 minuta) radi i za zakasnele prijave. Server prihvata vreme iz budućnosti najviše 5 minuta unapred (pogrešan sat telefona), a sve preko toga zamenjuje svojim vremenom.
- O redosledu kod sukoba odlučuje vreme kada je izmena stigla na server, ne vreme kada je napravljena (pogledati ispod).
- Vreme odluke direkcije je vreme servera.

## Pravilo sukoba: prva izmena koja stigne na server važi

Sukob nastaje kada marshal bez signala povuče svoju prijavu, a direkcija za to vreme (uz mrežu) potvrdi prijavu, uzme je u razmatranje, izrekne kaznu ili je odbaci. Te dve izmene se isključuju.

Pravilo: važi izmena koja je prva stigla na server.

- Ako je povlačenje stiglo prvo, prijava se briše. Zakasnela odluka direkcije dobija `404 not_found`, a backoffice to kaže i ponovo učitava listu.
- Ako je odluka direkcije stigla prva, povlačenje se odbija sa `409 not_withdrawable`. Odbijanje nosi podatke pravila: stanje (`stage`) i vreme odluke (`at`). Prijava ostaje.

Zašto ovo pravilo, a ne neko drugo:

- Nije izabrano „važi poslednja izmena“: povlačenje bi tada obrisalo prijavu po kojoj je kazna već izrečena i već javljena timu vozača (spoljni servis), a kazneni poeni bi se promenili posle odluke.
- Nije izabrano „korisnik bira“: na stazi nema vremena za to, a odluka o incidentu pripada direkciji.
- Nije izabrano ni „važi izmena koja je ranije napravljena“: vremenu na telefonu ne može da se veruje za redosled, a direkcija je odlučivala nad onim što je u tom trenutku bilo na serveru.

Oba ishoda zaključavaju isti red u bazi (`SELECT … FOR UPDATE`), pa i kada stignu istovremeno, prolazi tačno jedan.

### Ista namera nije sukob

- Dva marshala prijave isti događaj (isti vozač, krivina i vrsta u razmaku do 5 minuta). Obe prijave se čuvaju, niko nikome ništa ne prepisuje. Direkcija ih u backoffice-u vidi kao moguće duplikate i jednu odbacuje sa razlogom „duplikat“.
- Ista prijava stigne dvaput (izgubljen odgovor, novi pokušaj sa istim ključem ili, posle 72 sata, novi ključ sa istim id-jem). Upisuje se jednom, a odgovor je isti.
- Povlačenje prijave koje više nema (već povučena, na primer sa drugog telefona istog marshala). Računa se kao uspeh.

## Odbijena operacija

Server odbija operaciju kada je prekršeno pravilo: zakasnelo povlačenje, opis ili krivina van granica po novom pravilu na serveru, pozicija previše netačna, tuđa prijava. Tada:

1. Operacija ostaje u bazi telefona označena kao odbijena, zajedno sa greškom sa servera (kôd i podaci pravila). Više se ne šalje.
2. Lokalno stanje se vraća na stanje sa servera. Odbijena prijava više nije na listi, a odbijeno povlačenje skida oznaku „čeka“. Odmah se zatim osvežava lista sa servera.
3. Korisnik vidi karticu „Prijava nije prihvaćena“ ili „Povlačenje prijave nije prihvaćeno“, sa razlogom na srpskom: ista poruka kao kada pravilo proveri aplikacija (`text/error_messages.dart`). Uz razlog stoji i šta može dalje. Kartica je na listi incidenata i na detalju te prijave, i ostaje posle gašenja aplikacije, dok korisnik ne pritisne „U redu“. Tako korisnik saznaje i kada nije bio na tom ekranu ili je aplikacija u međuvremenu bila ugašena.

## Poruke korisniku

- „Nema veze sa serverom“ (traka na vrhu ekrana, ikonica precrtanog oblaka): odgovor nije stigao, a red radi sam.
- „Server je odbio …“ / „… nije prihvaćeno“: server je odgovorio „ne“, a razlog je napisan rečima.
- Tehnički tekst (kodovi, izuzeci) se nikad ne prikazuje.

## Odjava, istekla prijava i drugi korisnik

- Odjava (i bez mreže) briše podatke te prijave sa telefona: listu incidenata i vreme osvežavanja. Neposlate operacije se ne brišu. Ako ih ima, aplikacija pre odjave kaže koliko ih je i da će biti poslate kada se isti korisnik ponovo prijavi.
- Istekla prijava ne briše ništa. Red staje, aplikacija vraća korisnika na prijavu, a kada se isti korisnik prijavi, red nastavlja.
- Drugi korisnik na istom telefonu vidi samo svoje podatke. Lista prethodnog korisnika se briše pri njegovoj prijavi (`bindTo`). Tuđe neposlate operacije ostaju u bazi, ali ih ne vidi i ne šalju se njegovom prijavom: red se uvek čita po vlasniku.
