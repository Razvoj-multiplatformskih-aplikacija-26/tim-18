-- KT3: rad bez mreže.
-- Izvršava se samo pri prvom podizanju baze. Postojeća baza se pravi iznova sa
--   docker compose down -v && docker compose up --build

-- Ključevi ponovljenih operacija (zaglavlje Idempotency-Key).
-- Isti korisnik + isti ključ + isto telo -> server vraća sačuvan odgovor i ne radi ništa ponovo.
-- Isti ključ sa drugim telom -> 422 idempotency_key_reused.
-- status i body su NULL dok se prvi zahtev obrađuje (drugi isti tada dobija 409 idempotency_key_in_use).
-- Server ključ pamti 72 sata (trkački vikend, od petka do nedelje), videti docs/sinhronizacija.md.
CREATE TABLE idempotency_keys (
  user_id     text NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  key         text NOT NULL CHECK (char_length(key) BETWEEN 1 AND 255),
  fingerprint text NOT NULL,
  status      integer,
  body        text,
  created_at  timestamptz NOT NULL,
  PRIMARY KEY (user_id, key)
);

CREATE INDEX idempotency_keys_by_age ON idempotency_keys (created_at);

-- Pozicija marshala u trenutku prijave (plugin za lokaciju). Nije obavezna:
-- telefon bez te mogućnosti ili marshal koji nije dao dozvolu prijavljuje bez nje.
ALTER TABLE incidents
  ADD COLUMN position_lat      double precision CHECK (position_lat BETWEEN -90 AND 90),
  ADD COLUMN position_lon      double precision CHECK (position_lon BETWEEN -180 AND 180),
  ADD COLUMN position_accuracy double precision CHECK (position_accuracy BETWEEN 0 AND 500),
  ADD CONSTRAINT position_all_or_nothing CHECK (
    (position_lat IS NULL AND position_lon IS NULL AND position_accuracy IS NULL)
    OR (position_lat IS NOT NULL AND position_lon IS NOT NULL AND position_accuracy IS NOT NULL)
  );

-- Još prijava marshal1 u stanju "prijavljen", da se sukob (povlačenje bez mreže
-- dok direkcija potvrđuje) može pokazati više puta, u bilo koje doba dana.
-- Vreme je relativno u odnosu na podizanje baze.
INSERT INTO incidents
  (id, reporter_id, rider_id, kind, description, turn, reported_at, position_lat, position_lon, position_accuracy)
VALUES
  ('i-16','u-marshal-1','r-27','trackLimits','Izlazak van linije staze na izlazu iz krivine 2.',2,
     now() - interval '40 minutes', 43.99752, 11.37190, 6),
  ('i-17','u-marshal-1','r-63','illegalOvertake','Preticanje pod žutom zastavom posle pada u krivini 6.',6,
     now() - interval '30 minutes', NULL, NULL, NULL),
  ('i-18','u-marshal-1','r-44','dangerousRiding','Naglo kočenje ispred vozača koji je pokušavao preticanje.',10,
     now() - interval '20 minutes', 43.99410, 11.37625, 12),
  ('i-19','u-marshal-1','r-90','trackLimits','Sva četiri prelaska linije u krivini 15 u istom krugu.',15,
     now() - interval '10 minutes', NULL, NULL, NULL);
