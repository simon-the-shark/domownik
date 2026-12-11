<!-- Specyfikacja v1 wklejona przez właściciela 2026-12-02 (bez zmian treści, tabele spłaszczone przy kopiowaniu). -->

# Domownik — specyfikacja v1

Dec 2, 2026 · @Szymon
Zakres v1
Wersja 1 obejmuje przepisy, listę zakupów z Cookidoo, apteczkę z działem cukrzycowym, kalendarz z listami zadań, sejf terminów, wydatki z e-mailem Domownika oraz konfigurowalne rozliczenie miesiąca. Raporty i analizy cen są dodatkiem, schowanym tak, żeby nie rzucały się w oczy.
W wersji 1
1.  Baza przepisów z internetu
2.  Lista zakupów połączona z Cookidoo i bazą przepisów
3.  Apteczka: sprzęt cukrzycowy oraz pozostałe leki
4.  Kalendarz zsynchronizowany z Google oraz listy zadań: Twoja, jej i wspólna
5.  Sejf terminów we wspólnym kalendarzu „Dom”
6.  Wydatki i paragony z elastycznym dzieleniem, stałymi opłatami, walutami i wspólnym kontem
7.  E-mail Domownika na faktury i dokumenty
8.  Rozliczenie miesiąca z konfigurowalną proporcją, pełną rozpiską i eksportem do Excela
9.  Raport miesiąca

Nice to have: analiza cen, porównanie z inflacją, dodatkowe raporty.
Wypadło: inwentarz pudeł, spiżarnia i lodówka, liczniki i rachunki, instrukcja mieszkania i zużywki.
Zasady ogólne
Domownik działa offline first: wszystko da się przeglądać i dodawać bez internetu, a zmiany synchronizują się między Wami, gdy wróci sieć.
• Gospodarstwo do 8 osób. Zakłada je jedna osoba, pozostałe dołączają z zaproszenia. Wydatki rozliczają dwie osoby: zakładająca (A) i pierwsza, która dołączyła (B). Kolejni domownicy (np. dzieci, rodzice) mają wspólne wszystko poza rozliczeniem: widzą saldo A i B, ale go nie zatwierdzają, a cudze wydatki osobiste widzą tylko jako sumę. Logowanie kontem Google.
• Offline first. Lista zakupów w sklepie bez zasięgu, przepisy w kuchni, apteczka w nocy: wszystko działa bez sieci. Zmiany z obu telefonów łączą się bez gubienia danych.
• Wspólne domyślnie. Wszystko widzicie oboje, poza szczegółami wydatków osobistych (sekcja Otwarte pytania).
• Dane ze zdjęć i maili do potwierdzenia. Apka wypełnia formularz, a człowiek zatwierdza przed zapisem.
• Cofnij zamiast pytać. Usunięcie da się cofnąć.
• Powiadomienia: terminy, ważność leków, kończące się zapasy cukrzycowe, rozliczenie miesiąca.
Baza przepisów
Przepisy trafiają do bazy z linku, ze zdjęcia, z Cookidoo albo ręcznie, a ich składniki jednym ruchem lądują na liście zakupów.
Dodawanie
• Z linku. Udostępniasz stronę z przepisem do Domownika, a apka sama wyciąga nazwę, zdjęcie, składniki i kroki.
• Ze zdjęcia. Strona książki kucharskiej albo kartka od mamy.
• Z Cookidoo. Przepis dodany w Cookidoo pojawia się w bazie z nazwą, składnikami i linkiem.
• Ręcznie. Prosty formularz na własne wynalazki.
Karta przepisu
• Nazwa, zdjęcie, liczba porcji, czas, źródło.
• Składniki: ilość, jednostka, nazwa, opcjonalnie sekcja („sos”, „ciasto”).
• Kroki, tagi (obiad, szybkie, Thermomix), notatki typu „dać mniej soli”.
• Ocena każdego z Was i historia, kiedy danie było robione.
Używanie
• Wyszukiwanie po nazwie, składniku i tagu, ulubione.
• Zmiana liczby porcji przelicza wszystkie składniki.
• Tryb gotowania: ekran nie gaśnie, duże kroki, przewijanie jednym palcem.
• Przycisk „do listy zakupów” z wyborem składników, których brakuje.
• Przepisy dostępne offline.
Lista zakupów i Cookidoo
Jedna wspólna lista, aktualna u obojga na bieżąco i działająca offline w sklepie, do której pozycje wpadają ręcznie, z bazy przepisów, z Cookidoo i z apteczki.
Pozycja na liście
• Nazwa, ilość, jednostka, dział sklepu (warzywa, nabiał, chemia, apteka).
• Źródło: ręcznie, przepis z bazy, Cookidoo, apteczka. Kto dodał i kto odhaczył.
• Te same produkty łączą się: 2 cebule z jednego przepisu i 1 z drugiego dają „3 cebule”, z rozwinięciem, skąd się wzięły.
W sklepie
• Profile sklepów: przeciągasz działy w kolejności, w jakiej idziesz po Waszej Biedronce czy Lidlu. Przy wejściu wybierasz sklep, lista się przestawia.
• Odhaczanie jednym tapnięciem, odhaczone zjeżdżają na dół.
• Po zakupach przycisk „dodaj paragon” otwiera nowy wydatek z wybranym już sklepem.
• Na koniec „wyczyść odhaczone”.
• Niedziele handlowe: w piątek, gdy lista jest pełna, a w niedzielę sklepy będą zamknięte, przychodzi jedno powiadomienie.
Cookidoo
• Import składników. Przepis dodany w Cookidoo albo na Thermomiksie sprawia, że jego składniki pojawiają się na liście, oznaczone jako z Cookidoo. Cookidoo pozwala je tylko odhaczać, bez zmiany nazwy i usuwania.
• Odhaczanie w obie strony. Odhaczenie w Domowniku odhacza w Cookidoo i odwrotnie.
• Dodatkowe zakupy. Opcjonalnie ręczne pozycje z Domownika trafiają też do dodatkowych zakupów w Cookidoo, żeby lista była w obu miejscach. Domyślnie wyłączone.
• Jedno konto. Konto Cookidoo podaje się raz w ustawieniach, jedno na gospodarstwo.
• Gdy Cookidoo nie działa. Lista działa normalnie, a mała plakietka pokazuje brak połączenia.
Apteczka
Apteczka ma dwa działy: leczenie cukrzycy, czyli insulina i sprzęt na recepty i zlecenia, pilnowane pod kątem ważności zleceń i terminu kolejnego wykupu, oraz pozostałe leki z datami ważności.
Cukrzyca: insulina, sprzęt i zlecenia
• Pozycje. Insulina, sensory, paski do glukometru, lancety, igły do penów, zestawy infuzyjne, plastry. Własne typy do dodania. Każda pozycja ma nazwę, datę ważności partii, miejsce przechowywania i osobę.
• Recepty i zlecenia. Do każdej pozycji przypinasz receptę albo zlecenie z datą ważności, także zdjęciem. Przypomnienie z wyprzedzeniem, np. 30 i 7 dni przed końcem, że trzeba umówić wizytę po nowe.
• Wykup partii. Przy wykupie wpisujesz, ile kupiłeś i na jaki okres to wystarcza, np. miesiąc albo trzy. Apka wylicza datę kolejnego wykupu i przypomina kilka dni wcześniej.
• Najwcześniejszy kolejny wykup. Jeśli zlecenie pozwala kupić następną partię dopiero po określonym czasie, wpisujesz to raz, a apka pokazuje, od kiedy można iść do apteki.
• Kontrola zapasu. Opcjonalne „zużyte” jednym tapnięciem, a przy sensorze data założenia i przypomnienie o wymianie. Gdy zużycie jest szybsze, niż zakładał wykup, apka ostrzega, że zapas skończy się przed kolejnym wykupem.
• Kalendarz. Końce zleceń i daty kolejnych wykupów trafiają też do kalendarza „Dom”.
• Ważność partii. Ostrzeżenie o zbliżającej się dacie ważności, np. insuliny w lodówce.
• Historia wykupów i zużycia, przydatna przy wizycie u lekarza.
• Widget: dni do kolejnego wykupu i do końca najbliższego zlecenia.
Pozostałe leki
• Lek. Nazwa, substancja czynna, postać i moc, tak jak na opakowaniu. Data ważności, ilość, miejsce w domu, dla kogo, Wasza notatka, na co go macie, zdjęcie opakowania.
• Dodawanie zdjęciem. Apka odczytuje z pudełka nazwę, moc i datę ważności, a Ty potwierdzasz.
• Alerty ważności. Powiadomienie 30 dni przed końcem ważności i lista przeterminowanych z przypomnieniem, że takie leki oddaje się do pojemnika w aptece.
• Braki. „Kończy się” dopisuje lek do listy zakupów w dziale Apteka.
• Szukanie po nazwie, substancji czynnej i Waszych notatkach.
• Przegląd sezonowy. Raz na pół roku, np. przed zimą, lista do przejrzenia.
Apka nie podpowiada dawkowania: dawki zawsze z ulotki, od lekarza albo farmaceuty.
Kalendarz i listy zadań
Domownik pokazuje i edytuje Wasze kalendarze Google w obie strony, ma wspólny kalendarz „Dom” oraz trzy listy zadań: Twoją, jej i wspólną, a każde z Was widzi wszystkie trzy.
Kalendarz
• Widok dnia i tygodnia z wydarzeniami obojga, w kolorze każdej osoby.
• Kalendarz „Dom”, jeden wspólny na wszystko: sprawy z godziną (odbiór mebli, wizyta u rodziców, przyjazd fachowca) oraz całodniowe terminy z sejfu, recept, zleceń i wykupów. Terminy mają własny kolor, żeby odróżniały się od spraw z godziną. Widoczny też w Google u obojga.
• Synchronizacja w obie strony: zmiana w Google po chwili pojawia się w apce, a zmiana w apce trafia do Google od razu albo po powrocie sieci.
• Własne wydarzenia edytujesz w pełni. Wydarzenia drugiej osoby widzisz według ustawienia prywatności (sekcja Otwarte pytania).
• Wydarzenia cykliczne: edycja jednego wystąpienia albo całej serii.
• Gdy oboje zmienicie to samo wydarzenie jednocześnie, zostaje wersja z Google, a apka pokazuje, co nadpisano.
Listy zadań
• Trzy listy: Twoja, jej i wspólna. Każde widzi wszystkie trzy.
• Zadanie dla drugiej osoby. Możesz dodać zadanie na jej listę, a ona dostaje powiadomienie.
• Cudza lista tylko przez sugestię. Odhaczenie, usunięcie albo przeniesienie zadania z listy drugiej osoby to prośba, którą właściciel listy zatwierdza albo odrzuca. Dostaje o niej powiadomienie.
• Wspólna lista jest w pełni edytowalna dla obojga.
• Zadanie: tytuł, notatka, opcjonalny termin, powtarzalność (np. co tydzień), kto dodał, kto zrobił i kiedy.
• Zadania z terminem pojawiają się też w widoku kalendarza, obok wydarzeń.
• „Biorę to”: zadanie ze wspólnej listy jednym ruchem trafia na Twoją.
• Odhaczone znikają z widoku po dniu, a historia zostaje do wglądu.
• Szybkie dodawanie z widgetu, z powiadomienia i głosem.
Sejf terminów
Każdy termin z sejfu to całodniowe wydarzenie we wspólnym kalendarzu „Dom”, synchronizowane w obie strony, z dokumentem przypiętym w apce.
Termin
• Typ: OC i AC, przegląd auta, dowód, paszport, prawo jazdy, gwarancja, umowa najmu, internet i telefon, badania, abonament, termin płatności faktury, inne.
• Data, osoba albo wspólny, powtarzalność (jednorazowo, co rok, co 2 lata).
• Przypomnienia, np. 30, 7 i 1 dzień przed, ustawiane osobno dla każdego typu.
• Dokument: zdjęcie albo PDF polisy, umowy czy dowodu, z którego apka odczytuje datę. Dokument można też przesłać na e-mail Domownika.
• Status: aktywny albo załatwiony.
Jak działa
• Załatwione. Przy terminie cyklicznym apka od razu tworzy następny. Przy OC możesz zeskanować nową polisę, a data ustawi się sama.
• Z apki do Google. Termin pojawia się w kalendarzu „Dom” z przypomnieniami, więc widzicie go też poza Domownikiem.
• Z Google do apki. Przesunięcie daty w Google zmienia termin w sejfie. Całodniowe wydarzenie dodane ręcznie do „Domu” w Google trafia do sejfu jako termin typu „inne” do uzupełnienia, a wydarzenie z godziną zostaje zwykłym wydarzeniem.
• Usunięcie w Google. Termin nie znika od razu, tylko czeka na potwierdzenie w apce, żeby przypadkowe skasowanie nie wyczyściło sejfu.
Szablony sezonowe (opcjonalnie, wybierane przy starcie): zmiana opon wiosną i jesienią, PIT do 30 kwietnia, odpowietrzenie grzejników przed sezonem, przegląd apteczki.
Widok: oś najbliższych terminów, z wyróżnieniem tych, które przypadają w ciągu 7 dni.
Wydatki i paragony
Każdy wydatek odpowiada na dwa pytania: kto zapłacił i jak dzielimy. Na tym stoi całe rozliczenie miesiąca, a reszta pól wypełnia się z paragonu.
Pola wydatku
Pole
Jak się wypełnia
Kwota
Z paragonu albo ręcznie, w złotych lub obcej walucie
Data
Z paragonu, domyślnie dziś
Kto zapłacił
Ty, druga osoba albo wspólne konto. Domyślnie osoba, która dodaje
Podział
Wspólny według proporcji, mój, Twój albo podział niestandardowy (niżej)
Kategoria
Podpowiadana na podstawie sklepu i historii
Sklep
Tylko przy zakupach. Z paragonu albo z listy Waszych sklepów
Pozycje
Z paragonu, opcjonalnie: nazwa, ilość, cena, rabat
Zdjęcie i notatka
Zdjęcie paragonu albo PDF faktury zostaje przy wydatku
Dodawanie
• Zdjęcie paragonu aparatem w apce, z przycięciem. Apka odczytuje sklep, datę, sumę i pozycje razem z rabatami, a Ty potwierdzasz.
• Udostępnienie do apki: e-paragon albo zrzut z aplikacji sklepu, faktura w PDF, zdjęcie z galerii.
• E-mail Domownika: przekazana faktura czy e-paragon (sekcja niżej).
• Szybki wpis: kwota i kategoria w trzy sekundy, także z widgetu.
Elastyczny podział
Podział ustawia się dla całego wydatku albo dla każdej pozycji z paragonu osobno, a apka zawsze pokazuje, ile wychodzi na każdą osobę.
• Według proporcji gospodarstwa (domyślnie) albo wyjątku ustawionego dla kategorii.
• Procentowo: dowolna proporcja dla tego jednego wydatku, np. 70/30.
• Kwotowo: np. 120 zł na Ciebie, reszta według proporcji.
• W częściach: np. 2 części do 1, gdy łatwiej myśleć porcjami niż procentami.
• Po pozycjach: każdą pozycję paragonu oznaczasz jako wspólną, moją, Twoją albo z własnym podziałem. Twój szampon w Rossmannie osobno, reszta wspólnie.
• Kombinacje: kilka pozycji osobno, reszta procentowo albo kwotowo.
• Zgodność co do grosza: suma części zawsze równa się kwocie wydatku, a grosz z zaokrąglenia trafia do osoby, która płaciła.
• Zapisane schematy: często używany podział zapisujesz pod nazwą, np. „Rossmann: kosmetyki osobno”.
Sprytne rzeczy
• Domyślny podział. Apka uczy się z historii: zakupy w Biedronce zwykle wspólne, kosmetyki zwykle osobiste. Zawsze do zmiany jednym tapnięciem.
• Duplikaty. Ostrzeżenie, gdy ten sam paragon (sklep, data, kwota) wpada drugi raz, np. dodany przez oboje.
Stałe opłaty, waluty i wspólne konto
• Stałe opłaty cykliczne. Czynsz, media, internet i abonamenty definiujesz raz: kwota, dzień miesiąca, podział, kto płaci. Wydatek tworzy się sam co miesiąc, a przy zmiennej kwocie (np. prąd) apka prosi o wpisanie faktycznej.
• Obce waluty. Wydatek zapisuje się w oryginalnej walucie i przelicza na złote po średnim kursie NBP z dnia wydatku. Rozliczenie zawsze w złotych.
• Wspólne konto. Wydatki opłacone ze wspólnego konta liczą się w raportach, ale nie w saldzie, bo pieniądze już są wspólne.
E-mail Domownika
Gospodarstwo ma własny adres e-mail, na który przesyłacie faktury, e-paragony i dokumenty, a apka rozpoznaje je i proponuje, gdzie je zapisać.
• Faktura za prąd, internet czy czynsz: nowy wydatek z kwotą i PDF-em, a termin płatności jako przypomnienie w sejfie terminów.
• E-paragon ze sklepu albo potwierdzenie zamówienia online: wydatek ze sklepem i pozycjami.
• Polisa, umowa, dokument: propozycja terminu w sejfie z przypiętym plikiem.
• Skrzynka „Do przejrzenia”. Wszystko trafia najpierw tutaj, a zapisuje się dopiero po zatwierdzeniu.
• Kto może wysyłać: Wasze adresy oraz lista zaufanych nadawców, gdybyście ustawili automatyczne przekierowanie faktur od dostawców. Reszta jest odrzucana.
Rozliczenie miesiąca
Na koniec miesiąca apka liczy jedno saldo, czyli kto komu ile przelewa, i pokazuje pełną rozpiskę, którą można wyeksportować do Excela i sprawdzić samodzielnie.
Proporcja
• Dowolna proporcja gospodarstwa: 50/50, 60/40, 65/35 albo każda inna.
• Wyjątki dla kategorii, np. czynsz 50/50, a jedzenie 60/40.
• Wyjątki dla pojedynczego wydatku przez elastyczny podział (sekcja Wydatki).
• Zmiana od wybranego miesiąca. Zamknięte rozliczenia się nie przeliczają.
Jak liczone jest saldo
S_A = P_A - U_A + Z_{A \to B} - Z_{B \to A}
P_A to wspólne wydatki opłacone przez osobę A, U_A to jej udział w nich według proporcji, wyjątków i podziałów, a Z to wydatki opłacone za drugą osobę. Dodatnie saldo A oznacza, że B przelewa A tę kwotę.
Przykład przy proporcji 60/40

Osoba A (60%)
Osoba B (40%)
Zapłacone wspólne (razem 5000 zł)
3600 zł
1400 zł
Udział we wspólnych
3000 zł
2000 zł
Różnica
+600 zł
−600 zł
Zapłacone za drugą osobę
50 zł
30 zł
Saldo
+620 zł
−620 zł
B przelewa A 620 zł i miesiąc jest rozliczony.
Rozpiska w apce
1.  Podsumowanie: saldo i kto komu przelewa.
2.  Krok po kroku: suma wspólnych, udział każdej osoby, ile kto zapłacił, różnica, wydatki za drugą osobę, korekty, saldo. Ten sam układ co w przykładzie wyżej.
3.  Wspólne według kategorii, z proporcją użytą dla każdej.
4.  Wszystkie wydatki miesiąca: data, sklep, kwota, kto zapłacił, podział i udział każdej osoby.
5.  Osobno: stałe opłaty, wydatki w walutach z kursem, wydatki ze wspólnego konta (poza saldem).
6.  Korekty z poprzednich miesięcy.

Każdą liczbę w podsumowaniu da się kliknąć, a apka pokazuje wydatki, z których powstała.
Eksport do Excela
• Plik z arkuszami: Podsumowanie, Wydatki, Podziały, Korekty.
• Podsumowanie liczy się formułami z arkusza Wydatki, a nie wpisanymi liczbami, więc zmiana jednej kwoty od razu przelicza saldo i wszystko da się sprawdzić samodzielnie.
• Eksport dowolnego miesiąca albo zakresu miesięcy, także zamkniętych.
Jak to przebiega
1.  Przez cały miesiąc bieżące saldo widać na ekranie głównym i w widgecie.
2.  Pierwszego dnia miesiąca powiadomienie: „Rozliczamy listopad?”.
3.  Przegląd: wydatki bez ustawionego podziału, możliwe duplikaty, rozpiska.
4.  Oboje zatwierdzacie saldo.
5.  Przelew: kod QR do przelewu albo numer telefonu do BLIK-a, potem „przelane”.
6.  Miesiąc się zamyka. Wydatek dodany później z datą zamkniętego miesiąca trafia do kolejnego rozliczenia jako korekta.

Wspólne konto: wydatki ze wspólnego konta nie wchodzą do salda. Jeśli zasilacie je w ustalonej proporcji, wpłaty można zapisywać, żeby raport pokazywał, czy proporcja się zgadza.
Raporty
W wersji 1 jest tylko raport miesiąca. Analizy cen i inflacji to dodatek, schowany w zakładce Statystyki i odblokowany, gdy zbiorą się 2–3 miesiące paragonów.
Raport miesiąca (v1)
Gotowy pierwszego dnia miesiąca, razem z rozliczeniem. Jedno ciche powiadomienie, a na ekranie głównym tylko mała karta „Raport za listopad”.
• Suma wydatków, wspólne kontra osobiste.
• Kategorie i sklepy, na które poszło najwięcej.
• Porównanie z poprzednim miesiącem: co wzrosło, co spadło.
• Saldo rozliczenia i status przelewu.
• Drobiazgi z innych modułów: załatwione terminy, leki, którym kończy się ważność, najczęściej gotowany przepis.
Nice to have (zakładka Statystyki)
• Historia cen produktu. Pozycje z paragonów, np. „MLEKO ŁAC 3,2%1L”, apka łączy w jeden produkt. Wykres ceny w czasie, cena za kilogram albo litr, porównanie sklepów.
• Wasza inflacja. Zmiana kosztu Waszego koszyka rok do roku, zestawiona z oficjalną inflacją żywności z GUS.
• Trendy kategorii z 6–12 miesięcy i podsumowanie roku.
• Koszt mieszkania miesięcznie: stałe opłaty plus zmienne, w jednej liczbie.
Zasada: żadnych wykresów na ekranie głównym. Statystyki otwiera się wtedy, kiedy ktoś chce, a nie wyskakują same.
Quality of life
Cel tych drobiazgów jest jeden: dodanie czegokolwiek ma trwać kilka sekund, z dowolnego miejsca w telefonie.
• Jeden aparat do wszystkiego. Robisz zdjęcie, apka rozpoznaje, co to jest (paragon, opakowanie leku, polisa, strona z przepisem), i otwiera właściwy formularz z wypełnionymi polami.
• Udostępnianie do apki. Link do przepisu, PDF faktury, e-paragon czy zdjęcie wysyłasz do Domownika z dowolnej aplikacji.
• Widgety na ekran. Lista zakupów z odhaczaniem, zadania na dziś, zapas sprzętu cukrzycowego, saldo miesiąca, najbliższe terminy i przycisk szybkiego wydatku.
• Szybkie akcje z ikony. Przytrzymanie ikony: dodaj paragon, lista zakupów, nowy wydatek.
• Siri i Asystent Google. „Dodaj mleko do listy w Domowniku” bez otwierania apki.
• Powiadomienia z przyciskami. „OC za 7 dni” z opcjami „Załatwione” i „Przypomnij jutro”.
• Ekran Dziś. Wydarzenia, zadania, najbliższe terminy, lista zakupów i saldo w jednym widoku. Na tablecie w przedpokoju jako tryb pełnoekranowy.
• Wyszukiwarka globalna po przepisach, lekach, terminach, zadaniach i wydatkach.
• Cofnij zamiast pytać. Usunięcie pokazuje pasek „Cofnij” zamiast okienka „Na pewno?”
• Eksport danych razem ze zdjęciami, na wypadek przeprowadzki z apki.
• Onboarding w 5 krokach: gospodarstwo, zaproszenie drugiej osoby, kalendarze, Cookidoo, proporcja rozliczeń.
Otwarte pytania
Te rekomendacje obowiązują, dopóki ich nie zmienisz w tabeli.
Pytanie
Rekomendacja
Jaka domyślna proporcja i czy są wyjątki dla kategorii?
Ustawiane przy pierwszym uruchomieniu, do zmiany od wybranego miesiąca
Czy druga osoba widzi Twoje wydatki osobiste?
Widzi tylko sumę miesiąca. Wydatki za drugą osobę i podziały widzą oboje
Ile widać z prywatnego kalendarza drugiej osoby?
Pełne szczegóły, a wydarzenie oznaczone w Google jako prywatne pokazuje się jako „zajęty”
Na czyim koncie Google stoi kalendarz „Dom”?
Na koncie osoby, która zakłada gospodarstwo, udostępniony drugiej z prawem edycji
Kto może wysyłać maile do Domownika?
Wasze adresy plus lista zaufanych nadawców do automatycznych przekierowań
Co, gdy Cookidoo przestanie współpracować?
Lista działa dalej bez Cookidoo, a przepisy z Thermomiksa dodaje się wtedy linkiem 
