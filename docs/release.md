# Wydawanie apki (Android, iOS, macOS, Windows)

Identyfikator apki na obu platformach: **`dev.kowalinski.domownik`**. Rozszerzenia iOS:
`dev.kowalinski.domownik.DomownikWidgets` i `dev.kowalinski.domownik.ShareExtension`. App Group:
`group.dev.kowalinski.domownik`. Team Apple: `KWQW4NSRZ4`.

CD działa jak w mobile-topwr: push na `main`, który podnosi `version:` w `domownik_flutter/pubspec.yaml`, buduje
apkę i wysyła ją do Google Play (ścieżka testów wewnętrznych) i TestFlight (testerzy wewnętrzni). Każdą platformę
można też odpalić ręcznie: Actions → „CD - Android” / „CD - iOS and macOS” / „CD - Windows” → Run workflow.
Pliki: `.github/workflows/cd.yaml`, `deploy_android.yaml`, `deploy_apple.yaml`, `deploy_windows.yaml`,
`domownik_flutter/{android,ios}/fastlane/`.
Ten sam push wysyła też apkę na macOS do TestFlight i instalator Windows do wydań na GitHubie (sekcja 7).

Zanim cokolwiek wyjdzie do testerów, „CD” na `main` uruchamia wszystkie sprawdzenia z `ci.yaml` (testy apki i serwera,
analiza, build web). Serwer wdraża osobno Coolify po tym samym pushu (**Automatic Deployment**), „CD” na niego nie czeka.
Gdy wdrożenie w Coolify padnie, a zmieniły się synchronizowane tabele, nowa apka zacznie się synchronizować dopiero
z nowym serwerem.

Numer builda (`+N` w `version:`) musi rosnąć przy każdym wydaniu: obie sklepowe konsole odrzucają powtórzony.

## 1. Klienci Google (logowanie)

Google Cloud Console → projekt Domownika → Google Auth Platform → **Clients**. Stare klienty dla
`space.serverpod.domownik` usuń.

1. **Web application** (sprawdza tokeny na serwerze). W **Authorized redirect URIs**
   dodaj `http://127.0.0.1:47836/googlesignin`: tędy przeglądarka wraca do apki na komputerze (sekcja 7). Pobierz JSON:
   `jq -c . client_secret_*.json` → zmienna `SERVERPOD_PASSWORD_googleClientSecret` w Coolify (Is Literal).
   Jego Client ID → `GOOGLE_CLIENT_ID` i `GOOGLE_SERVER_CLIENT_ID` w `.env` apki.
2. **iOS**: bundle ID `dev.kowalinski.domownik`, Team ID `KWQW4NSRZ4`.
   - Client ID → `GOOGLE_IOS_CLIENT_ID` w `.env`,
   - „iOS URL scheme” (`com.googleusercontent.apps.…`) → `GOOGLE_REVERSED_CLIENT_ID` w
     `domownik_flutter/ios/Flutter/GoogleSignIn.xcconfig` (commitujesz, to nie sekret).
3. **Android**: package `dev.kowalinski.domownik` + SHA-1. Jeden klient na każdy klucz, którym podpisana bywa
   apka (ta sama nazwa pakietu, inne SHA-1):
   - debug (`flutter run`):
     `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`
   - klucz Google Play (apka z Play jest przepodpisana przez Google): Play Console → Test and release →
     App integrity → App signing → „App signing key certificate” SHA-1,
   - klucz uploadu (tylko jeśli instalujesz AAB/APK podpisany nim z pominięciem Play).

   ID klienta Android nigdzie się nie wpisuje, ale bez pasującego klienta Google zwraca błąd 10.

`.env` apki (lokalnie i jako sekret `APP_ENV` w GitHubie) wygląda tak:

```
SERVER_URL=https://api.domownik.kowalinski.dev/
SENTRY_DSN=
SENTRY_ENVIRONMENT=production
GOOGLE_CLIENT_ID=<web>.apps.googleusercontent.com
GOOGLE_IOS_CLIENT_ID=<ios>.apps.googleusercontent.com
GOOGLE_SERVER_CLIENT_ID=<web>.apps.googleusercontent.com
GOOGLE_REDIRECT_URI=
```

## 2. Android: Google Play

1. **Klucz uploadu** (raz, trzymaj kopię w menedżerze haseł):
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. **Play Console → Create app**, potem pierwszy build **ręcznie** (API Play nie umie wysłać pierwszego):
   `domownik_flutter/android/key.properties` (gitignorowany):
   ```
   storeFile=upload-keystore.jks
   storePassword=…
   keyAlias=upload
   keyPassword=…
   ```
   z `upload-keystore.jks` obok, `flutter build appbundle --release`, i plik
   `build/app/outputs/bundle/release/app-release.aab` wgraj w Test and release → Testing → Internal testing.
   Zgódź się na Play App Signing. Dodaj testerów (listę e-maili) do ścieżki wewnętrznej.
3. **Konto serwisowe** do wysyłki z CI: Google Cloud Console → IAM → Service accounts → Create (bez ról) →
   Keys → Add key → JSON. Play Console → Users and permissions → Invite new users → e-mail konta serwisowego,
   uprawnienia do tej apki: „Release to testing tracks” (i „View app information”).

Bez `key.properties` release buduje się kluczem debug (żeby `flutter run --release` działał), ale Play go odrzuci.

## 3. iOS: App Store Connect + fastlane match

1. **developer.apple.com → Identifiers**:
   - App Groups: `group.dev.kowalinski.domownik`,
   - App IDs: `dev.kowalinski.domownik`, `dev.kowalinski.domownik.DomownikWidgets`,
     `dev.kowalinski.domownik.ShareExtension`, każdy z capability **App Groups** z tą grupą.
2. **App Store Connect → Apps → New App**: bundle ID `dev.kowalinski.domownik`, dowolne SKU. W TestFlight dodaj
   grupę testerów wewnętrznych.
3. **Klucz API**: App Store Connect → Users and Access → Integrations → App Store Connect API → Team Keys →
   Generate (rola App Manager). Zapisz Key ID, Issuer ID i plik `.p8` (do pobrania tylko raz).
4. **Repo dla match**: prywatne, puste repo na GitHubie (np. `domownik-certificates`). Klucz SSH dla CI:
   ```bash
   ssh-keygen -t ed25519 -f match_key -N "" -C domownik-ci
   ```
   `match_key.pub` dodaj jako Deploy key tego repo (bez zapisu wystarczy: CI czyta tylko).
   Jeśli mobile-topwr ma już repo match dla tego samego teamu, możesz użyć go zamiast nowego (ten sam
   `MATCH_PASSWORD`): Apple ogranicza liczbę certyfikatów dystrybucyjnych na team.
5. **Certyfikat i profile** (raz, z Maca, z dostępem do repo match):
   ```bash
   cd domownik_flutter/ios && bundle install
   ```
   ```bash
   MATCH_GIT_URL=git@github.com:<ty>/domownik-certificates.git bundle exec fastlane certificates
   ```
   Fastlane zapyta o hasło do zaszyfrowania repo (to `MATCH_PASSWORD`) i o logowanie do Apple (albo ustaw
   `APP_STORE_CONNECT_API_KEY_KEY_ID`, `…_ISSUER_ID`, `…_KEY_PATH`). Tworzy profile App Store dla wszystkich
   trzech identyfikatorów.

Lokalnie Xcode podpisuje automatycznie; lane `internal` przełącza cele na profile z match tylko w buildzie CI.

## 4. Sekrety w GitHubie

Settings → Environments → **cd** (powstaje przy pierwszym uruchomieniu; możesz dodać tam
wymaganie akceptacji) albo Settings → Secrets and variables → Actions:

| Sekret | Zawartość |
| --- | --- |
| `APP_ENV` | cały plik `.env` apki (sekcja 1) |
| `ANDROID_KEYSTORE_B64` | `base64 -w0 upload-keystore.jks` (na macOS `base64 -i upload-keystore.jks`) |
| `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | z kroku 2.1 |
| `PLAY_STORE_SERVICE_ACCOUNT_JSON_B64` | `base64 -w0` pliku JSON konta serwisowego |
| `MATCH_GIT_URL` | `git@github.com:<ty>/domownik-certificates.git` |
| `MATCH_PASSWORD` | hasło z kroku 3.5 |
| `MATCH_GIT_PRIVATE_KEY` | zawartość `match_key` (prywatny klucz) |
| `APP_STORE_CONNECT_API_KEY_KEY_ID`, `APP_STORE_CONNECT_API_KEY_ISSUER_ID` | z kroku 3.3 |
| `APP_STORE_CONNECT_API_KEY_P8_B64` | `base64` pliku `.p8` |
| `WINDOWS_UPDATE_KEY` | klucz, którym podpisane są aktualizacje na Windows (sekcja 7) |
| `DISCORD_WEBHOOK_URL` | opcjonalnie: powiadomienia o wydaniu i błędach |

## 5. Wydanie

1. Podnieś `version:` w `domownik_flutter/pubspec.yaml` (np. `0.1.0+1` → `0.1.1+2`) i zmerguj do `main`.
2. Gdy testy przejdą, workflow „CD” wyśle build do Google Play (internal) i TestFlight. Testerzy dostaną
   aktualizację w Play Store i w aplikacji TestFlight.

Gdy GitHub przez 15 minut nie znajdzie wolnego runnera (zwykle macOS), anuluje job, zanim ten ruszy. Wtedy „CD” samo
ponawia nieudane joby, najwyżej 11 razy (`.github/workflows/cd_retry.yaml`). Joby, które padły w trakcie, zostają
czerwone. Buildy odpalone ręcznie nie są ponawiane.

iOS i macOS budują się po kolei w jednym jobie (`deploy_apple.yaml`), żeby wydanie czekało na jeden runner macOS, a nie
dwa. Błąd jednej platformy nie zatrzymuje drugiej, ale job jest wtedy czerwony. Nie ponawiaj całego joba, bo App Store
Connect odrzuci numer builda, który już ma: Actions → „CD - iOS and macOS” → Run workflow na `main` → wybierz tylko
brakującą platformę.

## 6. Aktualizacje w apce (Android)

`core/app_update.dart` (`in_app_update`) przy starcie pyta Google Play o nowszy build. Jeśli jest, Play pokazuje
pytanie o aktualizację, pobiera ją w tle, a apka instaluje ją, gdy następnym razem zejdzie do tła (albo od razu przy
kolejnym starcie). Działa tylko w buildzie release zainstalowanym z Play (też ze ścieżki testów wewnętrznych); przy
`flutter run` i ręcznie wgranym APK tylko loguje ostrzeżenie. Na iOS o nowym buildzie powiadamia TestFlight.

Testowanie: Play Console → Test and release → Internal app sharing (albo dwa kolejne buildy na ścieżce
wewnętrznej), zainstaluj starszy, wydaj nowszy, otwórz apkę. Play czasem potrzebuje kilku minut i otwarcia strony
apki w Sklepie Play, zanim zgłosi aktualizację.

## 7. macOS (TestFlight) i Windows (wydania na GitHubie)

macOS wydaje `.github/workflows/deploy_apple.yaml` (razem z iOS), a Windows `deploy_windows.yaml`: razem z telefonami
albo ręcznie (Actions → „CD - iOS and macOS” / „CD - Windows” → Run workflow). Odpalone na innej gałęzi niż `main` tylko
budują i sprawdzają, nic nie wydają (instalator Windows jest wtedy w artefaktach przebiegu).
Na komputerze nie ma aparatu ani udostępniania do apki, a na Windows też widżetów i przypomnień.

### macOS

Ta sama apka w App Store Connect co na iOS i ci sami testerzy; TestFlight aktualizuje ją sam. Sekrety są te same co
dla iOS. Raz, przed pierwszym wydaniem:

1. App Store Connect → Apps → Domownik → obok „iOS App” **Add Platform** → **macOS**.
2. TestFlight → grupa testerów wewnętrznych: automatyczna dystrybucja ma obejmować także buildy macOS.
3. Certyfikat instalatora i profile macOS w repo match (z Maca, zmienne jak w sekcji 3.5; `MATCH_PASSWORD` ten sam):
   ```bash
   cd domownik_flutter/ios && MATCH_GIT_URL=git@github.com:<ty>/domownik-certificates.git bundle exec fastlane mac certificates
   ```

Dopóki tego nie ma, krok macOS w „CD” kończy się błędem; pozostałe platformy wydają się normalnie.

Kto miał apkę z `.dmg`: usuń ją z Aplikacji przed instalacją z TestFlight. Ma ten sam identyfikator, ale inny podpis,
więc macOS może raz zapytać o dostęp do jej danych albo pęku kluczy, a apka poprosić o ponowne logowanie.

### Windows

Instalator (`domownik_flutter/windows/installer/domownik.iss`, Inno Setup) trafia do
[wydań na GitHubie](https://github.com/simon-the-shark/domownik/releases/latest) i może go pobrać każdy. Instaluje się
bez uprawnień administratora. Nie ma płatnego certyfikatu, więc przy pierwszej instalacji SmartScreen może ostrzec o
nieznanym wydawcy: „Więcej informacji” → „Uruchom mimo to”.

Potem apka aktualizuje się sama (`core/windows_update.dart`, WinSparkle): co 6 godzin czyta `appcast.xml` z najnowszego
wydania, pyta o zgodę, pobiera instalator, sprawdza podpis i uruchamia się ponownie w nowej wersji. Kto używał apki z
zipa, instaluje ją raz instalatorem i usuwa stary folder; dane zostają.

Aktualizacje podpisuje klucz Ed25519 z sekretu **`WINDOWS_UPDATE_KEY`** (cały plik PEM). Jego publiczna połowa jest w
`windows/runner/Runner.rc` (`EdDSAPub`); `scripts/windows_appcast.sh` przerywa wydanie, gdy do siebie nie pasują.
**Trzymaj kopię klucza w menedżerze haseł:** GitHub nie pokaże go ponownie, a bez niego zainstalowane apki nie przyjmą
żadnej aktualizacji i każdy musi zainstalować nową wersję ręcznie. Nowy klucz:

```bash
openssl genpkey -algorithm ed25519 -out windows-update-key.pem
openssl pkey -in windows-update-key.pem -pubout -outform DER | tail -c 32 | base64   # do Runner.rc
gh secret set WINDOWS_UPDATE_KEY --env cd < windows-update-key.pem
```

### Logowanie i kalendarz

**Logowanie** otwiera Google w zwykłej przeglądarce, a ta wraca do apki przez adres `http://127.0.0.1:47836/googlesignin`
(`core/browser_sign_in.dart`). Ten adres musi być dopisany do klienta **Web application** (sekcja 1), inaczej Google pokaże
`redirect_uri_mismatch`; zmiana w konsoli działa czasem dopiero po kilku minutach. Kod z Google wymienia na sesję serwer,
więc w apce nie ma sekretu. Sesja leży w systemowym magazynie haseł.

Kalendarz Google łączy się tylko z telefonu; na komputerze widać to, co telefon zsynchronizował.
