# Handoff dla kolejnego agenta (stan na 2026-12-05)

Czytaj w tej kolejności: **`AGENTS.md`** (obowiązujące zasady, nadrzędne wobec „best practices”), ten plik, `docs/spec-v1.md` (specyfikacja produktu), `taxonomy.md` (nazwy encji), `docs/design/README.md` + `design-system.md` + `HANDOFF.md` (wygląd i plan wdrożenia).

## 1. Czym jest projekt

Domownik: apka domowa dla dwóch osób (jedno gospodarstwo, logowanie Google, druga osoba z zaproszenia). Offline first: wszystko czyta i pisze lokalne SQLite, sync w tle przez `serverpod_offline_sync`.
Moduły v1 (szczegóły: `docs/spec-v1.md`): przepisy, lista zakupów + Cookidoo, apteczka (cukrzyca + leki), kalendarz Google + 3 listy zadań, sejf terminów (kalendarz „Dom”), wydatki i paragony (elastyczny podział, stałe opłaty, waluty NBP, wspólne konto), e-mail Domownika („Do przejrzenia”), rozliczenie miesiąca (saldo, eksport Excel), raport miesiąca. Statystyki/analiza cen = nice to have, schowane.

Zasady produktowe ze specyfikacji, które dotyczą każdego feature'a:
- Wspólne domyślnie; druga osoba widzi tylko sumę Twoich wydatków osobistych.
- Dane ze zdjęć/maili: apka wypełnia formularz, człowiek zatwierdza przed zapisem.
- „Cofnij zamiast pytać”: usunięcie = pasek Cofnij, bez okienek „Na pewno?”.
- Kwoty w groszach (`int`), saldo co do grosza (grosz z zaokrąglenia → płacący).
- Apka nie podpowiada dawkowania leków.
- Żadnych wykresów na ekranie głównym.

## 2. Stan repo

Wszystko jest zacommitowane (`ef69fb9 chore: init project`, branch `main`). Jedyne niezacommitowane pliki: ten handoff i `docs/spec-v1.md` (do decyzji właściciela, czy commitować).

Zrobione (surowe repo, **bez widoków i feature'ów**, zgodnie z prośbą):
- Monorepo, pub workspace + melos 7: `domownik_server`, `domownik_client`, `domownik_flutter` (pakiet `domownik`), `packages/widgetbook`.
- Flutter **3.50.1 / Dart 3.14** przez FVM (`.fvmrc`; globalny FVM też 3.50.1). Serverpod **4.1.2**, `serverpod_offline_sync` 0.0.13, `serverpod_cli` 4.1.2 aktywowany pinned Dartem.
- `domownik_flutter/lib`: `app/` (app.dart, bootstrap.dart), `core/` (logger, sentry `reportError`, serverpod_client, haptics), `providers/` (auth, settings, sync_session, sync_status), `config/` (env, sync_config), `hooks/use_form_group.dart`, `routes/` (app_routes.dart z jednym `IndexRoute` → `SizedBox.shrink()`, router.dart, not_found.dart), `theme/app_theme.dart` (placeholder), `utils/resolve_database_path.dart`, i18n `common` (pl/en).
- Serwer: auth e-mail IdP + JWT refresh; jedyny model synchronizowany `Household` (`domownik_server/lib/src/household/household.spy.yaml`).
- Logo „Dom z oczkiem”: SVG w `docs/design/brand/`, ikony wszystkich platform z `scripts/generate_icons.sh`.
- Fonty Gabarito + Onest leżą w `domownik_flutter/assets/fonts/`, **ale nie są jeszcze zarejestrowane** w pubspec (krok 1 HANDOFF).
- Tooling: solvro_config 1.11.0 (lints + `melos metrics` przez dart_code_linter + `melos deps` przez dependency_validator), riverpod_lint, husky + commitlint (`melos analyze` on pre-commit), mason brick `feature`, CI (`.github/workflows/ci.yaml`), MCP `serverpod` + `dart` (`.mcp.json`, `.cursor/mcp.json`, `scripts/mcp.sh`, `.claude/settings.json`).
- Wszystkie checki były zielone: build_runner, format, analyze (4 pakiety), check_imports, metrics, deps, slang, testy (5), build web release. `melos test:server` nie był uruchamiany.

## 3. Decyzje podjęte z właścicielem (różnice względem pierwotnego AGENTS.md, który wkleił)

Pierwotny AGENTS.md zakładał ZenRouter 3 (file-based). Został zmieniony, a aktualny `AGENTS.md` w repo już to opisuje:
- **go_router 18 + go_router_builder 4** (typowane trasy, drzewo w `routes/app_routes.dart`) zamiast zenrouter: zenrouter blokował analyzer 13 / najnowszy Flutter. Zatwierdzone przez właściciela.
- **reactive_forms_generator z gita** (pinned commit), **analyzer ograniczony do 13.0.x** (generator używa `NodeReplacer`). Zatwierdzone.
- **`material_ui`** zamiast przestarzałego `package:flutter/material.dart`; nigdy nie importuj `flutter/material.dart`. Zatwierdzone.
- Brak składni konstruktora `new(...)` i pustych ciał `class A extends B;` (lints `unnecessary_type_name_in_constructor`, `empty_container_bodies` wyłączone) — tooling na analyzer 13.0.0 tego nie parsuje.
- **Brick i domyślna klasa widgetu: `StatelessWidget`**, potem `HookWidget` / `ConsumerWidget`; `HookConsumerWidget` tylko gdy trzeba obu (właściciel wprost poprosił, by nie był domyślny).
- `flutter_driver` jako zależność SDK (bo `lib/driver.dart`).
- MCP przez `scripts/mcp.sh` (pinned SDK na PATH).
Szczegóły i uzasadnienia: sekcja „Toolchain notes” w `AGENTS.md`. Nie „upgrade'uj” ich bez sprawdzenia, czy powód nadal obowiązuje.

## 4. Instrukcje właściciela (całość, w skrócie)

Od właściciela w tej sesji:
1. „Na razie ustaw raw repo zgodnie z instrukcjami, bez żadnych widoków ani feature'ów.” (zrobione)
2. Wybierz paczki pozwalające na analyzer 13 i najnowszego Fluttera → go_router + go_router_builder + git reactive_forms_generator. (zrobione)
3. Użyj `material_ui` i logo „Dom z oczkiem” jako ikony wszędzie. (zrobione)
4. Aktualizuj solvro_config do najnowszej i wykorzystaj nowe funkcje (metrics, dependency_validator). (zrobione)
5. Dodaj MCP z AGENTS.md do Claude Code; nie używaj `HookConsumerWidget` jako domyślnego w brickach. (zrobione)
6. Można zmieniać globalne FVM; zadbaj o poprawnie zainstalowany Serverpod. (zrobione)

Stałe zasady z AGENTS.md (pełna treść w pliku, tu najważniejsze):
- Zapytaj przed: dodaniem zależności, zmianą schematu tabel synchronizowanych, dotykaniem auth/sekretów, łamaniem reguł importów, zmianą struktury URL.
- Nigdy: commit `.env`, `passwords.yaml`, keystore'ów, plików git-crypt; logowanie danych osobowych; `create_repair_migration` / `--force` bez pytania; `--no-verify`.
- Commituj tylko na prośbę. Conventional Commits, scope z `commitlint.yaml` (nowy feature → dopisz scope w tym samym PR).
- Bez hardcodowanych tekstów/kolorów/liczb (slang, theme, `*Config`). `clock.now()`, nie `DateTime.now()`. `appLogger`, nie `print`.
- Importy: shared → features → app/routes; feature'y nie importują innych feature'ów ani `routes/`; nawigacja tylko przez callbacki ekranu + typowane trasy.
- Hooks dla stanu lokalnego, Riverpod (codegen) dla współdzielonego; formularze tylko `reactive_forms_generator` + `useFormGroup`.
- „Done” = codegen aktualny, analyze, format, `scripts/check_imports.sh`, `melos metrics`, `melos deps`, `melos slang`, testy.
- Wygląd: tylko tokeny z `docs/design/tokens.json`; jeden wygląd na iOS/Android, bez ripple i `Icons.*`; ikony `phosphor_flutter`.

## 5. Co jest do zrobienia

Plan z `docs/design/HANDOFF.md` (jeden krok = jeden PR, nie łącz kroków):

1. **Krok 1: zależności i fonty.** Dodaj `phosphor_flutter` (już zatwierdzony), zarejestruj rodziny Gabarito i Onest w pubspec, żeby flutter_gen wygenerował `FontFamily`. Sprawdź polskie znaki i cyfry tabelaryczne w Gabarito. `phosphor_flutter` nie jest jeszcze w pubspec. Paczki zainstalowane z wyprzedzeniem (clock, gap, motor, skeletonizer…) są w `ignore:` w `domownik_flutter/dart_dependency_validator.yaml`: usuń każdą z listy, gdy kod jej użyje. Commit `chore(theme): add fonts and phosphor icons`.
2. **Krok 2: tokeny → motyw** (`theme/colors.dart`, `app_colors.dart`, `typography.dart`, `app_theme.dart`, `config/spacing_config.dart`, `config/motion_config.dart`, `context.appColors` / `context.typo`, test zgodności z tokens.json).
3. **Krok 3: widgety bazowe** w `widgets/` (AppButton, AppCard, ModuleTile, AppCheckbox, PersonAvatar, StatusBadge, AppSheet, AppTabBar, UndoSnackbar, Oczko) + Widgetbook + testy spot. Haptyka przez `core/haptics.dart` (wtedy usuń `ignore_for_file` z haptics.dart).
4. **Krok 4: powłoka zakładek** `TypedStatefulShellRoute` (Dziś, Zakupy, Kalendarz, Wydatki, Więcej) + przycisk „Aparat”; przełączanie motywu przez `settings_provider`.
5. **Kroki 5+: feature'y** przez `mason make feature --name <x>`, kolejno: today → shopping → recipes → calendar + tasks → deadlines → medicine → expenses → settlement → onboarding. Każdy: UI na fixture'ach → repozytorium w `api/` na lokalnej sesji sync → modele `*.spy.yaml` (`database: sync`, UUID v7, `spaceId` w unikalnych indeksach) → migracja przez MCP. Makiety: `docs/design/screens/*.dc.html`, zrzuty `docs/design/png/`.

Infrastruktura do dorobienia przy okazji:
- Logowanie Google (spec) — dziś jest tylko e-mail IdP. Wymaga zgody (auth/sekrety) i `routes/_guards.dart` z `requireSignedIn`.
- Zaproszenie drugiej osoby do gospodarstwa (wspólna przestrzeń offline sync).
- Integracje zrobione (zależności zatwierdzone 2026-12-06): Google Calendar w obie strony (`providers/google_calendar_provider.dart`), Cookidoo przez nieoficjalne API z ręcznym fallbackiem, skrzynka e-mail gospodarstwa (IMAP na serwerze, „Do przejrzenia”), ustawienia jako osobny ekran, tryb tablicy `/board`, eksport wszystkich danych ze zdjęciami, skróty z ikony, widgety, udostępnianie do apki, Siri i Asystent. Do zrobienia ręcznie w Xcode: cele widgetów i udostępniania (`docs/native-setup.md`). Nowe integracje nadal wymagają pytania o zależności.
- Uruchom `melos test:server` (nigdy nie był odpalony).
- Otwarte pytania ze specyfikacji mają rekomendacje (koniec `docs/spec-v1.md`); traktuj je jako obowiązujące, dopóki właściciel nie zmieni.

## 6. Praktyczne

- Komendy: sekcja „Commands” w `AGENTS.md`. Pinned SDK: `.fvm/flutter_sdk/bin` (globalny FVM też jest 3.50.1).
- Serwer + apka: `serverpod runner start --directory domownik_server`; MCP `serverpod` do migracji, hot reload i logów; MCP `dart` do analizy i inspekcji.
- Po zmianie wersji Serverpoda: `.fvm/flutter_sdk/bin/dart pub global activate serverpod_cli <wersja>`.
