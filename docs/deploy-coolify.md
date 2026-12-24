# Deploy serwera na Coolify

Serwer to jeden kontener z `domownik_server/Dockerfile` plus PostgreSQL. Konfiguracja idzie wyłącznie przez zmienne
środowiskowe `SERVERPOD_*`, które nadpisują `config/production.yaml` (wartości `examplepod.com` w tym pliku to
placeholdery). Pełna lista zmiennych: [Serverpod configuration reference](https://docs.serverpod.dev/concepts/lookups/configuration-reference).

Logowanie jest tylko przez Google: bez `googleClientSecret` serwer wstanie, ale nikt się nie zaloguje.

## 1. PostgreSQL

1. **+ New Resource → Database → PostgreSQL**, wersja 16 lub nowsza (najlepiej obraz `ghcr.io/serverpod/postgres:16`,
   ten sam co lokalnie).
2. Baza np. `domownik`, użytkownik `postgres`, hasło. **Nie** wystawiaj jej publicznie.
3. Zapisz wewnętrzny host (nazwa z „Postgres URL (internal)”).
4. Włącz **Scheduled Backups**.

## 2. Aplikacja

1. **+ New Resource → Application → Private Repository (GitHub App)**, repo `domownik`, branch `main`.
2. **Build Pack: Dockerfile**, Base Directory `/`, Dockerfile Location `/domownik_server/Dockerfile`. Kontekstem musi
   być root repo (Dockerfile kopiuje `pubspec.lock`, `domownik_server` i `domownik_client`; kod Serverpoda generuje
   się w trakcie builda).
3. **Ports Exposes:** `8080`. **Domains:** `https://api.twojadomena.pl:8080` (`:8080` = port w kontenerze; HTTPS
   załatwia Coolify). Insights (8081) i web (8082) zostaw niewystawione.
4. Healthcheck wyłączony (obraz to alpine bez `curl`).

## 3. Zmienne środowiskowe

Sekrety: `openssl rand -hex 32` (dla `jwtHmacSha512PrivateKey`: `openssl rand -hex 64`). Raz ustawionych nie zmieniaj:
nowe klucze JWT wylogują wszystkich.

```
SERVERPOD_APPLY_MIGRATIONS=true

SERVERPOD_API_SERVER_PUBLIC_HOST=api.twojadomena.pl
SERVERPOD_API_SERVER_PUBLIC_PORT=443
SERVERPOD_API_SERVER_PUBLIC_SCHEME=https
SERVERPOD_INSIGHTS_SERVER_PUBLIC_HOST=localhost
SERVERPOD_WEB_SERVER_PUBLIC_HOST=localhost

SERVERPOD_DATABASE_HOST=<wewnętrzny host z kroku 1>
SERVERPOD_DATABASE_PORT=5432
SERVERPOD_DATABASE_NAME=domownik
SERVERPOD_DATABASE_USER=postgres
SERVERPOD_DATABASE_REQUIRE_SSL=false

SERVERPOD_PASSWORD_database=<hasło bazy>
SERVERPOD_PASSWORD_serviceSecret=<losowe>
SERVERPOD_PASSWORD_jwtHmacSha512PrivateKey=<losowe, 64 bajty>
SERVERPOD_PASSWORD_jwtRefreshTokenHashPepper=<losowe>
SERVERPOD_PASSWORD_googleClientSecret=<JSON klienta "web" z Google Cloud, jedna linia>
```

- Przy `googleClientSecret` zaznacz **Is Literal** (JSON ma cudzysłowy i klamry).
- Wielkość liter po `SERVERPOD_PASSWORD_` ma znaczenie.
- Opcjonalnie: załączniki na S3/R2/Garage (`SERVERPOD_PASSWORD_s3Bucket`, `…s3Region`, `…s3Endpoint`,
  `…AWSAccessKeyId`, `…AWSSecretKey`; bez nich trafiają do bazy) i E-mail Domownika (`…inboxImapHost`,
  `…inboxImapUser`, `…inboxImapPassword`, …). Opis kluczy: `domownik_server/config/passwords.example.yaml`.
- `…s3Endpoint` najlepiej pod publicznym adresem: pliki ponad 5 MB telefon wysyła prosto tam. Mniejsze (w tym zdjęcia
  profilowe) dojdą przez serwer także pod adres wewnętrzny.
- Opcjonalnie: kto może założyć gospodarstwo (`SERVERPOD_PASSWORD_householdFounders`, e-maile kont Google po przecinku,
  `*` = każdy). Bez tego zakłada je tylko pierwsza osoba, a każda następna potrzebuje kodu zaproszenia. Obcy może się
  zalogować, ale bez gospodarstwa niczego nie użyje, w tym Gemini. Ustaw to przed założeniem drugiego gospodarstwa
  na tym samym serwerze.
- Opcjonalnie, ale bez tego apka nie czyta zdjęć: Gemini (`SERVERPOD_PASSWORD_geminiApiKey`, klucz z Google AI Studio,
  z projektu z włączonymi płatnościami: na darmowym planie Google może używać treści do ulepszania modeli). Czyta
  paragony, pudełka leków, dokumenty i przepisy ze zdjęć, układa reguły pakowania i sprawdza maile z E-maila
  Domownika. Serwer sam bierze najtańszy model Flash-Lite dostępny dla klucza; `…geminiModel` wymusza inny. Bez klucza
  zdjęcia są tylko załączane, a maile czytają same reguły.

## 4. Deploy

**Deploy**, potem w logach: zastosowane migracje i start serwera na 8080. `https://api.twojadomena.pl/` ma odpowiadać
Serverpodem, nie 502. Włącz **Automatic Deployment**, żeby push na `main` wdrażał sam:
„CD” wydaje apki dopiero, gdy serwer działa w wersji z `main` (`docs/release.md`). Wersję podaje
`curl -X POST -H 'Content-Type: application/json' -d '{}' https://api.twojadomena.pl/serverVersion/current`; ma być
taka jak z `scripts/server_version.sh`.

## 5. Aplikacja

Adres serwera wpisuje się na ekranie logowania (`api.twojadomena.pl` wystarczy, https jest domyślne); apka zapamiętuje
go na telefonie. `SERVER_URL` w `domownik_flutter/.env` tylko wypełnia to pole na start.

Google: identyfikatory klientów (`GOOGLE_CLIENT_ID`, `GOOGLE_SERVER_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`) są wkompilowane w
apkę z `.env` i muszą pochodzić z tego samego projektu Google Cloud co `googleClientSecret` na serwerze. Bez nich
ekran logowania mówi, że ta wersja nie ma logowania Google.
