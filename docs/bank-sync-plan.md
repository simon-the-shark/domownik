# Plan: transakcje z banku przez Enable Banking (tryb testowy, jedno gospodarstwo)

Stan: zaimplementowane (kroki 1–6), czeka na krok 0 (konfiguracja) i krok 7 (sprawdzenie na prawdziwych danych). Data: 2026-12-11.

Różnice względem pierwotnego planu, wprowadzone przy implementacji:
- Zamiast osobnej trasy `/more/settings/bank` jest karta „Bank” w Ustawieniach → Połączenia (jak ToMojDom i Cookidoo); URL-e się nie zmieniają.
- Rozłączenie działa od razu, jak przy ToMojDom (bez paska Cofnij): wycofanie zgody w banku jest nieodwracalne, a ponowne połączenie to dwa kliknięcia.
- Dopasowanie do wydatku: ±3 dni (płatności kartą księgują się do 3 dni później), ten sam płacący, ta sama kwota i waluta.
- Klucz konfiguracji `enableBankingRedirectUrl` (adres powrotu musi być identyczny z zarejestrowanym w Enable Banking); trasa `/bank/callback` jest montowana pod jego ścieżką.
- Modele serwerowe (`BankConnection`, `BankAccount`, `BankAuthState`) mają `serverOnly: true`, więc nie trafiają nawet do wygenerowanego klienta.
- Strona powrotu z banku ma przyciski `domownik://app/more/settings` (apka) i `/more/settings` (web).
- Nowa zależność apki: `url_launcher` (otwarcie strony banku), tylko przez `core/open_url.dart`.

## Cel i zakres

Domownik pobiera transakcje z kont bankowych naszego gospodarstwa i pokazuje je jako propozycje wydatków w „Do przejrzenia”. Nic nie zapisuje się samo, zgodnie ze spec („dane z maili i zdjęć: apka wypełnia, człowiek zatwierdza”).

Na razie **tylko tryb testowy**:

- Enable Banking w trybie **Restricted Production**: prawdziwe dane, za darmo, ale tylko z kont, które sami podłączymy w panelu Enable Banking. Bez umowy i weryfikacji firmy.
- Funkcja działa **tylko dla gospodarstw z listy w `passwords.yaml`** (na start: nasze). U innych gospodarstw karta w ustawieniach się nie pokazuje, a endpointy zwracają „niedostępne”.
- Przejście na płatną wersję dla wszystkich to osobna decyzja na później (umowa, KYB, RODO). Kod ma działać bez zmian, wymienia się tylko klucze i usuwa listę gospodarstw.

Poza zakresem: inicjowanie przelewów (PIS), import CSV, automatyczne tworzenie wydatków bez zatwierdzenia.

## Bezpieczeństwo (zasady dla całej implementacji)

1. **Tylko odczyt.** Używamy wyłącznie AIS (podgląd rachunku). Przez to API nie da się wykonać żadnej operacji na pieniądzach.
2. **Domownik nigdy nie widzi danych logowania do banku.** Użytkownik loguje się na stronie banku i zatwierdza zgodę w aplikacji banku (IKO, mBank, Moje ING…).
3. **Klucz prywatny aplikacji Enable Banking jest tylko na serwerze**, w `config/passwords.yaml` (`enableBankingAppId`, `enableBankingPrivateKey`). Nigdy nie trafia do apki, `.env` ani logów.
4. **Identyfikator sesji Enable Banking** (daje dostęp do historii rachunku) jest w tabeli `database: server` i nigdy nie jest synchronizowany na telefony.
5. **Parametr `state`** przy podłączaniu banku to losowy, jednorazowy nonce zapisany na serwerze, ważny 15 minut i powiązany z gospodarstwem i osobą. Zabezpiecza przed podrobionym powrotem z banku (CSRF).
6. Każdy endpoint sprawdza, czy wołający należy do gospodarstwa (jak `_checkMember` w `apartment_endpoint.dart`) i czy gospodarstwo jest na liście testowej.
7. **Logi bez danych osobowych:** bez IBAN, opisów transakcji, nazw kontrahentów i kwot. Logujemy tylko liczby („pobrano 12 transakcji”) i kody błędów.
8. **Minimum danych:** na telefon trafiają tylko pola potrzebne do propozycji wydatku, a IBAN tylko zamaskowany (`•• 1234`). Odrzucone propozycje usuwamy po 90 dniach.
9. **Rozłączenie** usuwa sesję po stronie Enable Banking (`DELETE /sessions/{id}`) i nasze wiersze serwerowe. Wygaśnięcie zgody w banku (zwykle 90–180 dni) pokazuje w ustawieniach „Połącz ponownie”.

## Jak działa Enable Banking (to, czego używamy)

Wszystkie wywołania idą do `https://api.enablebanking.com` z nagłówkiem `Authorization: Bearer <JWT>`. JWT podpisujemy RS256 kluczem prywatnym aplikacji: nagłówek `kid` = id aplikacji, `iss: "enablebanking.com"`, `aud: "api.enablebanking.com"`, `iat`, `exp` (maks. 24 h, u nas 1 h).

| Krok | Wywołanie |
| --- | --- |
| Lista banków | `GET /aspsps?country=PL` |
| Start zgody | `POST /auth` z `aspsp {name, country: "PL"}`, `access.valid_until`, `state`, `redirect_url`, `psu_type: "personal"`; zwraca `url` banku |
| Powrót z banku | bank przekierowuje na `redirect_url?code=…&state=…` |
| Sesja | `POST /sessions {code}`; zwraca `session_id`, listę kont (`uid`, IBAN, nazwa) i `access.valid_until` |
| Transakcje | `GET /accounts/{uid}/transactions?date_from=…` (stronicowanie przez `continuation_key`) |
| Rozłączenie | `DELETE /sessions/{session_id}` |

Transakcja: `entry_reference` / `transaction_id`, `transaction_amount {amount: "123.45", currency}`, `credit_debit_indicator` (`DBIT`/`CRDT`), `booking_date`, `value_date`, `creditor.name` / `debtor.name`, `remittance_information[]`, `status` (`BOOK`/`PDNG`).

Do sprawdzenia w kroku 0 na prawdziwym koncie (dokumentacja nie mówi tego jednoznacznie):
- czy w trybie Restricted Production działa przepływ `POST /auth`, czy dostęp jest tylko do kont podłączonych w panelu (wtedy krok 3 uprości się do wyboru kont);
- jak długo PKO/mBank/ING pozwalają trzymać zgodę i jak często wymagają ponownego potwierdzenia;
- czy `entry_reference` jest stabilny między pobraniami (od tego zależy deduplikacja).

## Krok 0: konfiguracja ręczna (Ty, bez kodu)

1. Załóż konto na enablebanking.com i w panelu (Control Panel) utwórz aplikację w środowisku **Production** (tryb Restricted).
2. Wygeneruj klucz i pobierz plik `.pem` z kluczem prywatnym. Zapisz go w menedżerze haseł, nie w repo.
3. Dodaj Redirect URL: `https://<adres serwera>/bank/callback` (ten sam adres wpisz jako `enableBankingRedirectUrl`).
4. Podłącz w panelu konta obu osób („Link accounts”): każde zatwierdza w aplikacji swojego banku.
5. Wpisz do `domownik_server/config/passwords.yaml` (lokalnie i na serwerze):
   ```yaml
   shared:
     enableBankingAppId: "<id aplikacji>"
     enableBankingPrivateKey: |
       -----BEGIN PRIVATE KEY-----
       …
     enableBankingRedirectUrl: "https://<adres serwera>/bank/callback"
     # Gospodarstwa (spaceId), które widzą funkcję. Puste = nikt.
     bankSyncSpaceIds: "<uuid naszego gospodarstwa>"
   ```
   Klucze z pustymi wartościami trafiają też do `passwords.example.yaml`.

Środowisko **Sandbox** Enable Banking (testowe banki, fałszywe dane) przyda się do ręcznego sprawdzania przepływu bez dotykania prawdziwych kont.

## Krok 1 (PR `feat(server)`): klient Enable Banking

`domownik_server/lib/src/bank/`, wzorowany na `apartment/tomojdom_api.dart`:

- `bank_config.dart`: `BankConfig.fromPasswords(pod)` czyta trzy klucze; zwraca `null`, gdy ich brak, i wtedy funkcja jest wyłączona. `isAllowed(spaceId)` sprawdza listę testową.
- `enable_banking_api.dart`: podpis JWT, metody `aspsps()`, `startAuth(...)`, `createSession(code)`, `transactions(accountUid, from, continuationKey)`, `deleteSession(id)`. Transport HTTP to podmienialna funkcja (`typedef`), jak `TomojdomTransport`, żeby testy działały bez sieci. Błędy mapujemy na `BankError` (`consentExpired`, `bankUnavailable`, `rateLimited`, `unknown`).
- **Kwoty:** `"123.45"` parsujemy na grosze bez `double` (split po kropce), z testami na `"0.5"`, `"-12"`, `"1000.00"`.
- Testy jednostkowe z fałszywym transportem i zarejestrowanymi odpowiedziami JSON.

**Wymaga zgody:** `dart_jsonwebtoken` jako bezpośrednia zależność serwera (już jest w `pubspec.lock` jako zależność `serverpod_auth_idp_server`, więc nic nowego nie dochodzi) albo własny podpis RS256 przez `pointycastle` (też już w lock). Rekomendacja: `dart_jsonwebtoken`.

## Krok 2 (PR `feat(server)`): modele i migracja

**Wymaga zgody:** zmiana schematu synchronizowanego (nowa tabela na wszystkich urządzeniach).

Tylko na serwerze (`database: server`):

```yaml
### The household's connection to one bank through Enable Banking. Server only: sessionId reads the account history.
class: BankConnection
table: bank_connection
database: server
fields:
  spaceUuid: UuidValue
  aspspName: String          # "PKO BP", "mBank"…
  sessionId: String
  validUntil: DateTime
  ownerUserId: UuidValue     # kto podłączył; jego tożsamością serwer pisze do space
  lastSyncedAt: DateTime?
  lastError: BankError?
  createdAt: DateTime

### One account of a connection and who pays from it.
class: BankAccount
table: bank_account
database: server
fields:
  connectionId: UuidValue (FK → bank_connection, onDelete cascade)
  accountUid: String
  maskedIban: String         # "•• 1234"
  name: String?
  ### Member whose expenses these are; null = joint account (outside the balance, like Expense.payerId).
  payerId: UuidValue?
  enabled: bool              # pobierać z tego konta czy nie
  syncedFrom: DateTime       # pierwsza data pobierania (domyślnie 30 dni wstecz)

### Pending "state" of a bank consent, single use, 15 minutes.
class: BankAuthState
table: bank_auth_state
database: server
fields: { state: String (unique), spaceUuid: UuidValue, userId: UuidValue, aspspName: String, expiresAt: DateTime }
```

Synchronizowane (`database: sync`, widoczne w apce):

```yaml
### A transaction read from the household's bank, waiting in "Do przejrzenia". Nothing becomes an expense until
### someone approves it.
class: BankTransaction
table: bank_transaction
database: sync
fields:
  status: InboxStatus        # pending / saved / dismissed (reużycie istniejącego enuma)
  ### Server key: hash of account uid + entry reference, so a transaction is delivered once.
  externalKey: String
  accountLabel: String       # "mBank •• 1234"
  payerId: UuidValue?        # z BankAccount.payerId
  amount: int                # grosze, zawsze dodatnie
  currency: String
  isDebit: bool
  bookedOn: DateTime         # UTC, jak Expense.spentOn
  counterparty: String?      # creditor / debtor name
  description: String?       # remittance information, skrócone
  category: ExpenseCategory? # podpowiedź
  ### The expense it was saved as or matched to.
  savedId: UuidValue?
  createdAt: DateTime
indexes:
  bank_transaction_key_idx: { fields: spaceId, externalKey, unique: true }   # unikalny indeks musi mieć spaceId
  bank_transaction_booked_idx: { fields: bookedOn }
```

Osobna tabela zamiast dopisywania do `InboxDocument`, bo pola są inne (konto, kierunek, kontrahent), a transakcji jest dużo więcej niż maili. W apce lądują w tej samej zakładce „Do przejrzenia”.

Po modelach: `serverpod generate`, `create_migration` + `apply_migrations` (Serverpod MCP), regeneracja klienta (synchronizowana lista tabel musi się zgadzać na serwerze i w apce).

## Krok 3 (PR `feat(server)`): endpoint i powrót z banku

`bank_endpoint.dart` (wszystkie metody wymagają zalogowania, członkostwa i listy testowej):

| Metoda | Co robi |
| --- | --- |
| `status(space)` → `BankStatus` | `available` (lista testowa + klucze), połączenia, konta (zamaskowane), `validUntil`, `lastSyncedAt`, błąd |
| `banks()` → `List<BankInfo>` | polskie banki z `GET /aspsps?country=PL`, zapamiętane w cache na 24 h |
| `connect(space, aspspName)` → `String url` | tworzy `BankAuthState` i woła `POST /auth`; apka otwiera zwrócony URL w przeglądarce |
| `setAccount(space, accountId, payerId?, enabled)` | kto płaci z konta (Ty / druga osoba / wspólne konto) i czy je pobierać |
| `syncNow(space)` | pobranie od razu (pull-to-refresh) |
| `disconnect(space, connectionId)` | `DELETE /sessions`, usunięcie wierszy serwerowych; `BankTransaction` w apce zostają |

Trasa web `GET /bank/callback` (w `server.dart`, przed `defaultRoute`):
1. sprawdza i zużywa `state` (nieznany lub przeterminowany → strona z błędem);
2. `POST /sessions {code}`, zapisuje `BankConnection` i `BankAccount` (domyślnie `payerId` = osoba, która podłączyła);
3. przekierowuje na `/more/settings/bank` (web), a w apce mobilnej pokazuje prostą stronę „Połączono, wróć do Domownika”. Zakładka `/more/settings/bank` jest głębokim linkiem, więc na telefonie z App Links / Universal Links wraca od razu do apki.

## Krok 4 (PR `feat(server)`): poller i dopasowanie

`bank_poller.dart` jak `ApartmentPoller`: start w `server.dart` tylko w roli `monolith` i gdy `BankConfig` istnieje; co 6 godzin (limit banków dla AIS bez obecności użytkownika to zwykle 4 odczyty na dobę).

Dla każdego włączonego konta z ważną zgodą:
1. pobiera transakcje od `max(lastSyncedAt − 5 dni, syncedFrom)`, ze stronicowaniem;
2. pomija transakcje `PDNG` (wrócą jako `BOOK`), wpływy (`CRDT`) i przelewy między naszymi własnymi kontami (IBAN kontrahenta = IBAN jednego z naszych kont);
3. liczy `externalKey` = SHA-256(`accountUid` + `entry_reference` lub, gdy go brak, data + kwota + opis) i pomija klucze, które już są;
4. **dopasowanie do istniejących wydatków:** ta sama kwota, data ±2 dni i ten sam płacący (lub brak płacącego). Przy trafieniu zapisuje `status: saved`, `savedId` = wydatek, więc propozycja się nie pokazuje (wydatek był już z paragonu lub maila). Z wydatkami cyklicznymi (`recurringChargeId`) tak samo;
5. podpowiada kategorię po kontrahencie, reużywając listy sklepów z `mail_classifier.dart` (wydzielenie wspólnego `vendor_hints.dart`);
6. zapisuje `BankTransaction` w space gospodarstwa przez `transactionForUser(ownerUserId, …)`, jak `inbox_delivery.dart`;
7. zgoda wygasła lub bank zwraca 401 → `lastError = consentExpired`, bez ponawiania do ponownego połączenia;
8. raz na dobę usuwa `dismissed` starsze niż 90 dni.

Testy serwera (`withServerpod`): deduplikacja, pomijanie przelewów własnych, dopasowanie ±2 dni, parsowanie kwot, wygasła zgoda, gospodarstwo spoza listy testowej.

## Krok 5 (PR `feat(bank)`): apka, ustawienia

Nowy feature `features/bank/` (nowy scope `bank` w `commitlint.yaml` i `taxonomy.md`: „Bank”, encje `BankConnection`, `BankTransaction`), szkielet z `mason make feature --name bank`.

- `api/bank_status_provider.dart`: endpoint `status` (wymaga sieci; offline → komunikat „Połącz się z internetem, żeby zarządzać bankiem”).
- `screens/bank_settings_screen.dart` (trasa `/more/settings/bank`): lista połączeń i kont, dla każdego konta wybór „kto płaci” (Ty / druga osoba / wspólne konto) i przełącznik „pobieraj”, data ważności zgody, „Połącz ponownie”, „Rozłącz” (z paskiem Cofnij zgodnie ze spec, czyli rozłączenie wykonuje się po kilku sekundach), „Dodaj bank” → lista banków → otwarcie URL banku w przeglądarce.
- Karta w ustawieniach pokazuje się tylko, gdy `status.available`. Trasa dochodzi w `routes/settings/` jako dziecko `settings` (zmiana drzewa URL, ale dodanie nowej trasy nie psuje istniejących linków).
- i18n `bank` (pl + en), Widgetbook dla nowych widgetów współdzielonych (jeśli powstaną w `widgets/`).

## Krok 6 (PR `feat(bank)`): „Do przejrzenia”

- `api/bank_transactions_provider.dart`: `BankTransaction.db.watch` z lokalnej sesji, tylko `pending`, od najnowszych. Działa offline.
- `widgets/bank_review_list.dart`: karta transakcji (kontrahent, kwota, konto, data), akcje „Dodaj jako wydatek” i „Pomiń”, a dla wielu naraz „Pomiń wszystkie z tego dnia / kontrahenta”, bo transakcji będzie sporo.
- Zakładka „Do przejrzenia” (`features/inbox`) nie importuje `features/bank`: lista jest wstawiana w `routes/inbox/inbox_route.dart` przez slot (`InboxScreen(bankSlot: BankReviewList(onExpense: …))`), zgodnie z zasadą importów.
- „Dodaj jako wydatek” → `ExpenseNewRoute(bank: id)` (nowy query param `/expenses/new?bank=<id>`, jak `?inbox=`). `ExpenseEditScreen` przyjmuje `bankTransactionId`, wypełnia kwotę, datę, płacącego, tytuł (kontrahent) i kategorię, a po zapisie ustawia `status: saved` i `savedId`. Od tej chwili są zwykłe zasady podziału (domyślny podział z historii).
- Ikona/plakietka liczby propozycji jak przy mailach.
- Testy widgetów (`spot`): lista, pomijanie, wypełnienie formularza wydatku z transakcji; skeleton z fixture.

## Krok 7: sprawdzenie na prawdziwych danych

1. Podłączenie PKO/mBank/ING (co mamy) na telefonie i w webie.
2. Pierwsze pobranie: 30 dni wstecz, sprawdzenie, czy dopasowanie nie mnoży duplikatów z wydatkami z paragonów.
3. Tydzień normalnego używania, potem decyzja: zostawić tryb testowy, przejść na płatny dla wszystkich albo dorzucić import CSV.

## Do zatwierdzenia przed startem

- [ ] `dart_jsonwebtoken` jako bezpośrednia zależność `domownik_server`.
- [ ] Nowa tabela synchronizowana `BankTransaction` (+ migracja na wszystkich urządzeniach).
- [ ] Nowa trasa `/more/settings/bank` i query param `?bank=` w `/expenses/new`.
- [ ] Nowy scope commitów `bank`.

Każdy PR z krokami 5–6 podbija wersję apki (MINOR przy pierwszym, potem PATCH), zgodnie z AGENTS.md.
