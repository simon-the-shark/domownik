# Taxonomy

One name per domain entity across models, providers, folders, routes and commit scopes. Code is English; the UI is Polish (slang). Add a row before introducing a new entity.

## Features (folders in `domownik_flutter/lib/features/`, commit scopes)

| Feature | UI (pl) | Spec section | URL |
| --- | --- | --- | --- |
| `today` | Dziś | Quality of life: ekran Dziś | `/` |
| `recipes` | Przepisy | Baza przepisów | `/recipes/…`, cooking mode `/recipes/:id/cook` |
| `shopping` | Zakupy | Lista zakupów i Cookidoo | `/shopping` |
| `medicine` | Apteczka | Apteczka | `/medicine` |
| `calendar` | Kalendarz | Kalendarz | `/calendar` |
| `tasks` | Zadania | Listy zadań | composed with `calendar` in the route file |
| `deadlines` | Sejf terminów | Sejf terminów | `/deadlines` |
| `expenses` | Wydatki | Wydatki i paragony | `/expenses/…` |
| `inbox` | Do przejrzenia | E-mail Domownika | `/inbox` |
| `notes` | Notatki | Wspólne notatki z listą do odhaczania (poza v1) | `/more/notes`, `/more/notes/:id` |
| `trips` | Wyjazdy | Pakowanie na wyjazdy z kalendarza (poza v1) | `/more/trips`, `/more/trips/:id`, rules `/more/trips/rules` |
| `apartment` | Mieszkanie | Czynsz i komunikaty wspólnoty z ToMojDom (poza v1) | `/more/apartment`; connection in `/settings` |
| `settlement` | Rozliczenie | Rozliczenie miesiąca | `/settlement/:month` |
| `reports` | Raport miesiąca, Statystyki | Raporty | `/reports/…` |
| `auth` | Logowanie | Zasady ogólne: logowanie | `/sign-in` |
| `onboarding` | Onboarding | Onboarding w 5 krokach | `/onboarding` |
| `settings` | Ustawienia | Ustawienia | `/settings` |
| `more` | Więcej | Menu zakładki „Więcej”: przepisy, apteczka, sejf, rozliczenie, ustawienia | `/more` |

## Entities

| Entity (model) | pl | Notes |
| --- | --- | --- |
| `Household` | Gospodarstwo | Up to 8 members (`HouseholdConfig.maxMembers` = `HouseholdEndpoint.maxMembers`); every synced record belongs to one. Shared offline-sync space. |
| `Member` | Domownik / osoba | Person A (founder, `person-a`) and person B (first to join, `person-b`) settle the expenses; later members are `MemberSlot.other`, outside the settlement (`person-c` / `person-d`). A side freed by someone who left goes to the next person to join, or to a later member who is given it. Someone who left keeps their row with `leftAt` set (written by the server) and is in `HouseholdState.departed`, not `members`: only their name and side in past expenses remain. The profile photo (zdjęcie profilowe) is their newest `Attachment` with `AttachmentOwner.member` (`memberPhotosProvider`). `PersonSlot` = side in the settlement, `PersonTone` = colour. |
| `HouseholdRatio` | Proporcja od miesiąca | One row per change: `ratioA` holds from `fromMonth` until the next row. `Household.ratioA` is what counts before the first one. |
| `HouseholdInvite` | Zaproszenie | Server only: 6-character code → household space, valid 7 days. |
| `Recipe`, `Ingredient`, `RecipeStep` | Przepis, składnik, krok | `CookLog` = "kiedy robione", `RecipeRating` per member. |
| `ShoppingItem` | Pozycja na liście | `source`: manual / recipe / cookidoo / medicine. |
| `Store`, `StoreSection` | Sklep, dział | Store profile = ordered sections. |
| `DiabetesSupply`, `Prescription`, `Purchase` | Sprzęt cukrzycowy, recepta/zlecenie, wykup | `Purchase.coverage` drives the next-purchase date. |
| `Medicine` | Lek | Other medicines with expiry dates. `stock` is what someone counted at `stockCountedAt`; the current stock adds later `Purchase`s and takes away later `MedicineUsage`s (`utils/medicine_stock.dart`). |
| `CalendarEvent` | Wydarzenie | Mirrors Google Calendar; "Dom" is the shared calendar. A series keeps its `recurrence`; a changed or skipped day is a row with `recurringEventId` + `originalStartsAt`. |
| `Task`, `TaskList`, `TaskSuggestion` | Zadanie, lista, sugestia | Lists: mine / partner's / shared. A change on someone else's list is a `TaskSuggestion`. |
| `Deadline` | Termin (sejf) | All-day event in "Dom"; `DeadlineType` (built-in category) or `categoryId`. |
| `DeadlineCategory` | Kategoria terminu | Editable per household. Built-in categories exist without a row; a row with `kind` renames, re-icons, reorders or hides one, a row without `kind` is the household's own. Holds the reminder days. |
| `Expense`, `ExpenseItem`, `Split`, `RecurringCharge` | Wydatek, pozycja, podział, stała opłata | `payer`: member or joint account. Amounts in grosze (`int`). `ours` = what counts for A and B, `others` = the part for someone else ("dla kogoś innego"), outside the settlement and the totals. |
| `InboxDocument` | Dokument do przejrzenia | From the household e-mail or shared into the app (`sender` "Udostępnione z telefonu"); saved only after approval. |
| `Trip`, `TripList`, `TripItem` | Wyjazd, lista pakowania, zmiana na liście | Trip is shared (days follow its calendar event, weather from Open-Meteo); each person packs from their own `TripList`. Lines are worked out in the app; `TripItem` stores packed / quantity / left out per line (`lineKey`), a medicine picked for it or an item added by hand. |
| `Note`, `NoteItem` | Notatka, punkt notatki | Shared by the household. `pinned` keeps it at the top of the list, `onToday` shows it on Dziś; `NoteItem` is one point of its checklist. |
| `PackingRule` | Reguła pakowania | Built-in rules live in the app (`builtInKey`); a row changes or switches one off, per person (`memberId`), or is an own rule. Diabetes supplies come from `Medicine`. |
| `ApartmentBalance`, `ApartmentEntry`, `ApartmentNotice` | Saldo mieszkania, pozycja kartoteki, komunikat wspólnoty | Read-only copies from ToMojDom, written by the server. Rent becomes a `RecurringCharge`, payment dates `Deadline`s, meetings `CalendarEvent`s in "Dom", which the app only shows (the server keeps them as the portal has them). |
| `TomojdomAccount`, `TomojdomLink` | Połączenie z ToMojDom | Server only: one per household (user number + token, never the password); links map ToMojDom keys to the rows they created. |
| `Settlement`, `SettlementAdjustment` | Rozliczenie, korekta | One per month; ratio + category exceptions. |

## Ways in from outside the app

| Name (code) | pl | Notes |
| --- | --- | --- |
| `QuickCommand` | Polecenie z widgetu / Siri | JSON lines in the shared `domownik.queue`, applied by `quickCommandsProvider`. |
| home widget snapshot | Widget | `ShoppingWidget`, `TodayWidget`, `TasksWidget`, `DeadlinesWidget`, `BalanceWidget`; data in `domownik.snapshot`. |
| icon shortcut | Skrót z ikony | `receipt`, `shopping`, `expense` (`ShortcutsConfig`). |
| `SharedContent` | Udostępnione | A link → new recipe; files / text → `InboxDocument`. |
| deep link | Link do apki | `domownik://app/<route location>`. |
