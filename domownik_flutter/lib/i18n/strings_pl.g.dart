///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

part of 'strings.g.dart';

// Path: <root>
typedef TranslationsPl = Translations; // ignore: unused_element
class Translations with BaseTranslations<AppLocale, Translations> {
	/// Returns the current translations of the given [context].
	///
	/// Usage:
	/// final t = Translations.of(context);
	static Translations of(BuildContext context) => InheritedLocaleData.of<AppLocale, Translations>(context).translations;

	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	Translations({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.pl,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <pl>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	dynamic operator[](String key) => _meta.getTranslation(key);

	late final Translations _root = this; // ignore: unused_field

	Translations $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => Translations(meta: meta ?? this.$meta);

	// Translations
	late final Translations$auth$pl auth = Translations$auth$pl.internal(_root);
	late final Translations$calendar$pl calendar = Translations$calendar$pl.internal(_root);
	late final Translations$camera$pl camera = Translations$camera$pl.internal(_root);
	late final Translations$common$pl common = Translations$common$pl.internal(_root);
	late final Translations$deadlines$pl deadlines = Translations$deadlines$pl.internal(_root);
	late final Translations$expenses$pl expenses = Translations$expenses$pl.internal(_root);
	late final Translations$inbox$pl inbox = Translations$inbox$pl.internal(_root);
	late final Translations$medicine$pl medicine = Translations$medicine$pl.internal(_root);
	late final Translations$more$pl more = Translations$more$pl.internal(_root);
	late final Translations$onboarding$pl onboarding = Translations$onboarding$pl.internal(_root);
	late final Translations$recipes$pl recipes = Translations$recipes$pl.internal(_root);
	late final Translations$reminders$pl reminders = Translations$reminders$pl.internal(_root);
	late final Translations$reports$pl reports = Translations$reports$pl.internal(_root);
	late final Translations$search$pl search = Translations$search$pl.internal(_root);
	late final Translations$settings$pl settings = Translations$settings$pl.internal(_root);
	late final Translations$settlement$pl settlement = Translations$settlement$pl.internal(_root);
	late final Translations$shopping$pl shopping = Translations$shopping$pl.internal(_root);
	late final Translations$shortcuts$pl shortcuts = Translations$shortcuts$pl.internal(_root);
	late final Translations$today$pl today = Translations$today$pl.internal(_root);
}

// Path: auth
class Translations$auth$pl {
	Translations$auth$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Domownik'
	String get title => 'Domownik';

	/// pl: 'Zaloguj się, żeby zacząć'
	String get subtitle => 'Zaloguj się, żeby zacząć';

	/// pl: 'Twój e-mail'
	String get emailLabel => 'Twój e-mail';

	/// pl: 'ola@example.com'
	String get emailHint => 'ola@example.com';

	/// pl: 'Wyślij kod'
	String get sendCode => 'Wyślij kod';

	/// pl: 'Kod z e-maila'
	String get codeLabel => 'Kod z e-maila';

	/// pl: 'Wysłaliśmy kod na {email}'
	String codeSent({required Object email}) => 'Wysłaliśmy kod na ${email}';

	/// pl: 'Zaloguj'
	String get signIn => 'Zaloguj';

	/// pl: 'Nie masz jeszcze konta. Założymy je dla tego adresu.'
	String get newAccount => 'Nie masz jeszcze konta. Założymy je dla tego adresu.';

	/// pl: 'Załóż konto'
	String get createAccount => 'Załóż konto';

	/// pl: 'Zmień adres'
	String get changeEmail => 'Zmień adres';

	/// pl: 'Nie udało się. Sprawdź połączenie i spróbuj jeszcze raz.'
	String get error => 'Nie udało się. Sprawdź połączenie i spróbuj jeszcze raz.';

	/// pl: 'Kontynuuj z Google'
	String get google => 'Kontynuuj z Google';
}

// Path: calendar
class Translations$calendar$pl {
	Translations$calendar$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Kalendarz i zadania'
	String get title => 'Kalendarz i zadania';

	/// pl: '{monthYear} · {week}'
	String subtitle({required Object monthYear, required Object week}) => '${monthYear} · ${week}';

	/// pl: 'Poprzedni tydzień'
	String get previousWeek => 'Poprzedni tydzień';

	/// pl: 'Następny tydzień'
	String get nextWeek => 'Następny tydzień';

	/// pl: 'Dodaj wydarzenie'
	String get addEvent => 'Dodaj wydarzenie';

	/// pl: 'Tego dnia nic nie ma.'
	String get nothingThisDay => 'Tego dnia nic nie ma.';

	/// pl: 'cały dzień'
	String get allDay => 'cały dzień';

	/// pl: 'do {time}'
	String until({required Object time}) => 'do ${time}';

	/// pl: 'Dom'
	String get home => 'Dom';

	/// pl: 'kalendarz: {name}'
	String calendarOf({required Object name}) => 'kalendarz: ${name}';

	/// pl: 'zadanie'
	String get taskBadge => 'zadanie';

	late final Translations$calendar$event$pl event = Translations$calendar$event$pl.internal(_root);
	late final Translations$calendar$tasks$pl tasks = Translations$calendar$tasks$pl.internal(_root);
	late final Translations$calendar$today$pl today = Translations$calendar$today$pl.internal(_root);
	late final Translations$calendar$medicine$pl medicine = Translations$calendar$medicine$pl.internal(_root);
	late final Translations$calendar$google$pl google = Translations$calendar$google$pl.internal(_root);
}

// Path: camera
class Translations$camera$pl {
	Translations$camera$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Zdjęcie'
	String get title => 'Zdjęcie';

	/// pl: 'Czytam zdjęcie…'
	String get reading => 'Czytam zdjęcie…';

	/// pl: 'Co jest na zdjęciu?'
	String get question => 'Co jest na zdjęciu?';

	/// pl: 'Zrób zdjęcie jeszcze raz'
	String get again => 'Zrób zdjęcie jeszcze raz';

	late final Translations$camera$kinds$pl kinds = Translations$camera$kinds$pl.internal(_root);
}

// Path: common
class Translations$common$pl {
	Translations$common$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Domownik'
	String get appName => 'Domownik';

	/// pl: 'Nie ma takiej strony'
	String get notFound => 'Nie ma takiej strony';

	/// pl: 'Cofnij'
	String get undo => 'Cofnij';

	/// pl: 'Zamknij'
	String get close => 'Zamknij';

	/// pl: 'Zapisz'
	String get save => 'Zapisz';

	/// pl: 'Anuluj'
	String get cancel => 'Anuluj';

	/// pl: 'Dodaj'
	String get add => 'Dodaj';

	/// pl: 'Usuń'
	String get delete => 'Usuń';

	/// pl: 'Edytuj'
	String get edit => 'Edytuj';

	/// pl: 'Usunięto „{name}”'
	String deleted({required Object name}) => 'Usunięto „${name}”';

	late final Translations$common$tabs$pl tabs = Translations$common$tabs$pl.internal(_root);

	/// pl: 'Aparat'
	String get camera => 'Aparat';

	/// pl: 'Wstecz'
	String get back => 'Wstecz';

	late final Translations$common$validation$pl validation = Translations$common$validation$pl.internal(_root);

	/// pl: 'Nie udało się wczytać danych.'
	String get loadError => 'Nie udało się wczytać danych.';

	late final Translations$common$dates$pl dates = Translations$common$dates$pl.internal(_root);
	late final Translations$common$deadlineTypes$pl deadlineTypes = Translations$common$deadlineTypes$pl.internal(_root);

	/// pl: '(zero) {dziś} (one) {jutro} (few) {za {n} dni} (many) {za {n} dni} (other) {za {n} dnia}'
	String inDays({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		zero: 'dziś',
		one: 'jutro',
		few: 'za ${n} dni',
		many: 'za ${n} dni',
		other: 'za ${n} dnia',
	);

	/// pl: '(one) {{n} dzień temu} (few) {{n} dni temu} (many) {{n} dni temu} (other) {{n} dnia temu}'
	String daysAgo({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} dzień temu',
		few: '${n} dni temu',
		many: '${n} dni temu',
		other: '${n} dnia temu',
	);

	late final Translations$common$attachments$pl attachments = Translations$common$attachments$pl.internal(_root);

	/// pl: 'wspólne'
	String get shared => 'wspólne';

	/// pl: '{amount} zł'
	String money({required Object amount}) => '${amount} zł';

	late final Translations$common$expenseCategories$pl expenseCategories = Translations$common$expenseCategories$pl.internal(_root);

	/// pl: 'Kopiuj'
	String get copy => 'Kopiuj';
}

// Path: deadlines
class Translations$deadlines$pl {
	Translations$deadlines$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Sejf terminów'
	String get title => 'Sejf terminów';

	/// pl: '(zero) {Brak aktywnych · widoczne w kalendarzu „Dom”} (one) {{n} aktywny · widoczne w kalendarzu „Dom”} (few) {{n} aktywne · widoczne w kalendarzu „Dom”} (many) {{n} aktywnych · widoczne w kalendarzu „Dom”} (other) {{n} aktywnego · widoczne w kalendarzu „Dom”}'
	String subtitle({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		zero: 'Brak aktywnych · widoczne w kalendarzu „Dom”',
		one: '${n} aktywny · widoczne w kalendarzu „Dom”',
		few: '${n} aktywne · widoczne w kalendarzu „Dom”',
		many: '${n} aktywnych · widoczne w kalendarzu „Dom”',
		other: '${n} aktywnego · widoczne w kalendarzu „Dom”',
	);

	/// pl: 'Dodaj termin'
	String get add => 'Dodaj termin';

	/// pl: 'Sejf jest pusty. Dodajcie OC, przegląd, dowody i gwarancje, a apka przypomni o nich w kalendarzu.'
	String get empty => 'Sejf jest pusty. Dodajcie OC, przegląd, dowody i gwarancje, a apka przypomni o nich w kalendarzu.';

	late final Translations$deadlines$groups$pl groups = Translations$deadlines$groups$pl.internal(_root);

	/// pl: 'po terminie'
	String get overdue => 'po terminie';

	/// pl: 'Załatwione'
	String get done => 'Załatwione';

	/// pl: 'Załatwione, następny termin: {day}'
	String doneNext({required Object day}) => 'Załatwione, następny termin: ${day}';

	late final Translations$deadlines$repeat$pl repeat = Translations$deadlines$repeat$pl.internal(_root);
	late final Translations$deadlines$templates$pl templates = Translations$deadlines$templates$pl.internal(_root);
	late final Translations$deadlines$sheet$pl sheet = Translations$deadlines$sheet$pl.internal(_root);
	late final Translations$deadlines$reminders$pl reminders = Translations$deadlines$reminders$pl.internal(_root);
	late final Translations$deadlines$deletedInGoogle$pl deletedInGoogle = Translations$deadlines$deletedInGoogle$pl.internal(_root);
}

// Path: expenses
class Translations$expenses$pl {
	Translations$expenses$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Wydatki'
	String get title => 'Wydatki';

	/// pl: '{month} · razem {amount}'
	String monthTotal({required Object month, required Object amount}) => '${month} · razem ${amount}';

	/// pl: 'Dodaj wydatek'
	String get add => 'Dodaj wydatek';

	/// pl: 'W tym miesiącu nic jeszcze nie ma. Dodaj paragon albo szybki wpis.'
	String get empty => 'W tym miesiącu nic jeszcze nie ma. Dodaj paragon albo szybki wpis.';

	late final Translations$expenses$personal$pl personal = Translations$expenses$personal$pl.internal(_root);
	late final Translations$expenses$balance$pl balance = Translations$expenses$balance$pl.internal(_root);
	late final Translations$expenses$due$pl due = Translations$expenses$due$pl.internal(_root);
	late final Translations$expenses$row$pl row = Translations$expenses$row$pl.internal(_root);
	late final Translations$expenses$edit$pl edit = Translations$expenses$edit$pl.internal(_root);
	late final Translations$expenses$charges$pl charges = Translations$expenses$charges$pl.internal(_root);
	late final Translations$expenses$ratios$pl ratios = Translations$expenses$ratios$pl.internal(_root);
	late final Translations$expenses$lines$pl lines = Translations$expenses$lines$pl.internal(_root);
	late final Translations$expenses$scan$pl scan = Translations$expenses$scan$pl.internal(_root);
	late final Translations$expenses$currency$pl currency = Translations$expenses$currency$pl.internal(_root);
	late final Translations$expenses$inbox$pl inbox = Translations$expenses$inbox$pl.internal(_root);
}

// Path: inbox
class Translations$inbox$pl {
	Translations$inbox$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Do przejrzenia'
	String get title => 'Do przejrzenia';

	/// pl: '(zero) {Nic nie czeka} (one) {{n} wiadomość z e-maila Domownika} (few) {{n} wiadomości z e-maila Domownika} (many) {{n} wiadomości z e-maila Domownika} (other) {{n} wiadomości z e-maila Domownika}'
	String subtitle({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		zero: 'Nic nie czeka',
		one: '${n} wiadomość z e-maila Domownika',
		few: '${n} wiadomości z e-maila Domownika',
		many: '${n} wiadomości z e-maila Domownika',
		other: '${n} wiadomości z e-maila Domownika',
	);

	/// pl: 'Pusto. Faktury i e-paragony przesłane na adres Domownika pojawią się tutaj do zatwierdzenia.'
	String get empty => 'Pusto. Faktury i e-paragony przesłane na adres Domownika pojawią się tutaj do zatwierdzenia.';

	/// pl: 'E-mail Domownika'
	String get addressTitle => 'E-mail Domownika';

	/// pl: 'Przekazuj tu faktury, e-paragony i polisy. Przyjmujemy maile od Was i od zaufanych nadawców z ustawień.'
	String get addressHint => 'Przekazuj tu faktury, e-paragony i polisy. Przyjmujemy maile od Was i od zaufanych nadawców z ustawień.';

	/// pl: 'Adres pojawi się, gdy będziesz online i serwer będzie miał skonfigurowaną skrzynkę.'
	String get addressMissing => 'Adres pojawi się, gdy będziesz online i serwer będzie miał skonfigurowaną skrzynkę.';

	/// pl: 'Skopiowano adres'
	String get copied => 'Skopiowano adres';

	/// pl: 'Od {sender} · {day}'
	String from({required Object sender, required Object day}) => 'Od ${sender} · ${day}';

	/// pl: 'termin {day}'
	String due({required Object day}) => 'termin ${day}';

	late final Translations$inbox$kinds$pl kinds = Translations$inbox$kinds$pl.internal(_root);

	/// pl: 'Jako wydatek'
	String get saveExpense => 'Jako wydatek';

	/// pl: 'Do sejfu'
	String get saveDeadline => 'Do sejfu';

	/// pl: 'Odrzuć'
	String get dismiss => 'Odrzuć';

	/// pl: 'Odrzucono wiadomość'
	String get dismissed => 'Odrzucono wiadomość';

	late final Translations$inbox$trusted$pl trusted = Translations$inbox$trusted$pl.internal(_root);
}

// Path: medicine
class Translations$medicine$pl {
	Translations$medicine$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Apteczka'
	String get title => 'Apteczka';

	/// pl: '{name} · leczenie cukrzycy'
	String subtitleDiabetes({required Object name}) => '${name} · leczenie cukrzycy';

	/// pl: 'Cukrzyca i pozostałe leki'
	String get subtitleShared => 'Cukrzyca i pozostałe leki';

	late final Translations$medicine$tabs$pl tabs = Translations$medicine$tabs$pl.internal(_root);

	/// pl: 'Dodaj'
	String get add => 'Dodaj';

	late final Translations$medicine$next$pl next = Translations$medicine$next$pl.internal(_root);
	late final Translations$medicine$prescription$pl prescription = Translations$medicine$prescription$pl.internal(_root);
	late final Translations$medicine$supplies$pl supplies = Translations$medicine$supplies$pl.internal(_root);
	late final Translations$medicine$medicines$pl medicines = Translations$medicine$medicines$pl.internal(_root);
	late final Translations$medicine$sheet$pl sheet = Translations$medicine$sheet$pl.internal(_root);
	late final Translations$medicine$purchase$pl purchase = Translations$medicine$purchase$pl.internal(_root);
	late final Translations$medicine$history$pl history = Translations$medicine$history$pl.internal(_root);
	late final Translations$medicine$review$pl review = Translations$medicine$review$pl.internal(_root);
}

// Path: more
class Translations$more$pl {
	Translations$more$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Więcej'
	String get title => 'Więcej';

	late final Translations$more$modules$pl modules = Translations$more$modules$pl.internal(_root);

	/// pl: '(one) {{n} do przejrzenia} (few) {{n} do przejrzenia} (many) {{n} do przejrzenia} (other) {{n} do przejrzenia}'
	String inboxBadge({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} do przejrzenia',
		few: '${n} do przejrzenia',
		many: '${n} do przejrzenia',
		other: '${n} do przejrzenia',
	);
}

// Path: onboarding
class Translations$onboarding$pl {
	Translations$onboarding$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Onboarding'
	String get title => 'Onboarding';

	/// pl: 'Krok {current} z {count}'
	String step({required Object current, required Object count}) => 'Krok ${current} z ${count}';

	/// pl: 'Dalej'
	String get next => 'Dalej';

	/// pl: 'Gotowe'
	String get done => 'Gotowe';

	/// pl: 'Jak masz na imię?'
	String get myNameLabel => 'Jak masz na imię?';

	/// pl: 'Szymon'
	String get myNameHint => 'Szymon';

	/// pl: 'Nie udało się. Do tego kroku potrzebny jest internet, spróbuj jeszcze raz.'
	String get error => 'Nie udało się. Do tego kroku potrzebny jest internet, spróbuj jeszcze raz.';

	late final Translations$onboarding$household$pl household = Translations$onboarding$household$pl.internal(_root);
	late final Translations$onboarding$join$pl join = Translations$onboarding$join$pl.internal(_root);
	late final Translations$onboarding$invite$pl invite = Translations$onboarding$invite$pl.internal(_root);
	late final Translations$onboarding$calendars$pl calendars = Translations$onboarding$calendars$pl.internal(_root);
	late final Translations$onboarding$cookidoo$pl cookidoo = Translations$onboarding$cookidoo$pl.internal(_root);
	late final Translations$onboarding$ratio$pl ratio = Translations$onboarding$ratio$pl.internal(_root);
}

// Path: recipes
class Translations$recipes$pl {
	Translations$recipes$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Przepisy'
	String get title => 'Przepisy';

	/// pl: 'Szukaj po nazwie, składniku albo tagu'
	String get searchHint => 'Szukaj po nazwie, składniku albo tagu';

	/// pl: 'Ulubione'
	String get favorites => 'Ulubione';

	/// pl: 'Dodaj przepis'
	String get add => 'Dodaj przepis';

	/// pl: 'Nie macie jeszcze przepisów. Dodajcie pierwszy, a jego składniki jednym ruchem trafią na listę.'
	String get empty => 'Nie macie jeszcze przepisów. Dodajcie pierwszy, a jego składniki jednym ruchem trafią na listę.';

	/// pl: 'Nic nie pasuje do wyszukiwania.'
	String get noResults => 'Nic nie pasuje do wyszukiwania.';

	/// pl: '{n} min'
	String minutes({required Object n}) => '${n} min';

	/// pl: '(one) {{n} porcja} (few) {{n} porcje} (many) {{n} porcji} (other) {{n} porcji}'
	String servings({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} porcja',
		few: '${n} porcje',
		many: '${n} porcji',
		other: '${n} porcji',
	);

	/// pl: '(one) {robiony {n} raz} (few) {robiony {n} razy} (many) {robiony {n} razy} (other) {robiony {n} razy}'
	String cooked({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: 'robiony ${n} raz',
		few: 'robiony ${n} razy',
		many: 'robiony ${n} razy',
		other: 'robiony ${n} razy',
	);

	/// pl: '(zero) {ostatnio dziś} (one) {ostatnio wczoraj} (few) {ostatnio {n} dni temu} (many) {ostatnio {n} dni temu} (other) {ostatnio {n} dnia temu}'
	String lastCooked({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		zero: 'ostatnio dziś',
		one: 'ostatnio wczoraj',
		few: 'ostatnio ${n} dni temu',
		many: 'ostatnio ${n} dni temu',
		other: 'ostatnio ${n} dnia temu',
	);

	/// pl: 'jeszcze nie robiony'
	String get neverCooked => 'jeszcze nie robiony';

	/// pl: 'Składniki'
	String get ingredients => 'Składniki';

	/// pl: 'Kroki'
	String get steps => 'Kroki';

	/// pl: 'Notatka'
	String get notes => 'Notatka';

	/// pl: 'Oceny'
	String get ratings => 'Oceny';

	/// pl: '{name} {rating}/5'
	String rating({required Object name, required Object rating}) => '${name} ${rating}/5';

	/// pl: 'na liście'
	String get onList => 'na liście';

	/// pl: 'brak'
	String get missing => 'brak';

	/// pl: 'Dotknij składnika, którego brakuje w domu.'
	String get markMissingHint => 'Dotknij składnika, którego brakuje w domu.';

	/// pl: '(one) {Dodaj {n} brakujący do listy} (few) {Dodaj {n} brakujące do listy} (many) {Dodaj {n} brakujących do listy} (other) {Dodaj {n} brakującego do listy}'
	String addMissing({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: 'Dodaj ${n} brakujący do listy',
		few: 'Dodaj ${n} brakujące do listy',
		many: 'Dodaj ${n} brakujących do listy',
		other: 'Dodaj ${n} brakującego do listy',
	);

	/// pl: '(one) {Dodano {n} składnik do listy} (few) {Dodano {n} składniki do listy} (many) {Dodano {n} składników do listy} (other) {Dodano {n} składnika do listy}'
	String addedToList({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: 'Dodano ${n} składnik do listy',
		few: 'Dodano ${n} składniki do listy',
		many: 'Dodano ${n} składników do listy',
		other: 'Dodano ${n} składnika do listy',
	);

	/// pl: 'Gotuj'
	String get cook => 'Gotuj';

	/// pl: 'Dodaj do ulubionych'
	String get favorite => 'Dodaj do ulubionych';

	/// pl: 'Usuń z ulubionych'
	String get unfavorite => 'Usuń z ulubionych';

	/// pl: 'Mniej porcji'
	String get lessServings => 'Mniej porcji';

	/// pl: 'Więcej porcji'
	String get moreServings => 'Więcej porcji';

	/// pl: 'Tego przepisu już nie ma.'
	String get notFound => 'Tego przepisu już nie ma.';

	late final Translations$recipes$edit$pl edit = Translations$recipes$edit$pl.internal(_root);
	late final Translations$recipes$cooking$pl cooking = Translations$recipes$cooking$pl.internal(_root);
}

// Path: reminders
class Translations$reminders$pl {
	Translations$reminders$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Przypomnienia'
	String get channel => 'Przypomnienia';

	/// pl: 'Terminy, recepty, wykupy, leki i rozliczenie miesiąca'
	String get channelDescription => 'Terminy, recepty, wykupy, leki i rozliczenie miesiąca';

	/// pl: 'Termin {when}, {day}'
	String deadline({required Object when, required Object day}) => 'Termin ${when}, ${day}';

	/// pl: 'Ważny do {day}. Sprawdź apteczkę.'
	String expiry({required Object day}) => 'Ważny do ${day}. Sprawdź apteczkę.';

	/// pl: '{name}: kończy się zlecenie'
	String prescriptionTitle({required Object name}) => '${name}: kończy się zlecenie';

	/// pl: 'Umów wizytę po nowe przed {day}.'
	String prescription({required Object day}) => 'Umów wizytę po nowe przed ${day}.';

	/// pl: '{name}: wykup {when}'
	String purchaseTitle({required Object name, required Object when}) => '${name}: wykup ${when}';

	/// pl: 'Zapisz wykup w apteczce, a apka wyliczy następny.'
	String get purchase => 'Zapisz wykup w apteczce, a apka wyliczy następny.';

	/// pl: '{name}: dziś wymiana'
	String changeTitle({required Object name}) => '${name}: dziś wymiana';

	/// pl: 'Po założeniu nowej stuknij „Otwarte nowe”.'
	String get change => 'Po założeniu nowej stuknij „Otwarte nowe”.';

	/// pl: 'Czas rozliczyć: {month}'
	String settlementTitle({required Object month}) => 'Czas rozliczyć: ${month}';

	/// pl: 'Saldo i przelew czekają w wydatkach.'
	String get settlement => 'Saldo i przelew czekają w wydatkach.';

	/// pl: 'Przegląd apteczki'
	String get reviewTitle => 'Przegląd apteczki';

	/// pl: 'Sprawdź daty ważności. Przeterminowane leki oddaje się do pojemnika w aptece.'
	String get review => 'Sprawdź daty ważności. Przeterminowane leki oddaje się do pojemnika w aptece.';

	/// pl: 'W niedzielę sklepy są zamknięte'
	String get sundayTitle => 'W niedzielę sklepy są zamknięte';

	/// pl: '(one) {Na liście zakupów jest {n} pozycja.} (few) {Na liście zakupów są {n} pozycje.} (many) {Na liście zakupów jest {n} pozycji.} (other) {Na liście zakupów jest {n} pozycji.}'
	String sunday({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: 'Na liście zakupów jest ${n} pozycja.',
		few: 'Na liście zakupów są ${n} pozycje.',
		many: 'Na liście zakupów jest ${n} pozycji.',
		other: 'Na liście zakupów jest ${n} pozycji.',
	);

	late final Translations$reminders$actions$pl actions = Translations$reminders$actions$pl.internal(_root);

	/// pl: 'Zadania'
	String get tasksChannel => 'Zadania';

	/// pl: 'Zadania i prośby od drugiej osoby'
	String get tasksChannelDescription => 'Zadania i prośby od drugiej osoby';

	/// pl: '{name}: nowe zadanie dla Ciebie'
	String taskForYou({required Object name}) => '${name}: nowe zadanie dla Ciebie';

	late final Translations$reminders$suggestion$pl suggestion = Translations$reminders$suggestion$pl.internal(_root);
}

// Path: reports
class Translations$reports$pl {
	Translations$reports$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Raport miesiąca'
	String get title => 'Raport miesiąca';

	/// pl: '{month}'
	String subtitle({required Object month}) => '${month}';

	/// pl: 'Wydane razem'
	String get total => 'Wydane razem';

	/// pl: '{change} względem poprzedniego miesiąca'
	String vsPrevious({required Object change}) => '${change} względem poprzedniego miesiąca';

	/// pl: 'Tyle samo co w poprzednim miesiącu'
	String get sameAsPrevious => 'Tyle samo co w poprzednim miesiącu';

	/// pl: 'Brak danych z poprzedniego miesiąca'
	String get noPrevious => 'Brak danych z poprzedniego miesiąca';

	late final Translations$reports$split$pl split = Translations$reports$split$pl.internal(_root);

	/// pl: 'Kategorie'
	String get categories => 'Kategorie';

	/// pl: 'Sklepy'
	String get stores => 'Sklepy';

	/// pl: '(one) {{n} wydatek} (few) {{n} wydatki} (many) {{n} wydatków} (other) {{n} wydatku}'
	String storeCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} wydatek',
		few: '${n} wydatki',
		many: '${n} wydatków',
		other: '${n} wydatku',
	);

	late final Translations$reports$changes$pl changes = Translations$reports$changes$pl.internal(_root);
	late final Translations$reports$settlement$pl settlement = Translations$reports$settlement$pl.internal(_root);
	late final Translations$reports$home$pl home = Translations$reports$home$pl.internal(_root);
}

// Path: search
class Translations$search$pl {
	Translations$search$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Szukaj'
	String get title => 'Szukaj';

	/// pl: 'Szukaj w Domowniku'
	String get button => 'Szukaj w Domowniku';

	/// pl: 'Przepis, lek, termin, zadanie, wydatek…'
	String get hint => 'Przepis, lek, termin, zadanie, wydatek…';

	/// pl: 'Wpisz co najmniej dwie litery'
	String get start => 'Wpisz co najmniej dwie litery';

	/// pl: 'Nic nie znaleziono'
	String get empty => 'Nic nie znaleziono';

	/// pl: 'składnik: {name}'
	String ingredient({required Object name}) => 'składnik: ${name}';

	/// pl: 'zrobione'
	String get done => 'zrobione';

	late final Translations$search$kinds$pl kinds = Translations$search$kinds$pl.internal(_root);
}

// Path: settings
class Translations$settings$pl {
	Translations$settings$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Ustawienia'
	String get title => 'Ustawienia';

	late final Translations$settings$appearance$pl appearance = Translations$settings$appearance$pl.internal(_root);
	late final Translations$settings$language$pl language = Translations$settings$language$pl.internal(_root);
	late final Translations$settings$household$pl household = Translations$settings$household$pl.internal(_root);

	/// pl: 'Połączenia'
	String get connections => 'Połączenia';

	late final Translations$settings$board$pl board = Translations$settings$board$pl.internal(_root);
	late final Translations$settings$export$pl export = Translations$settings$export$pl.internal(_root);

	/// pl: 'Wyloguj'
	String get signOut => 'Wyloguj';
}

// Path: settlement
class Translations$settlement$pl {
	Translations$settlement$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Rozliczenie'
	String get title => 'Rozliczenie';

	/// pl: '{month} · proporcja {ratio}'
	String subtitle({required Object month, required Object ratio}) => '${month} · proporcja ${ratio}';

	/// pl: 'Przelew: {from} → {to}'
	String transfer({required Object from, required Object to}) => 'Przelew: ${from} → ${to}';

	/// pl: 'Jesteście rozliczeni'
	String get settled => 'Jesteście rozliczeni';

	/// pl: 'Zamknięte {day}'
	String closed({required Object day}) => 'Zamknięte ${day}';

	/// pl: 'Przelew zrobiony {day}'
	String transferred({required Object day}) => 'Przelew zrobiony ${day}';

	/// pl: 'Przelew jeszcze nie'
	String get notTransferred => 'Przelew jeszcze nie';

	/// pl: 'Po zamknięciu wydatki zmieniły saldo o {amount}. Różnica przejdzie do rozliczenia za {month} jako korekta.'
	String changedAfterClosing({required Object amount, required Object month}) => 'Po zamknięciu wydatki zmieniły saldo o ${amount}. Różnica przejdzie do rozliczenia za ${month} jako korekta.';

	/// pl: '(one) {Do przejrzenia: {n} możliwy duplikat} (few) {Do przejrzenia: {n} możliwe duplikaty} (many) {Do przejrzenia: {n} możliwych duplikatów} (other) {Do przejrzenia: {n} możliwego duplikatu}'
	String review({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: 'Do przejrzenia: ${n} możliwy duplikat',
		few: 'Do przejrzenia: ${n} możliwe duplikaty',
		many: 'Do przejrzenia: ${n} możliwych duplikatów',
		other: 'Do przejrzenia: ${n} możliwego duplikatu',
	);

	late final Translations$settlement$steps$pl steps = Translations$settlement$steps$pl.internal(_root);
	late final Translations$settlement$categories$pl categories = Translations$settlement$categories$pl.internal(_root);

	/// pl: 'W tym miesiącu nie ma wspólnych wydatków do rozliczenia.'
	String get empty => 'W tym miesiącu nie ma wspólnych wydatków do rozliczenia.';

	/// pl: 'Zamknij miesiąc'
	String get close => 'Zamknij miesiąc';

	/// pl: 'Zamknięto rozliczenie: {month}'
	String closedMessage({required Object month}) => 'Zamknięto rozliczenie: ${month}';

	/// pl: 'Przelew zrobiony'
	String get markTransferred => 'Przelew zrobiony';

	/// pl: 'Cofnij oznaczenie przelewu'
	String get unmarkTransferred => 'Cofnij oznaczenie przelewu';

	/// pl: 'Otwórz ponownie'
	String get reopen => 'Otwórz ponownie';

	/// pl: 'Otwarto ponownie: {month}'
	String reopenedMessage({required Object month}) => 'Otwarto ponownie: ${month}';

	/// pl: '{label}: {name}'
	String expensesOf({required Object label, required Object name}) => '${label}: ${name}';

	late final Translations$settlement$export$pl export = Translations$settlement$export$pl.internal(_root);
	late final Translations$settlement$qr$pl qr = Translations$settlement$qr$pl.internal(_root);
	late final Translations$settlement$request$pl request = Translations$settlement$request$pl.internal(_root);

	/// pl: 'Zatwierdzam saldo'
	String get approve => 'Zatwierdzam saldo';

	/// pl: 'Cofnij zatwierdzenie'
	String get withdraw => 'Cofnij zatwierdzenie';

	late final Translations$settlement$approval$pl approval = Translations$settlement$approval$pl.internal(_root);

	/// pl: 'Raport miesiąca'
	String get openReport => 'Raport miesiąca';
}

// Path: shopping
class Translations$shopping$pl {
	Translations$shopping$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Lista zakupów'
	String get title => 'Lista zakupów';

	/// pl: '{toBuy} do kupienia · {checked} odhaczone'
	String summary({required Object toBuy, required Object checked}) => '${toBuy} do kupienia · ${checked} odhaczone';

	/// pl: 'Dodaj produkt, np. 2 l mleka'
	String get quickAddHint => 'Dodaj produkt, np. 2 l mleka';

	/// pl: 'Dodaj produkt'
	String get quickAddLabel => 'Dodaj produkt';

	/// pl: 'Kolejność działów jak na Waszej trasie'
	String get storeOrderHint => 'Kolejność działów jak na Waszej trasie';

	/// pl: 'Dodaj sklep'
	String get noStore => 'Dodaj sklep';

	/// pl: 'Ustaw kolejność działów jak na Waszej trasie'
	String get noStoreHint => 'Ustaw kolejność działów jak na Waszej trasie';

	/// pl: 'Odhaczone'
	String get checkedSection => 'Odhaczone';

	/// pl: 'odhaczył(a) {name}'
	String checkedBy({required Object name}) => 'odhaczył(a) ${name}';

	/// pl: 'Dodaj paragon'
	String get addReceipt => 'Dodaj paragon';

	/// pl: 'Wyczyść odhaczone'
	String get clearChecked => 'Wyczyść odhaczone';

	/// pl: '(one) {Usunięto {n} produkt} (few) {Usunięto {n} produkty} (many) {Usunięto {n} produktów} (other) {Usunięto {n} produktu}'
	String cleared({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: 'Usunięto ${n} produkt',
		few: 'Usunięto ${n} produkty',
		many: 'Usunięto ${n} produktów',
		other: 'Usunięto ${n} produktu',
	);

	/// pl: 'Lista jest pusta. Dopisz coś powyżej albo dodaj składniki z przepisu.'
	String get empty => 'Lista jest pusta. Dopisz coś powyżej albo dodaj składniki z przepisu.';

	/// pl: '(one) {{n} przepis} (few) {{n} przepisy} (many) {{n} przepisów} (other) {{n} przepisu}'
	String recipes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} przepis',
		few: '${n} przepisy',
		many: '${n} przepisów',
		other: '${n} przepisu',
	);

	/// pl: '(one) {{n} pozycja} (few) {{n} pozycje} (many) {{n} pozycji} (other) {{n} pozycji}'
	String itemCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} pozycja',
		few: '${n} pozycje',
		many: '${n} pozycji',
		other: '${n} pozycji',
	);

	late final Translations$shopping$sources$pl sources = Translations$shopping$sources$pl.internal(_root);
	late final Translations$shopping$sections$pl sections = Translations$shopping$sections$pl.internal(_root);
	late final Translations$shopping$stores$pl stores = Translations$shopping$stores$pl.internal(_root);
	late final Translations$shopping$item$pl item = Translations$shopping$item$pl.internal(_root);
	late final Translations$shopping$cookidoo$pl cookidoo = Translations$shopping$cookidoo$pl.internal(_root);
}

// Path: shortcuts
class Translations$shortcuts$pl {
	Translations$shortcuts$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	late final Translations$shortcuts$actions$pl actions = Translations$shortcuts$actions$pl.internal(_root);
	late final Translations$shortcuts$widgets$pl widgets = Translations$shortcuts$widgets$pl.internal(_root);
	late final Translations$shortcuts$share$pl share = Translations$shortcuts$share$pl.internal(_root);
	late final Translations$shortcuts$voice$pl voice = Translations$shortcuts$voice$pl.internal(_root);
}

// Path: today
class Translations$today$pl {
	Translations$today$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Dziś'
	String get title => 'Dziś';

	late final Translations$today$modules$pl modules = Translations$today$modules$pl.internal(_root);

	/// pl: '{weekday}, {day}'
	String date({required Object weekday, required Object day}) => '${weekday}, ${day}';

	late final Translations$today$balance$pl balance = Translations$today$balance$pl.internal(_root);
	late final Translations$today$sync$pl sync = Translations$today$sync$pl.internal(_root);
	late final Translations$today$report$pl report = Translations$today$report$pl.internal(_root);
	late final Translations$today$board$pl board = Translations$today$board$pl.internal(_root);
}

// Path: calendar.event
class Translations$calendar$event$pl {
	Translations$calendar$event$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Nowe wydarzenie'
	String get newTitle => 'Nowe wydarzenie';

	/// pl: 'Wydarzenie'
	String get editTitle => 'Wydarzenie';

	/// pl: 'Co'
	String get titleLabel => 'Co';

	/// pl: 'np. Odbiór komody'
	String get titleHint => 'np. Odbiór komody';

	/// pl: 'Dzień'
	String get dayLabel => 'Dzień';

	/// pl: 'Cały dzień'
	String get allDayLabel => 'Cały dzień';

	/// pl: 'Od'
	String get startLabel => 'Od';

	/// pl: 'Do'
	String get endLabel => 'Do';

	/// pl: 'Gdzie'
	String get placeLabel => 'Gdzie';

	/// pl: 'Notatka'
	String get notesLabel => 'Notatka';

	/// pl: 'Czyje'
	String get whoLabel => 'Czyje';

	/// pl: 'Koniec musi być po początku'
	String get endBeforeStart => 'Koniec musi być po początku';

	/// pl: 'Zajęte'
	String get busy => 'Zajęte';

	/// pl: 'Tylko ten dzień'
	String get scopeOne => 'Tylko ten dzień';

	/// pl: 'Cała seria'
	String get scopeSeries => 'Cała seria';

	/// pl: 'Powtarza się'
	String get repeatLabel => 'Powtarza się';

	late final Translations$calendar$event$repeat$pl repeat = Translations$calendar$event$repeat$pl.internal(_root);

	/// pl: 'Rozumiem'
	String get conflictOk => 'Rozumiem';

	/// pl: 'Usuń tylko ten dzień'
	String get skipOccurrence => 'Usuń tylko ten dzień';
}

// Path: calendar.tasks
class Translations$calendar$tasks$pl {
	Translations$calendar$tasks$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Zadania'
	String get title => 'Zadania';

	/// pl: 'Moje'
	String get mine => 'Moje';

	/// pl: '{name}'
	String partner({required Object name}) => '${name}';

	/// pl: 'Wspólne'
	String get shared => 'Wspólne';

	/// pl: 'Dodaj zadanie'
	String get addHint => 'Dodaj zadanie';

	/// pl: 'Pusto. Dopisz coś powyżej.'
	String get empty => 'Pusto. Dopisz coś powyżej.';

	/// pl: 'Biorę to'
	String get take => 'Biorę to';

	/// pl: 'do {day}'
	String due({required Object day}) => 'do ${day}';

	/// pl: 'po terminie: {day}'
	String overdue({required Object day}) => 'po terminie: ${day}';

	late final Translations$calendar$tasks$repeat$pl repeat = Translations$calendar$tasks$repeat$pl.internal(_root);
	late final Translations$calendar$tasks$pending$pl pending = Translations$calendar$tasks$pending$pl.internal(_root);
	late final Translations$calendar$tasks$request$pl request = Translations$calendar$tasks$request$pl.internal(_root);

	/// pl: 'Zatwierdź'
	String get accept => 'Zatwierdź';

	/// pl: 'Odrzuć'
	String get reject => 'Odrzuć';

	/// pl: 'Wysłano prośbę, decyduje {name}'
	String requestSent({required Object name}) => 'Wysłano prośbę, decyduje ${name}';

	/// pl: 'Zrobione'
	String get done => 'Zrobione';

	/// pl: 'zrobił(a) {name}'
	String doneBy({required Object name}) => 'zrobił(a) ${name}';

	late final Translations$calendar$tasks$sheet$pl sheet = Translations$calendar$tasks$sheet$pl.internal(_root);

	/// pl: 'na dziś'
	String get dueToday => 'na dziś';

	/// pl: 'na jutro'
	String get dueTomorrow => 'na jutro';

	/// pl: 'do {weekday}'
	String dueWeekday({required Object weekday}) => 'do ${weekday}';

	List<String> get weekdaysUntil => [
		'poniedziałku',
		'wtorku',
		'środy',
		'czwartku',
		'piątku',
		'soboty',
		'niedzieli',
	];
}

// Path: calendar.today
class Translations$calendar$today$pl {
	Translations$calendar$today$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'W kalendarzu'
	String get title => 'W kalendarzu';

	/// pl: 'Tydzień'
	String get week => 'Tydzień';

	/// pl: 'Zadania na dziś'
	String get tasksTitle => 'Zadania na dziś';

	/// pl: '{done} z {all}'
	String tasksCount({required Object done, required Object all}) => '${done} z ${all}';
}

// Path: calendar.medicine
class Translations$calendar$medicine$pl {
	Translations$calendar$medicine$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: '{name}: wykup'
	String purchase({required Object name}) => '${name}: wykup';

	/// pl: '{name}: koniec zlecenia'
	String prescriptionEnds({required Object name}) => '${name}: koniec zlecenia';

	/// pl: 'Apteczka · Dom'
	String get detail => 'Apteczka · Dom';
}

// Path: calendar.google
class Translations$calendar$google$pl {
	Translations$calendar$google$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Google nadpisało Twoją zmianę: {parts}'
	String overwritten({required Object parts}) => 'Google nadpisało Twoją zmianę: ${parts}';

	late final Translations$calendar$google$parts$pl parts = Translations$calendar$google$parts$pl.internal(_root);

	/// pl: 'Kalendarz Google'
	String get title => 'Kalendarz Google';

	/// pl: 'Twoje wydarzenia i wspólny kalendarz „Dom” w obie strony. „Dom” powstaje na koncie osoby, która założyła gospodarstwo, i jest udostępniany drugiej osobie, gdy połączy swoje konto. Terminy z sejfu trafiają do „Domu” jako całodniowe. Każde z Was łączy swoje konto na swoim telefonie.'
	String get hint => 'Twoje wydarzenia i wspólny kalendarz „Dom” w obie strony. „Dom” powstaje na koncie osoby, która założyła gospodarstwo, i jest udostępniany drugiej osobie, gdy połączy swoje konto. Terminy z sejfu trafiają do „Domu” jako całodniowe. Każde z Was łączy swoje konto na swoim telefonie.';

	/// pl: 'Logowanie Google nie jest skonfigurowane w tej wersji apki.'
	String get unavailable => 'Logowanie Google nie jest skonfigurowane w tej wersji apki.';

	/// pl: 'Połącz z Google'
	String get connect => 'Połącz z Google';

	/// pl: 'Połączono: {email}'
	String connected({required Object email}) => 'Połączono: ${email}';

	/// pl: 'Połączono z Google'
	String get connectedNoEmail => 'Połączono z Google';

	/// pl: 'Synchronizuję…'
	String get syncing => 'Synchronizuję…';

	/// pl: 'Ostatnio o {time}'
	String lastSync({required Object time}) => 'Ostatnio o ${time}';

	/// pl: 'Synchronizuj teraz'
	String get syncNow => 'Synchronizuj teraz';

	/// pl: 'Zaloguj ponownie'
	String get reconnect => 'Zaloguj ponownie';

	/// pl: 'Odłącz'
	String get disconnect => 'Odłącz';

	late final Translations$calendar$google$errors$pl errors = Translations$calendar$google$errors$pl.internal(_root);
}

// Path: camera.kinds
class Translations$camera$kinds$pl {
	Translations$camera$kinds$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Paragon'
	String get receipt => 'Paragon';

	/// pl: 'Opakowanie leku'
	String get medicine => 'Opakowanie leku';

	/// pl: 'Dokument z terminem (polisa, przegląd, dowód)'
	String get document => 'Dokument z terminem (polisa, przegląd, dowód)';

	/// pl: 'Przepis'
	String get recipe => 'Przepis';
}

// Path: common.tabs
class Translations$common$tabs$pl {
	Translations$common$tabs$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Dziś'
	String get today => 'Dziś';

	/// pl: 'Zakupy'
	String get shopping => 'Zakupy';

	/// pl: 'Kalendarz'
	String get calendar => 'Kalendarz';

	/// pl: 'Wydatki'
	String get expenses => 'Wydatki';

	/// pl: 'Więcej'
	String get more => 'Więcej';
}

// Path: common.validation
class Translations$common$validation$pl {
	Translations$common$validation$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Uzupełnij to pole'
	String get required => 'Uzupełnij to pole';

	/// pl: 'To nie wygląda na adres e-mail'
	String get email => 'To nie wygląda na adres e-mail';

	/// pl: 'Wpisz liczbę'
	String get number => 'Wpisz liczbę';

	/// pl: 'Wpisz godzinę, np. 18:30'
	String get time => 'Wpisz godzinę, np. 18:30';

	/// pl: 'Wpisz kwotę, np. 12,50'
	String get amount => 'Wpisz kwotę, np. 12,50';

	/// pl: 'Wpisz dzień od 1 do 31'
	String get dayOfMonth => 'Wpisz dzień od 1 do 31';
}

// Path: common.dates
class Translations$common$dates$pl {
	Translations$common$dates$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations
	List<String> get months => [
		'styczeń',
		'luty',
		'marzec',
		'kwiecień',
		'maj',
		'czerwiec',
		'lipiec',
		'sierpień',
		'wrzesień',
		'październik',
		'listopad',
		'grudzień',
	];
	List<String> get monthsOf => [
		'stycznia',
		'lutego',
		'marca',
		'kwietnia',
		'maja',
		'czerwca',
		'lipca',
		'sierpnia',
		'września',
		'października',
		'listopada',
		'grudnia',
	];
	List<String> get weekdaysShort => [
		'pon',
		'wt',
		'śr',
		'czw',
		'pt',
		'sob',
		'nd',
	];
	List<String> get weekdaysLong => [
		'poniedziałek',
		'wtorek',
		'środa',
		'czwartek',
		'piątek',
		'sobota',
		'niedziela',
	];

	/// pl: '{month} {year}'
	String monthYear({required Object month, required Object year}) => '${month} ${year}';

	/// pl: '{day} {month}'
	String dayMonth({required Object day, required Object month}) => '${day} ${month}';

	/// pl: '{day} {month} {year}'
	String dayMonthYear({required Object day, required Object month, required Object year}) => '${day} ${month} ${year}';

	/// pl: 'tydzień {n}'
	String week({required Object n}) => 'tydzień ${n}';

	/// pl: 'dziś'
	String get today => 'dziś';

	/// pl: 'jutro'
	String get tomorrow => 'jutro';

	/// pl: 'wczoraj'
	String get yesterday => 'wczoraj';

	/// pl: 'Wybierz datę'
	String get pickDate => 'Wybierz datę';

	/// pl: 'Poprzedni miesiąc'
	String get previousMonth => 'Poprzedni miesiąc';

	/// pl: 'Następny miesiąc'
	String get nextMonth => 'Następny miesiąc';

	/// pl: 'Bez daty'
	String get noDate => 'Bez daty';

	/// pl: 'Wyczyść'
	String get clear => 'Wyczyść';

	List<String> get onWeekday => [
		'w poniedziałek',
		'we wtorek',
		'w środę',
		'w czwartek',
		'w piątek',
		'w sobotę',
		'w niedzielę',
	];
}

// Path: common.deadlineTypes
class Translations$common$deadlineTypes$pl {
	Translations$common$deadlineTypes$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'OC i AC'
	String get carInsurance => 'OC i AC';

	/// pl: 'Przegląd auta'
	String get carInspection => 'Przegląd auta';

	/// pl: 'Dowód osobisty'
	String get idCard => 'Dowód osobisty';

	/// pl: 'Paszport'
	String get passport => 'Paszport';

	/// pl: 'Prawo jazdy'
	String get drivingLicence => 'Prawo jazdy';

	/// pl: 'Gwarancja'
	String get warranty => 'Gwarancja';

	/// pl: 'Umowa najmu'
	String get lease => 'Umowa najmu';

	/// pl: 'Internet i telefon'
	String get internetPhone => 'Internet i telefon';

	/// pl: 'Badania'
	String get medicalCheck => 'Badania';

	/// pl: 'Abonament'
	String get subscription => 'Abonament';

	/// pl: 'Faktura'
	String get invoice => 'Faktura';

	/// pl: 'Inne'
	String get other => 'Inne';
}

// Path: common.attachments
class Translations$common$attachments$pl {
	Translations$common$attachments$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Załączniki'
	String get title => 'Załączniki';

	/// pl: 'Zdjęcie'
	String get addPhoto => 'Zdjęcie';

	/// pl: 'Plik PDF'
	String get addFile => 'Plik PDF';

	/// pl: 'Usuń załącznik'
	String get remove => 'Usuń załącznik';

	/// pl: 'Plik jest za duży. Limit to 15 MB.'
	String get tooBig => 'Plik jest za duży. Limit to 15 MB.';
}

// Path: common.expenseCategories
class Translations$common$expenseCategories$pl {
	Translations$common$expenseCategories$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Spożywcze'
	String get groceries => 'Spożywcze';

	/// pl: 'Dom'
	String get home => 'Dom';

	/// pl: 'Rachunki'
	String get bills => 'Rachunki';

	/// pl: 'Transport'
	String get transport => 'Transport';

	/// pl: 'Zdrowie'
	String get health => 'Zdrowie';

	/// pl: 'Drogeria'
	String get cosmetics => 'Drogeria';

	/// pl: 'Na mieście'
	String get eatingOut => 'Na mieście';

	/// pl: 'Rozrywka'
	String get entertainment => 'Rozrywka';

	/// pl: 'Ubrania'
	String get clothes => 'Ubrania';

	/// pl: 'Prezenty'
	String get gifts => 'Prezenty';

	/// pl: 'Podróże'
	String get travel => 'Podróże';

	/// pl: 'Inne'
	String get other => 'Inne';
}

// Path: deadlines.groups
class Translations$deadlines$groups$pl {
	Translations$deadlines$groups$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'W ciągu 7 dni'
	String get week => 'W ciągu 7 dni';

	/// pl: 'W najbliższych 2 miesiącach'
	String get soon => 'W najbliższych 2 miesiącach';

	/// pl: 'Później'
	String get later => 'Później';
}

// Path: deadlines.repeat
class Translations$deadlines$repeat$pl {
	Translations$deadlines$repeat$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'jednorazowo'
	String get once => 'jednorazowo';

	/// pl: 'co rok'
	String get yearly => 'co rok';

	/// pl: 'co 2 lata'
	String get everyTwoYears => 'co 2 lata';
}

// Path: deadlines.templates
class Translations$deadlines$templates$pl {
	Translations$deadlines$templates$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Szablony sezonowe'
	String get title => 'Szablony sezonowe';

	/// pl: 'Dodaj jednym ruchem'
	String get hint => 'Dodaj jednym ruchem';

	/// pl: 'szablon sezonowy'
	String get badge => 'szablon sezonowy';

	/// pl: 'Zmiana opon na letnie'
	String get tyresSpring => 'Zmiana opon na letnie';

	/// pl: 'Zmiana opon na zimowe'
	String get tyresAutumn => 'Zmiana opon na zimowe';

	/// pl: 'PIT za {year}'
	String pit({required Object year}) => 'PIT za ${year}';

	/// pl: 'Odpowietrzyć grzejniki'
	String get radiators => 'Odpowietrzyć grzejniki';

	/// pl: 'Przegląd apteczki'
	String get medicineCheck => 'Przegląd apteczki';
}

// Path: deadlines.sheet
class Translations$deadlines$sheet$pl {
	Translations$deadlines$sheet$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Nowy termin'
	String get newTitle => 'Nowy termin';

	/// pl: 'Termin'
	String get editTitle => 'Termin';

	/// pl: 'Rodzaj'
	String get typeLabel => 'Rodzaj';

	/// pl: 'Nazwa'
	String get titleLabel => 'Nazwa';

	/// pl: 'np. OC i AC auta'
	String get titleHint => 'np. OC i AC auta';

	/// pl: 'Data'
	String get dueLabel => 'Data';

	/// pl: 'Czyje'
	String get whoLabel => 'Czyje';

	/// pl: 'Powtarzanie'
	String get repeatLabel => 'Powtarzanie';

	/// pl: 'Notatka'
	String get notesLabel => 'Notatka';

	/// pl: 'np. Skoda, polisa w szufladzie'
	String get notesHint => 'np. Skoda, polisa w szufladzie';
}

// Path: deadlines.reminders
class Translations$deadlines$reminders$pl {
	Translations$deadlines$reminders$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Przypomnienia'
	String get title => 'Przypomnienia';

	/// pl: 'Przypomnienia o terminach'
	String get button => 'Przypomnienia o terminach';

	/// pl: 'Kiedy przypominać o terminach każdego typu. Ustawienie jest wspólne dla Was obojga.'
	String get hint => 'Kiedy przypominać o terminach każdego typu. Ustawienie jest wspólne dla Was obojga.';

	/// pl: 'w dniu'
	String get onTheDay => 'w dniu';

	/// pl: '(one) {{n} dzień przed} (few) {{n} dni przed} (many) {{n} dni przed} (other) {{n} dnia przed}'
	String daysBefore({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} dzień przed',
		few: '${n} dni przed',
		many: '${n} dni przed',
		other: '${n} dnia przed',
	);
}

// Path: deadlines.deletedInGoogle
class Translations$deadlines$deletedInGoogle$pl {
	Translations$deadlines$deletedInGoogle$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: '„{title}” usunięto w kalendarzu Google. Usunąć też z sejfu?'
	String message({required Object title}) => '„${title}” usunięto w kalendarzu Google. Usunąć też z sejfu?';

	/// pl: 'Zostaw i przywróć w Google'
	String get keep => 'Zostaw i przywróć w Google';

	/// pl: 'Usuń z sejfu'
	String get delete => 'Usuń z sejfu';
}

// Path: expenses.personal
class Translations$expenses$personal$pl {
	Translations$expenses$personal$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Osobiste: {name}'
	String title({required Object name}) => 'Osobiste: ${name}';

	/// pl: 'Widać tylko sumę miesiąca'
	String get detail => 'Widać tylko sumę miesiąca';

	/// pl: 'To wydatek osobisty drugiej osoby. Widać tylko sumę miesiąca.'
	String get hidden => 'To wydatek osobisty drugiej osoby. Widać tylko sumę miesiąca.';
}

// Path: expenses.balance
class Translations$expenses$balance$pl {
	Translations$expenses$balance$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Saldo miesiąca'
	String get title => 'Saldo miesiąca';

	/// pl: 'Jesteście rozliczeni'
	String get settled => 'Jesteście rozliczeni';

	/// pl: 'Przelew: {from} → {to}'
	String transfer({required Object from, required Object to}) => 'Przelew: ${from} → ${to}';

	/// pl: 'Ze wspólnego konta {amount}, poza saldem'
	String joint({required Object amount}) => 'Ze wspólnego konta ${amount}, poza saldem';

	/// pl: 'Rozliczenie'
	String get open => 'Rozliczenie';
}

// Path: expenses.due
class Translations$expenses$due$pl {
	Translations$expenses$due$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Stałe opłaty do dodania'
	String get title => 'Stałe opłaty do dodania';

	/// pl: 'kwota zmienna, wpisz faktyczną'
	String get variable => 'kwota zmienna, wpisz faktyczną';

	/// pl: 'Dodaj'
	String get add => 'Dodaj';

	/// pl: 'Dodano: {title}'
	String booked({required Object title}) => 'Dodano: ${title}';

	/// pl: '{title}: faktyczna kwota'
	String amountTitle({required Object title}) => '${title}: faktyczna kwota';
}

// Path: expenses.row
class Translations$expenses$row$pl {
	Translations$expenses$row$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'wspólne konto'
	String get joint => 'wspólne konto';

	/// pl: 'płaci {name}'
	String paidBy({required Object name}) => 'płaci ${name}';

	/// pl: 'wspólne {ratio}'
	String shared({required Object ratio}) => 'wspólne ${ratio}';

	/// pl: 'tylko {name}'
	String only({required Object name}) => 'tylko ${name}';

	/// pl: 'podział {ratio}'
	String custom({required Object ratio}) => 'podział ${ratio}';

	/// pl: '{amount} {currency}'
	String foreign({required Object amount, required Object currency}) => '${amount} ${currency}';

	/// pl: 'po pozycjach'
	String get items => 'po pozycjach';
}

// Path: expenses.edit
class Translations$expenses$edit$pl {
	Translations$expenses$edit$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Nowy wydatek'
	String get newTitle => 'Nowy wydatek';

	/// pl: 'Wydatek'
	String get editTitle => 'Wydatek';

	/// pl: 'Kwota w złotych'
	String get amountLabel => 'Kwota w złotych';

	/// pl: 'np. 86,47'
	String get amountHint => 'np. 86,47';

	/// pl: 'Co'
	String get titleLabel => 'Co';

	/// pl: 'np. zakupy na weekend'
	String get titleHint => 'np. zakupy na weekend';

	/// pl: 'Sklep'
	String get storeLabel => 'Sklep';

	/// pl: 'np. Biedronka'
	String get storeHint => 'np. Biedronka';

	/// pl: 'Data'
	String get dateLabel => 'Data';

	/// pl: 'Kto zapłacił'
	String get payerLabel => 'Kto zapłacił';

	/// pl: 'Wspólne konto'
	String get joint => 'Wspólne konto';

	/// pl: 'Jak dzielimy'
	String get splitLabel => 'Jak dzielimy';

	/// pl: 'Wspólne {ratio}'
	String splitShared({required Object ratio}) => 'Wspólne ${ratio}';

	/// pl: 'Tylko {name}'
	String splitOnly({required Object name}) => 'Tylko ${name}';

	/// pl: 'Inaczej'
	String get splitCustom => 'Inaczej';

	/// pl: '{name}: {percent}%'
	String customShare({required Object name, required Object percent}) => '${name}: ${percent}%';

	/// pl: 'Mniej dla: {name}'
	String less({required Object name}) => 'Mniej dla: ${name}';

	/// pl: 'Więcej dla: {name}'
	String more({required Object name}) => 'Więcej dla: ${name}';

	/// pl: 'Kategoria'
	String get categoryLabel => 'Kategoria';

	/// pl: 'podpowiedź ze sklepu'
	String get suggested => 'podpowiedź ze sklepu';

	/// pl: 'Notatka'
	String get notesLabel => 'Notatka';

	/// pl: '{name}: {amount}'
	String share({required Object name, required Object amount}) => '${name}: ${amount}';

	/// pl: 'Do oddania: {from} → {to}, {amount}'
	String debt({required Object from, required Object to, required Object amount}) => 'Do oddania: ${from} → ${to}, ${amount}';

	/// pl: 'Nikt nikomu nic nie oddaje'
	String get noDebt => 'Nikt nikomu nic nie oddaje';

	/// pl: 'Ze wspólnego konta: liczy się w raportach, nie w saldzie'
	String get jointNote => 'Ze wspólnego konta: liczy się w raportach, nie w saldzie';

	/// pl: 'Taki paragon już jest ({store}, {day}, {amount}). Sprawdźcie, czy nie dodaliście go oboje.'
	String duplicate({required Object store, required Object day, required Object amount}) => 'Taki paragon już jest (${store}, ${day}, ${amount}). Sprawdźcie, czy nie dodaliście go oboje.';

	/// pl: 'Zapisz wydatek'
	String get save => 'Zapisz wydatek';

	/// pl: 'Tego wydatku już nie ma.'
	String get notFound => 'Tego wydatku już nie ma.';

	/// pl: 'Po pozycjach'
	String get splitItems => 'Po pozycjach';
}

// Path: expenses.charges
class Translations$expenses$charges$pl {
	Translations$expenses$charges$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Stałe opłaty'
	String get title => 'Stałe opłaty';

	/// pl: 'Czynsz, media, abonamenty: co miesiąc do dodania jednym tapnięciem'
	String get subtitle => 'Czynsz, media, abonamenty: co miesiąc do dodania jednym tapnięciem';

	/// pl: 'Stałe opłaty'
	String get open => 'Stałe opłaty';

	/// pl: 'Dodaj czynsz, media albo abonamenty. Co miesiąc pojawią się w wydatkach do dodania.'
	String get empty => 'Dodaj czynsz, media albo abonamenty. Co miesiąc pojawią się w wydatkach do dodania.';

	/// pl: 'Dodaj opłatę'
	String get add => 'Dodaj opłatę';

	/// pl: 'co miesiąc, {day}. dnia'
	String every({required Object day}) => 'co miesiąc, ${day}. dnia';

	/// pl: 'kwota zmienna'
	String get variable => 'kwota zmienna';

	/// pl: 'wstrzymana'
	String get paused => 'wstrzymana';

	late final Translations$expenses$charges$sheet$pl sheet = Translations$expenses$charges$sheet$pl.internal(_root);
}

// Path: expenses.ratios
class Translations$expenses$ratios$pl {
	Translations$expenses$ratios$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Proporcje'
	String get open => 'Proporcje';

	/// pl: 'Proporcje'
	String get title => 'Proporcje';

	/// pl: 'Jak dzielicie wspólne wydatki'
	String get subtitle => 'Jak dzielicie wspólne wydatki';

	/// pl: 'Proporcja domu'
	String get householdTitle => 'Proporcja domu';

	/// pl: 'Dotyczy nowych wydatków. Zapisane zostają podzielone tak jak były.'
	String get newOnly => 'Dotyczy nowych wydatków. Zapisane zostają podzielone tak jak były.';

	/// pl: 'Wyjątki dla kategorii'
	String get categoriesTitle => 'Wyjątki dla kategorii';

	/// pl: 'Np. czynsz po połowie, a jedzenie według proporcji domu.'
	String get categoriesHint => 'Np. czynsz po połowie, a jedzenie według proporcji domu.';

	/// pl: 'wyjątek'
	String get exception => 'wyjątek';

	/// pl: 'jak w domu'
	String get likeHouseholdShort => 'jak w domu';

	/// pl: 'Jak w domu ({ratio})'
	String likeHousehold({required Object ratio}) => 'Jak w domu (${ratio})';

	/// pl: 'Inna proporcja'
	String get ownRatio => 'Inna proporcja';

	/// pl: 'Zapisano: {category}'
	String categorySaved({required Object category}) => 'Zapisano: ${category}';

	/// pl: 'Schematy'
	String get schemesTitle => 'Schematy';

	/// pl: 'Zapisz schemat w wydatku, np. Rossmann: tylko Ola, kosmetyki. Przy tym sklepie wypełni się sam.'
	String get schemesEmpty => 'Zapisz schemat w wydatku, np. Rossmann: tylko Ola, kosmetyki. Przy tym sklepie wypełni się sam.';

	/// pl: 'Nazwa schematu'
	String get schemeNameLabel => 'Nazwa schematu';

	/// pl: 'np. Rossmann: kosmetyki osobno'
	String get schemeNameHint => 'np. Rossmann: kosmetyki osobno';

	/// pl: 'Zapisz jako schemat'
	String get saveScheme => 'Zapisz jako schemat';

	/// pl: 'Zapisano schemat {name}'
	String schemeSaved({required Object name}) => 'Zapisano schemat ${name}';

	/// pl: 'schemat: {name}'
	String schemeApplied({required Object name}) => 'schemat: ${name}';

	/// pl: 'wspólne według proporcji'
	String get byHousehold => 'wspólne według proporcji';
}

// Path: expenses.lines
class Translations$expenses$lines$pl {
	Translations$expenses$lines$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Nowa pozycja'
	String get newTitle => 'Nowa pozycja';

	/// pl: 'Dopisz tylko to, co dzielicie inaczej. Reszta paragonu idzie wspólnie.'
	String get hint => 'Dopisz tylko to, co dzielicie inaczej. Reszta paragonu idzie wspólnie.';

	/// pl: 'Pozycja'
	String get nameLabel => 'Pozycja';

	/// pl: 'np. krem do twarzy'
	String get nameHint => 'np. krem do twarzy';

	/// pl: 'Cena'
	String get priceLabel => 'Cena';

	/// pl: 'Rabat'
	String get discountLabel => 'Rabat';

	/// pl: '−{amount}'
	String discount({required Object amount}) => '−${amount}';

	/// pl: 'Wspólne'
	String get shared => 'Wspólne';

	/// pl: 'Reszta paragonu {amount}, wspólnie {ratio}'
	String rest({required Object amount, required Object ratio}) => 'Reszta paragonu ${amount}, wspólnie ${ratio}';

	/// pl: 'Pozycje są o {amount} wyższe niż kwota paragonu'
	String tooMuch({required Object amount}) => 'Pozycje są o ${amount} wyższe niż kwota paragonu';

	/// pl: 'Dodaj pozycję'
	String get add => 'Dodaj pozycję';
}

// Path: expenses.scan
class Translations$expenses$scan$pl {
	Translations$expenses$scan$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Zeskanuj paragon'
	String get button => 'Zeskanuj paragon';

	/// pl: 'Odczytano paragon. Sprawdź kwotę, sklep i datę przed zapisaniem.'
	String get check => 'Odczytano paragon. Sprawdź kwotę, sklep i datę przed zapisaniem.';

	/// pl: 'Nie udało się odczytać paragonu. Wpisz dane ręcznie.'
	String get nothing => 'Nie udało się odczytać paragonu. Wpisz dane ręcznie.';
}

// Path: expenses.currency
class Translations$expenses$currency$pl {
	Translations$expenses$currency$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Waluta'
	String get title => 'Waluta';

	/// pl: '= {amount} po kursie NBP {rate} z {day}'
	String converted({required Object amount, required Object rate, required Object day}) => '= ${amount} po kursie NBP ${rate} z ${day}';

	/// pl: 'Pobieram kurs NBP…'
	String get loading => 'Pobieram kurs NBP…';

	/// pl: 'Brak kursu NBP. Połącz się z internetem, żeby zapisać.'
	String get offline => 'Brak kursu NBP. Połącz się z internetem, żeby zapisać.';
}

// Path: expenses.inbox
class Translations$expenses$inbox$pl {
	Translations$expenses$inbox$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Zapłata: {name}'
	String paymentTitle({required Object name}) => 'Zapłata: ${name}';
}

// Path: inbox.kinds
class Translations$inbox$kinds$pl {
	Translations$inbox$kinds$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Faktura'
	String get invoice => 'Faktura';

	/// pl: 'Paragon'
	String get receipt => 'Paragon';

	/// pl: 'Dokument'
	String get document => 'Dokument';

	/// pl: 'Wiadomość'
	String get unknown => 'Wiadomość';
}

// Path: inbox.trusted
class Translations$inbox$trusted$pl {
	Translations$inbox$trusted$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Zaufani nadawcy'
	String get title => 'Zaufani nadawcy';

	/// pl: 'Poza Wami. Wpisz adres (faktury@dostawca.pl) albo całą domenę (@pge.pl).'
	String get hint => 'Poza Wami. Wpisz adres (faktury@dostawca.pl) albo całą domenę (@pge.pl).';

	/// pl: 'Dodaj'
	String get add => 'Dodaj';

	/// pl: 'adres lub @domena'
	String get placeholder => 'adres lub @domena';

	/// pl: 'Usuń {sender}'
	String remove({required Object sender}) => 'Usuń ${sender}';

	/// pl: 'To nie wygląda na adres ani domenę.'
	String get invalid => 'To nie wygląda na adres ani domenę.';

	/// pl: 'Nie udało się zapisać. Potrzebny jest internet.'
	String get failed => 'Nie udało się zapisać. Potrzebny jest internet.';

	/// pl: 'Na razie tylko Wasze adresy.'
	String get none => 'Na razie tylko Wasze adresy.';
}

// Path: medicine.tabs
class Translations$medicine$tabs$pl {
	Translations$medicine$tabs$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Cukrzyca'
	String get diabetes => 'Cukrzyca';

	/// pl: 'Pozostałe leki · {n}'
	String medicines({required Object n}) => 'Pozostałe leki · ${n}';
}

// Path: medicine.next
class Translations$medicine$next$pl {
	Translations$medicine$next$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Następny wykup'
	String get title => 'Następny wykup';

	/// pl: '{name}, {day}.'
	String detail({required Object name, required Object day}) => '${name}, ${day}.';

	/// pl: '{name}, {day}. Można iść do apteki już od {earliest}.'
	String detailEarliest({required Object name, required Object day, required Object earliest}) => '${name}, ${day}. Można iść do apteki już od ${earliest}.';

	/// pl: 'Zapisz wykup'
	String get record => 'Zapisz wykup';

	/// pl: 'Historia dla lekarza'
	String get history => 'Historia dla lekarza';

	/// pl: 'Brak zaplanowanego wykupu'
	String get noneTitle => 'Brak zaplanowanego wykupu';

	/// pl: 'Zapisz wykup, a apka wyliczy, kiedy iść po następny.'
	String get noneHint => 'Zapisz wykup, a apka wyliczy, kiedy iść po następny.';
}

// Path: medicine.prescription
class Translations$medicine$prescription$pl {
	Translations$medicine$prescription$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: '{name}: zlecenie kończy się {when}'
	String ending({required Object name, required Object when}) => '${name}: zlecenie kończy się ${when}';

	/// pl: '{name}: zlecenie już się skończyło'
	String ended({required Object name}) => '${name}: zlecenie już się skończyło';

	/// pl: 'Umów wizytę po nowe przed {day}'
	String hint({required Object day}) => 'Umów wizytę po nowe przed ${day}';

	/// pl: 'Umów wizytę po nowe'
	String get hintEnded => 'Umów wizytę po nowe';
}

// Path: medicine.supplies
class Translations$medicine$supplies$pl {
	Translations$medicine$supplies$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Zapasy'
	String get title => 'Zapasy';

	/// pl: 'Dodaj insulinę, sensory, paski albo igły. Apka przypilnuje zleceń, wykupów i ważności partii.'
	String get empty => 'Dodaj insulinę, sensory, paski albo igły. Apka przypilnuje zleceń, wykupów i ważności partii.';

	/// pl: 'partia do {date}'
	String batch({required Object date}) => 'partia do ${date}';

	/// pl: 'wykup {when}'
	String nextPurchase({required Object when}) => 'wykup ${when}';

	late final Translations$medicine$supplies$presets$pl presets = Translations$medicine$supplies$presets$pl.internal(_root);

	/// pl: '(one) {{n} w zapasie} (few) {{n} w zapasie} (many) {{n} w zapasie} (other) {{n} w zapasie}'
	String stock({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} w zapasie',
		few: '${n} w zapasie',
		many: '${n} w zapasie',
		other: '${n} w zapasie',
	);

	/// pl: 'wymiana {when}'
	String change({required Object when}) => 'wymiana ${when}';

	/// pl: 'wymiana po terminie'
	String get changeOverdue => 'wymiana po terminie';

	/// pl: '(one) {Skończy się {n} dzień przed wykupem} (few) {Skończy się {n} dni przed wykupem} (many) {Skończy się {n} dni przed wykupem} (other) {Skończy się {n} dnia przed wykupem}'
	String short({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: 'Skończy się ${n} dzień przed wykupem',
		few: 'Skończy się ${n} dni przed wykupem',
		many: 'Skończy się ${n} dni przed wykupem',
		other: 'Skończy się ${n} dnia przed wykupem',
	);

	/// pl: 'za mało'
	String get tooFew => 'za mało';

	/// pl: 'Otwarte nowe'
	String get used => 'Otwarte nowe';

	/// pl: '{name}: zapisano nową sztukę'
	String usedSaved({required Object name}) => '${name}: zapisano nową sztukę';
}

// Path: medicine.medicines
class Translations$medicine$medicines$pl {
	Translations$medicine$medicines$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Szukaj po nazwie, substancji, notatce'
	String get searchHint => 'Szukaj po nazwie, substancji, notatce';

	/// pl: 'Apteczka jest pusta. Dodaj leki z datą ważności, a apka przypomni, zanim się przeterminują.'
	String get empty => 'Apteczka jest pusta. Dodaj leki z datą ważności, a apka przypomni, zanim się przeterminują.';

	/// pl: 'Nic nie pasuje do wyszukiwania.'
	String get noResults => 'Nic nie pasuje do wyszukiwania.';

	/// pl: 'Przeterminowane'
	String get expiredTitle => 'Przeterminowane';

	/// pl: 'Przeterminowane leki oddaje się do pojemnika w aptece.'
	String get expiredHint => 'Przeterminowane leki oddaje się do pojemnika w aptece.';

	/// pl: 'Leki'
	String get validTitle => 'Leki';

	/// pl: 'ważny do {date}'
	String expiresOn({required Object date}) => 'ważny do ${date}';

	/// pl: 'przeterminowany'
	String get expired => 'przeterminowany';

	/// pl: 'Kończy się'
	String get runningOut => 'Kończy się';

	/// pl: '{name} na liście zakupów'
	String addedToList({required Object name}) => '${name} na liście zakupów';
}

// Path: medicine.sheet
class Translations$medicine$sheet$pl {
	Translations$medicine$sheet$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Nowy lek'
	String get newMedicine => 'Nowy lek';

	/// pl: 'Nowy sprzęt cukrzycowy'
	String get newSupply => 'Nowy sprzęt cukrzycowy';

	/// pl: 'Edycja'
	String get editTitle => 'Edycja';

	/// pl: 'Dział'
	String get kindLabel => 'Dział';

	/// pl: 'Nazwa'
	String get nameLabel => 'Nazwa';

	/// pl: 'tak jak na opakowaniu'
	String get nameHint => 'tak jak na opakowaniu';

	/// pl: 'Substancja czynna'
	String get substanceLabel => 'Substancja czynna';

	/// pl: 'np. paracetamol'
	String get substanceHint => 'np. paracetamol';

	/// pl: 'Postać i moc'
	String get strengthLabel => 'Postać i moc';

	/// pl: 'np. tabletki 500 mg'
	String get strengthHint => 'np. tabletki 500 mg';

	/// pl: 'Ilość'
	String get quantityLabel => 'Ilość';

	/// pl: 'np. 2 opakowania'
	String get quantityHint => 'np. 2 opakowania';

	/// pl: 'Miejsce'
	String get locationLabel => 'Miejsce';

	/// pl: 'np. lodówka, szafka w łazience'
	String get locationHint => 'np. lodówka, szafka w łazience';

	/// pl: 'Dla kogo'
	String get whoLabel => 'Dla kogo';

	/// pl: 'Na co, notatka'
	String get notesLabel => 'Na co, notatka';

	/// pl: 'np. na gorączkę'
	String get notesHint => 'np. na gorączkę';

	/// pl: 'Ważny do'
	String get expiresLabel => 'Ważny do';

	/// pl: 'Partia ważna do'
	String get batchLabel => 'Partia ważna do';

	/// pl: 'Recepta albo zlecenie ważne do'
	String get prescriptionLabel => 'Recepta albo zlecenie ważne do';

	/// pl: 'Kolejny wykup najwcześniej od'
	String get earliestLabel => 'Kolejny wykup najwcześniej od';

	/// pl: 'Apka nie podpowiada dawkowania. Zawsze według zaleceń lekarza i ulotki.'
	String get noDosage => 'Apka nie podpowiada dawkowania. Zawsze według zaleceń lekarza i ulotki.';

	/// pl: 'W zapasie'
	String get stockLabel => 'W zapasie';

	/// pl: 'np. 4'
	String get stockHint => 'np. 4';

	/// pl: 'Jedna sztuka na dni'
	String get wearDaysLabel => 'Jedna sztuka na dni';

	/// pl: 'np. 14 dla sensora'
	String get wearDaysHint => 'np. 14 dla sensora';

	/// pl: 'Wpisz liczbę sztuk albo dni'
	String get countError => 'Wpisz liczbę sztuk albo dni';

	/// pl: 'Zeskanuj opakowanie'
	String get scan => 'Zeskanuj opakowanie';

	/// pl: 'Odczytano opakowanie. Sprawdź nazwę i datę ważności.'
	String get scanCheck => 'Odczytano opakowanie. Sprawdź nazwę i datę ważności.';

	/// pl: 'Nie udało się odczytać opakowania. Wpisz dane ręcznie.'
	String get scanNothing => 'Nie udało się odczytać opakowania. Wpisz dane ręcznie.';
}

// Path: medicine.purchase
class Translations$medicine$purchase$pl {
	Translations$medicine$purchase$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Zapisz wykup'
	String get title => 'Zapisz wykup';

	/// pl: 'Co'
	String get itemLabel => 'Co';

	/// pl: 'Kiedy'
	String get dateLabel => 'Kiedy';

	/// pl: 'Na jak długo wystarczy'
	String get coverageLabel => 'Na jak długo wystarczy';

	/// pl: '(one) {{n} miesiąc} (few) {{n} miesiące} (many) {{n} miesięcy} (other) {{n} miesiąca}'
	String months({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} miesiąc',
		few: '${n} miesiące',
		many: '${n} miesięcy',
		other: '${n} miesiąca',
	);

	/// pl: 'Ile kupione'
	String get quantityLabel => 'Ile kupione';

	/// pl: 'np. 3 opakowania'
	String get quantityHint => 'np. 3 opakowania';

	/// pl: 'Zapisano wykup, następny {day}'
	String saved({required Object day}) => 'Zapisano wykup, następny ${day}';

	/// pl: 'Najpierw dodaj sprzęt cukrzycowy.'
	String get noSupplies => 'Najpierw dodaj sprzęt cukrzycowy.';

	/// pl: 'Ile sztuk do zapasu'
	String get unitsLabel => 'Ile sztuk do zapasu';

	/// pl: 'np. 6 sensorów'
	String get unitsHint => 'np. 6 sensorów';
}

// Path: medicine.history
class Translations$medicine$history$pl {
	Translations$medicine$history$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Historia wykupów i zużycia'
	String get title => 'Historia wykupów i zużycia';

	/// pl: 'Jeszcze nie ma wykupów ani zużycia.'
	String get empty => 'Jeszcze nie ma wykupów ani zużycia.';

	/// pl: '(one) {na {n} dzień} (few) {na {n} dni} (many) {na {n} dni} (other) {na {n} dnia}'
	String coverage({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: 'na ${n} dzień',
		few: 'na ${n} dni',
		many: 'na ${n} dni',
		other: 'na ${n} dnia',
	);

	/// pl: 'otwarte nowe'
	String get used => 'otwarte nowe';
}

// Path: medicine.review
class Translations$medicine$review$pl {
	Translations$medicine$review$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Przegląd apteczki'
	String get button => 'Przegląd apteczki';

	/// pl: 'Przegląd apteczki'
	String get title => 'Przegląd apteczki';

	/// pl: 'Przejrzyj każdy lek. Przeterminowane oddaje się do pojemnika w aptece.'
	String get hint => 'Przejrzyj każdy lek. Przeterminowane oddaje się do pojemnika w aptece.';

	/// pl: 'Przejrzane: {done} z {all}'
	String progress({required Object done, required Object all}) => 'Przejrzane: ${done} z ${all}';

	/// pl: 'Zostaje'
	String get keep => 'Zostaje';

	/// pl: 'Wyrzucony'
	String get discard => 'Wyrzucony';
}

// Path: more.modules
class Translations$more$modules$pl {
	Translations$more$modules$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Przepisy'
	String get recipes => 'Przepisy';

	/// pl: 'Apteczka'
	String get medicine => 'Apteczka';

	/// pl: 'Sejf terminów'
	String get deadlines => 'Sejf terminów';

	/// pl: 'Stałe opłaty'
	String get charges => 'Stałe opłaty';

	/// pl: 'Raport miesiąca'
	String get report => 'Raport miesiąca';

	/// pl: 'Do przejrzenia'
	String get inbox => 'Do przejrzenia';

	/// pl: 'Ustawienia'
	String get settings => 'Ustawienia';
}

// Path: onboarding.household
class Translations$onboarding$household$pl {
	Translations$onboarding$household$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Wasz wspólny dom w jednej apce'
	String get title => 'Wasz wspólny dom w jednej apce';

	/// pl: 'Przepisy, zakupy, apteczka, terminy i rozliczenia. Działa też bez zasięgu.'
	String get subtitle => 'Przepisy, zakupy, apteczka, terminy i rozliczenia. Działa też bez zasięgu.';

	/// pl: 'Jak nazwiecie gospodarstwo?'
	String get nameLabel => 'Jak nazwiecie gospodarstwo?';

	/// pl: 'Dom na Krzykach'
	String get nameHint => 'Dom na Krzykach';

	/// pl: 'Załóż gospodarstwo'
	String get create => 'Załóż gospodarstwo';

	/// pl: 'Mam kod zaproszenia'
	String get haveCode => 'Mam kod zaproszenia';
}

// Path: onboarding.join
class Translations$onboarding$join$pl {
	Translations$onboarding$join$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Dołącz do gospodarstwa'
	String get title => 'Dołącz do gospodarstwa';

	/// pl: 'Wpisz kod, który dostałeś od drugiej osoby.'
	String get subtitle => 'Wpisz kod, który dostałeś od drugiej osoby.';

	/// pl: 'Kod zaproszenia'
	String get codeLabel => 'Kod zaproszenia';

	/// pl: 'K7Q2PX'
	String get codeHint => 'K7Q2PX';

	/// pl: 'Dołącz'
	String get join => 'Dołącz';

	/// pl: 'Załóż nowe gospodarstwo'
	String get back => 'Załóż nowe gospodarstwo';
}

// Path: onboarding.invite
class Translations$onboarding$invite$pl {
	Translations$onboarding$invite$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Zaproś drugą osobę'
	String get title => 'Zaproś drugą osobę';

	/// pl: 'Wyślij jej ten kod. Po zalogowaniu wybierze „Mam kod zaproszenia”.'
	String get subtitle => 'Wyślij jej ten kod. Po zalogowaniu wybierze „Mam kod zaproszenia”.';

	/// pl: 'Kod zaproszenia'
	String get codeLabel => 'Kod zaproszenia';

	/// pl: 'Kopiuj kod'
	String get copy => 'Kopiuj kod';

	/// pl: 'Spróbuj jeszcze raz'
	String get retry => 'Spróbuj jeszcze raz';

	/// pl: 'Kod działa przez 7 dni. Nowy wygenerujesz w ustawieniach.'
	String get validity => 'Kod działa przez 7 dni. Nowy wygenerujesz w ustawieniach.';
}

// Path: onboarding.calendars
class Translations$onboarding$calendars$pl {
	Translations$onboarding$calendars$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Kalendarze'
	String get title => 'Kalendarze';

	/// pl: 'Wasze kalendarze Google i wspólny kalendarz „Dom”.'
	String get subtitle => 'Wasze kalendarze Google i wspólny kalendarz „Dom”.';

	/// pl: 'Połączenie z Google podłączysz w ustawieniach. Do tego czasu wydarzenia i terminy zapisują się w Domowniku.'
	String get later => 'Połączenie z Google podłączysz w ustawieniach. Do tego czasu wydarzenia i terminy zapisują się w Domowniku.';
}

// Path: onboarding.cookidoo
class Translations$onboarding$cookidoo$pl {
	Translations$onboarding$cookidoo$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Cookidoo'
	String get title => 'Cookidoo';

	/// pl: 'Składniki z Cookidoo same trafią na listę zakupów.'
	String get subtitle => 'Składniki z Cookidoo same trafią na listę zakupów.';

	/// pl: 'Konto Cookidoo podasz w ustawieniach, jedno na gospodarstwo. Lista zakupów działa bez niego.'
	String get later => 'Konto Cookidoo podasz w ustawieniach, jedno na gospodarstwo. Lista zakupów działa bez niego.';
}

// Path: onboarding.ratio
class Translations$onboarding$ratio$pl {
	Translations$onboarding$ratio$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Jak dzielicie wspólne wydatki?'
	String get title => 'Jak dzielicie wspólne wydatki?';

	/// pl: 'Pierwsza liczba to Twój udział. Zmienisz to później od wybranego miesiąca.'
	String get subtitle => 'Pierwsza liczba to Twój udział. Zmienisz to później od wybranego miesiąca.';

	/// pl: 'Wyjątki dla kategorii i pojedynczych wydatków ustawisz przy wydatkach.'
	String get hint => 'Wyjątki dla kategorii i pojedynczych wydatków ustawisz przy wydatkach.';
}

// Path: recipes.edit
class Translations$recipes$edit$pl {
	Translations$recipes$edit$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Nowy przepis'
	String get newTitle => 'Nowy przepis';

	/// pl: 'Edytuj przepis'
	String get editTitle => 'Edytuj przepis';

	/// pl: 'Nazwa'
	String get titleLabel => 'Nazwa';

	/// pl: 'np. Żurek z jajkiem'
	String get titleHint => 'np. Żurek z jajkiem';

	/// pl: 'Porcje'
	String get servingsLabel => 'Porcje';

	/// pl: 'Czas (min)'
	String get minutesLabel => 'Czas (min)';

	/// pl: 'Źródło'
	String get sourceLabel => 'Źródło';

	/// pl: 'np. od mamy, Kwestia Smaku'
	String get sourceHint => 'np. od mamy, Kwestia Smaku';

	/// pl: 'Link'
	String get sourceUrlLabel => 'Link';

	/// pl: 'Tagi'
	String get tagsLabel => 'Tagi';

	/// pl: 'obiad, szybkie, Thermomix'
	String get tagsHint => 'obiad, szybkie, Thermomix';

	/// pl: 'Składniki, każdy w osobnej linii'
	String get ingredientsLabel => 'Składniki, każdy w osobnej linii';

	/// pl: '300 g białej kiełbasy 2 szt. cebuli Sos: 1 łyżka miodu'
	String get ingredientsHint => '300 g białej kiełbasy\n2 szt. cebuli\nSos:\n1 łyżka miodu';

	/// pl: 'Kroki, każdy w osobnej linii'
	String get stepsLabel => 'Kroki, każdy w osobnej linii';

	/// pl: 'Cebulę podsmaż na maśle. Zalej wodą i gotuj 20 minut.'
	String get stepsHint => 'Cebulę podsmaż na maśle.\nZalej wodą i gotuj 20 minut.';

	/// pl: 'Notatka'
	String get notesLabel => 'Notatka';

	/// pl: 'np. dać mniej soli'
	String get notesHint => 'np. dać mniej soli';

	/// pl: 'Usuń przepis'
	String get deleteRecipe => 'Usuń przepis';

	late final Translations$recipes$edit$import$pl import = Translations$recipes$edit$import$pl.internal(_root);

	/// pl: 'Przepis ze zdjęcia'
	String get photo => 'Przepis ze zdjęcia';
}

// Path: recipes.cooking
class Translations$recipes$cooking$pl {
	Translations$recipes$cooking$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Krok {current} z {total}'
	String stepOf({required Object current, required Object total}) => 'Krok ${current} z ${total}';

	/// pl: 'Dalej'
	String get next => 'Dalej';

	/// pl: 'Wstecz'
	String get previous => 'Wstecz';

	/// pl: 'Start minutnika'
	String get startTimer => 'Start minutnika';

	/// pl: 'Zatrzymaj'
	String get stopTimer => 'Zatrzymaj';

	/// pl: 'Czas minął'
	String get timerDone => 'Czas minął';

	/// pl: 'Gotowe, oceń danie'
	String get finish => 'Gotowe, oceń danie';

	/// pl: 'Jak wyszło?'
	String get rateTitle => 'Jak wyszło?';

	/// pl: '(one) {{n} gwiazdka} (few) {{n} gwiazdki} (many) {{n} gwiazdek} (other) {{n} gwiazdki}'
	String rateStar({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} gwiazdka',
		few: '${n} gwiazdki',
		many: '${n} gwiazdek',
		other: '${n} gwiazdki',
	);

	/// pl: 'Zapisz, że gotowaliśmy'
	String get saveCooked => 'Zapisz, że gotowaliśmy';
}

// Path: reminders.actions
class Translations$reminders$actions$pl {
	Translations$reminders$actions$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Załatwione'
	String get done => 'Załatwione';

	/// pl: 'Przypomnij jutro'
	String get snooze => 'Przypomnij jutro';
}

// Path: reminders.suggestion
class Translations$reminders$suggestion$pl {
	Translations$reminders$suggestion$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: '{name} prosi o odhaczenie zadania'
	String complete({required Object name}) => '${name} prosi o odhaczenie zadania';

	/// pl: '{name} prosi o usunięcie zadania'
	String delete({required Object name}) => '${name} prosi o usunięcie zadania';

	/// pl: '{name} prosi o przeniesienie zadania na wspólną listę'
	String moveToShared({required Object name}) => '${name} prosi o przeniesienie zadania na wspólną listę';
}

// Path: reports.split
class Translations$reports$split$pl {
	Translations$reports$split$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Wspólne i osobiste'
	String get title => 'Wspólne i osobiste';

	/// pl: 'Wspólne'
	String get shared => 'Wspólne';

	/// pl: 'Ze wspólnego konta'
	String get joint => 'Ze wspólnego konta';

	/// pl: 'Osobiste: {name}'
	String personal({required Object name}) => 'Osobiste: ${name}';
}

// Path: reports.changes
class Translations$reports$changes$pl {
	Translations$reports$changes$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Co się zmieniło'
	String get title => 'Co się zmieniło';

	/// pl: 'Więcej: {category} (+{amount})'
	String up({required Object category, required Object amount}) => 'Więcej: ${category} (+${amount})';

	/// pl: 'Mniej: {category} (−{amount})'
	String down({required Object category, required Object amount}) => 'Mniej: ${category} (−${amount})';

	/// pl: 'Bez większych zmian.'
	String get none => 'Bez większych zmian.';
}

// Path: reports.settlement
class Translations$reports$settlement$pl {
	Translations$reports$settlement$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Rozliczenie'
	String get title => 'Rozliczenie';

	/// pl: 'Jesteście rozliczeni'
	String get settled => 'Jesteście rozliczeni';

	/// pl: '{from} → {to}: {amount}'
	String transfer({required Object from, required Object to, required Object amount}) => '${from} → ${to}: ${amount}';

	/// pl: 'Miesiąc jeszcze otwarty'
	String get open => 'Miesiąc jeszcze otwarty';

	/// pl: 'Zamknięte'
	String get closed => 'Zamknięte';

	/// pl: 'Przelew zrobiony'
	String get transferred => 'Przelew zrobiony';

	/// pl: 'Przelew jeszcze nie'
	String get notTransferred => 'Przelew jeszcze nie';

	/// pl: 'Otwórz rozliczenie'
	String get openButton => 'Otwórz rozliczenie';
}

// Path: reports.home
class Translations$reports$home$pl {
	Translations$reports$home$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Z domu'
	String get title => 'Z domu';

	/// pl: '(zero) {Żaden termin nie został załatwiony} (one) {Załatwiony {n} termin} (few) {Załatwione {n} terminy} (many) {Załatwionych {n} terminów} (other) {Załatwione {n} terminu}'
	String deadlines({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		zero: 'Żaden termin nie został załatwiony',
		one: 'Załatwiony ${n} termin',
		few: 'Załatwione ${n} terminy',
		many: 'Załatwionych ${n} terminów',
		other: 'Załatwione ${n} terminu',
	);

	/// pl: '(zero) {Żadnemu lekowi nie kończy się ważność} (one) {{n} lekowi kończy się ważność} (few) {{n} lekom kończy się ważność} (many) {{n} lekom kończy się ważność} (other) {{n} leku kończy się ważność}'
	String medicines({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		zero: 'Żadnemu lekowi nie kończy się ważność',
		one: '${n} lekowi kończy się ważność',
		few: '${n} lekom kończy się ważność',
		many: '${n} lekom kończy się ważność',
		other: '${n} leku kończy się ważność',
	);

	/// pl: '(one) {Najczęściej gotowane: {name} ({n} raz)} (few) {Najczęściej gotowane: {name} ({n} razy)} (many) {Najczęściej gotowane: {name} ({n} razy)} (other) {Najczęściej gotowane: {name} ({n} razy)}'
	String recipe({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: 'Najczęściej gotowane: ${name} (${n} raz)',
		few: 'Najczęściej gotowane: ${name} (${n} razy)',
		many: 'Najczęściej gotowane: ${name} (${n} razy)',
		other: 'Najczęściej gotowane: ${name} (${n} razy)',
	);
}

// Path: search.kinds
class Translations$search$kinds$pl {
	Translations$search$kinds$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Przepisy'
	String get recipes => 'Przepisy';

	/// pl: 'Apteczka'
	String get medicines => 'Apteczka';

	/// pl: 'Terminy'
	String get deadlines => 'Terminy';

	/// pl: 'Zadania'
	String get tasks => 'Zadania';

	/// pl: 'Wydatki'
	String get expenses => 'Wydatki';
}

// Path: settings.appearance
class Translations$settings$appearance$pl {
	Translations$settings$appearance$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Wygląd'
	String get title => 'Wygląd';

	/// pl: 'Jak system'
	String get themeSystem => 'Jak system';

	/// pl: 'Jasny'
	String get themeLight => 'Jasny';

	/// pl: 'Ciemny'
	String get themeDark => 'Ciemny';
}

// Path: settings.language
class Translations$settings$language$pl {
	Translations$settings$language$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Język'
	String get title => 'Język';

	/// pl: 'Jak telefon'
	String get device => 'Jak telefon';

	/// pl: 'Polski'
	String get pl => 'Polski';

	/// pl: 'English'
	String get en => 'English';
}

// Path: settings.household
class Translations$settings$household$pl {
	Translations$settings$household$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Gospodarstwo'
	String get title => 'Gospodarstwo';

	/// pl: 'Nowy kod zaproszenia'
	String get newInvite => 'Nowy kod zaproszenia';

	/// pl: 'Do kodu potrzebny jest internet.'
	String get inviteError => 'Do kodu potrzebny jest internet.';

	/// pl: 'Druga osoba jeszcze nie dołączyła.'
	String get waitingForPartner => 'Druga osoba jeszcze nie dołączyła.';

	/// pl: 'Podział wspólnych wydatków'
	String get ratio => 'Podział wspólnych wydatków';

	/// pl: 'Zmień'
	String get changeRatio => 'Zmień';
}

// Path: settings.board
class Translations$settings$board$pl {
	Translations$settings$board$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Tryb tablicy'
	String get title => 'Tryb tablicy';

	/// pl: 'Ekran Dziś na całym ekranie, np. na tablecie w przedpokoju. Ekran nie gaśnie.'
	String get hint => 'Ekran Dziś na całym ekranie, np. na tablecie w przedpokoju. Ekran nie gaśnie.';

	/// pl: 'Włącz tryb tablicy'
	String get open => 'Włącz tryb tablicy';
}

// Path: settings.export
class Translations$settings$export$pl {
	Translations$settings$export$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Eksport danych'
	String get title => 'Eksport danych';

	/// pl: 'Wszystko w jednym pliku ZIP: dane w JSON oraz zdjęcia i PDF-y. Wydatki osobiste drugiej osoby zostają poza eksportem.'
	String get hint => 'Wszystko w jednym pliku ZIP: dane w JSON oraz zdjęcia i PDF-y. Wydatki osobiste drugiej osoby zostają poza eksportem.';

	/// pl: 'Eksportuj wszystko'
	String get button => 'Eksportuj wszystko';

	/// pl: 'Pakuję pliki: {done} z {total}'
	String working({required Object done, required Object total}) => 'Pakuję pliki: ${done} z ${total}';

	/// pl: 'Nie udało się przygotować eksportu.'
	String get failed => 'Nie udało się przygotować eksportu.';

	/// pl: 'domownik-{date}.zip'
	String fileName({required Object date}) => 'domownik-${date}.zip';

	/// pl: 'Eksport Domownika. data/*.json - każda tabela jako lista rekordów JSON (kwoty w groszach, daty w UTC). files/ - zdjęcia i PDF-y, w ścieżkach z pola storagePath w data/attachments.json. manifest.json - data eksportu, liczba rekordów i plików, pliki, których nie udało się pobrać. '
	String get readme => 'Eksport Domownika.\n\ndata/*.json - każda tabela jako lista rekordów JSON (kwoty w groszach, daty w UTC).\nfiles/ - zdjęcia i PDF-y, w ścieżkach z pola storagePath w data/attachments.json.\nmanifest.json - data eksportu, liczba rekordów i plików, pliki, których nie udało się pobrać.\n';
}

// Path: settlement.steps
class Translations$settlement$steps$pl {
	Translations$settlement$steps$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Krok po kroku'
	String get title => 'Krok po kroku';

	/// pl: 'Zapłacone wspólne'
	String get paid => 'Zapłacone wspólne';

	/// pl: 'Udział {ratio}'
	String share({required Object ratio}) => 'Udział ${ratio}';

	/// pl: 'Udział'
	String get shareMixed => 'Udział';

	/// pl: 'Różnica'
	String get difference => 'Różnica';

	/// pl: 'Za drugą osobę'
	String get forOther => 'Za drugą osobę';

	/// pl: 'Saldo'
	String get balance => 'Saldo';

	/// pl: 'Wspólne razem {amount}. Stuknij liczbę, żeby zobaczyć wydatki, z których powstała.'
	String hint({required Object amount}) => 'Wspólne razem ${amount}. Stuknij liczbę, żeby zobaczyć wydatki, z których powstała.';

	/// pl: 'Korekty z poprzednich miesięcy'
	String get correction => 'Korekty z poprzednich miesięcy';
}

// Path: settlement.categories
class Translations$settlement$categories$pl {
	Translations$settlement$categories$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Wspólne według kategorii'
	String get title => 'Wspólne według kategorii';

	/// pl: 'różnie'
	String get mixed => 'różnie';

	/// pl: 'Wspólne konto, poza saldem'
	String get joint => 'Wspólne konto, poza saldem';
}

// Path: settlement.export
class Translations$settlement$export$pl {
	Translations$settlement$export$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Rozliczenie: {month}'
	String title({required Object month}) => 'Rozliczenie: ${month}';

	/// pl: 'Data'
	String get date => 'Data';

	/// pl: 'Co'
	String get what => 'Co';

	/// pl: 'Sklep'
	String get store => 'Sklep';

	/// pl: 'Kategoria'
	String get category => 'Kategoria';

	/// pl: 'Kto zapłacił'
	String get payer => 'Kto zapłacił';

	/// pl: 'Podział'
	String get split => 'Podział';

	/// pl: 'Kwota'
	String get amount => 'Kwota';

	/// pl: 'Udział: {name}'
	String share({required Object name}) => 'Udział: ${name}';

	/// pl: 'Wspólne konto'
	String get joint => 'Wspólne konto';

	/// pl: 'wspólne'
	String get splitShared => 'wspólne';

	/// pl: 'tylko {name}'
	String splitOnly({required Object name}) => 'tylko ${name}';

	/// pl: 'inaczej'
	String get splitCustom => 'inaczej';

	/// pl: 'po pozycjach'
	String get splitItems => 'po pozycjach';

	/// pl: 'Zapłacone wspólne (P)'
	String get paid => 'Zapłacone wspólne (P)';

	/// pl: 'Udział we wspólnych (U)'
	String get shareOfShared => 'Udział we wspólnych (U)';

	/// pl: 'Za drugą osobę (Z)'
	String get forOther => 'Za drugą osobę (Z)';

	/// pl: 'Saldo'
	String get balance => 'Saldo';

	/// pl: 'Eksportuj do arkusza'
	String get button => 'Eksportuj do arkusza';

	/// pl: 'domownik-rozliczenie-{month}.xlsx'
	String fileName({required Object month}) => 'domownik-rozliczenie-${month}.xlsx';

	/// pl: 'Eksportuj kilka miesięcy'
	String get range => 'Eksportuj kilka miesięcy';

	/// pl: 'Eksport do arkusza'
	String get rangeTitle => 'Eksport do arkusza';

	/// pl: 'Od'
	String get from => 'Od';

	/// pl: 'Do'
	String get to => 'Do';

	/// pl: 'Miesiąc'
	String get month => 'Miesiąc';

	/// pl: 'Miesiące {from} – {to}'
	String monthsTitle({required Object from, required Object to}) => 'Miesiące ${from} – ${to}';

	/// pl: 'Korekty'
	String get correction => 'Korekty';

	/// pl: 'Status'
	String get status => 'Status';

	/// pl: 'zamknięte'
	String get statusClosed => 'zamknięte';

	/// pl: 'otwarte'
	String get statusOpen => 'otwarte';

	/// pl: 'domownik-rozliczenie-{from}-{to}.xlsx'
	String rangeFileName({required Object from, required Object to}) => 'domownik-rozliczenie-${from}-${to}.xlsx';

	/// pl: 'Eksportuj'
	String get create => 'Eksportuj';
}

// Path: settlement.qr
class Translations$settlement$qr$pl {
	Translations$settlement$qr$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Kod przelewu'
	String get button => 'Kod przelewu';

	/// pl: 'Numer konta'
	String get account => 'Numer konta';

	/// pl: '26 cyfr'
	String get accountHint => '26 cyfr';

	/// pl: 'Odbiorca'
	String get name => 'Odbiorca';

	/// pl: 'Telefon do BLIK-a'
	String get blik => 'Telefon do BLIK-a';

	/// pl: 'opcjonalnie'
	String get blikHint => 'opcjonalnie';

	/// pl: 'Wpisz 26 cyfr numeru konta i imię odbiorcy, a pojawi się kod do zeskanowania w banku.'
	String get missing => 'Wpisz 26 cyfr numeru konta i imię odbiorcy, a pojawi się kod do zeskanowania w banku.';

	/// pl: 'Zapamiętaj na tym telefonie'
	String get save => 'Zapamiętaj na tym telefonie';

	/// pl: 'Zapisano dane do przelewu'
	String get saved => 'Zapisano dane do przelewu';

	/// pl: 'Kopiuj numer BLIK'
	String get copyBlik => 'Kopiuj numer BLIK';
}

// Path: settlement.request
class Translations$settlement$request$pl {
	Translations$settlement$request$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Wyślij prośbę o przelew'
	String get button => 'Wyślij prośbę o przelew';

	/// pl: '{month}: przelew {from} → {to}, {amount}. Rozliczenie jest w Domowniku.'
	String message({required Object month, required Object from, required Object to, required Object amount}) => '${month}: przelew ${from} → ${to}, ${amount}. Rozliczenie jest w Domowniku.';
}

// Path: settlement.approval
class Translations$settlement$approval$pl {
	Translations$settlement$approval$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Czeka na zatwierdzenie: {name}'
	String waiting({required Object name}) => 'Czeka na zatwierdzenie: ${name}';

	/// pl: '{name}: zatwierdzone'
	String approved({required Object name}) => '${name}: zatwierdzone';

	/// pl: '{name} zatwierdza {amount}, ale saldo się zmieniło'
	String stale({required Object name, required Object amount}) => '${name} zatwierdza ${amount}, ale saldo się zmieniło';

	/// pl: 'Oboje zatwierdziliście saldo. Zamknijcie miesiąc.'
	String get both => 'Oboje zatwierdziliście saldo. Zamknijcie miesiąc.';
}

// Path: shopping.sources
class Translations$shopping$sources$pl {
	Translations$shopping$sources$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'ręcznie'
	String get manual => 'ręcznie';

	/// pl: 'przepis'
	String get recipe => 'przepis';

	/// pl: 'Cookidoo'
	String get cookidoo => 'Cookidoo';

	/// pl: 'apteczka'
	String get medicine => 'apteczka';
}

// Path: shopping.sections
class Translations$shopping$sections$pl {
	Translations$shopping$sections$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Warzywa i owoce'
	String get vegetables => 'Warzywa i owoce';

	/// pl: 'Pieczywo'
	String get bakery => 'Pieczywo';

	/// pl: 'Nabiał'
	String get dairy => 'Nabiał';

	/// pl: 'Mięso i ryby'
	String get meat => 'Mięso i ryby';

	/// pl: 'Produkty suche'
	String get dry => 'Produkty suche';

	/// pl: 'Mrożonki'
	String get frozen => 'Mrożonki';

	/// pl: 'Napoje'
	String get drinks => 'Napoje';

	/// pl: 'Słodycze i przekąski'
	String get sweets => 'Słodycze i przekąski';

	/// pl: 'Chemia'
	String get household => 'Chemia';

	/// pl: 'Kosmetyki'
	String get cosmetics => 'Kosmetyki';

	/// pl: 'Apteka'
	String get pharmacy => 'Apteka';

	/// pl: 'Inne'
	String get other => 'Inne';
}

// Path: shopping.stores
class Translations$shopping$stores$pl {
	Translations$shopping$stores$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Sklepy'
	String get title => 'Sklepy';

	/// pl: 'Nowy sklep'
	String get newStore => 'Nowy sklep';

	/// pl: 'Nazwa sklepu'
	String get nameLabel => 'Nazwa sklepu';

	/// pl: 'np. Biedronka, Kromera'
	String get nameHint => 'np. Biedronka, Kromera';

	/// pl: 'Kolejność działów'
	String get orderTitle => 'Kolejność działów';

	/// pl: 'Przeciągnij działy w kolejności, w jakiej je mijacie.'
	String get orderHint => 'Przeciągnij działy w kolejności, w jakiej je mijacie.';

	/// pl: 'Usuń sklep'
	String get deleteStore => 'Usuń sklep';
}

// Path: shopping.item
class Translations$shopping$item$pl {
	Translations$shopping$item$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Produkt'
	String get title => 'Produkt';

	/// pl: 'Nazwa'
	String get nameLabel => 'Nazwa';

	/// pl: 'Ilość'
	String get quantityLabel => 'Ilość';

	/// pl: 'Jednostka'
	String get unitLabel => 'Jednostka';

	/// pl: 'Dział'
	String get sectionLabel => 'Dział';

	/// pl: 'Dodał(a) {name}'
	String addedBy({required Object name}) => 'Dodał(a) ${name}';
}

// Path: shopping.cookidoo
class Translations$shopping$cookidoo$pl {
	Translations$shopping$cookidoo$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Cookidoo'
	String get title => 'Cookidoo';

	/// pl: 'Przepisy z listy zakupów Cookidoo trafiają na Waszą listę, a odhaczenia wracają do Cookidoo. Jedno konto na dom. Hasło idzie tylko do Vorwerk, nie zapisujemy go. To nieoficjalne połączenie: gdy Vorwerk coś zmieni, lista działa dalej bez Cookidoo.'
	String get hint => 'Przepisy z listy zakupów Cookidoo trafiają na Waszą listę, a odhaczenia wracają do Cookidoo. Jedno konto na dom. Hasło idzie tylko do Vorwerk, nie zapisujemy go. To nieoficjalne połączenie: gdy Vorwerk coś zmieni, lista działa dalej bez Cookidoo.';

	/// pl: 'E-mail w Cookidoo'
	String get email => 'E-mail w Cookidoo';

	/// pl: 'Hasło'
	String get password => 'Hasło';

	/// pl: 'Połącz'
	String get connect => 'Połącz';

	/// pl: 'Połączono jako {email}'
	String connected({required Object email}) => 'Połączono jako ${email}';

	/// pl: 'Wysyłaj też ręcznie dopisane rzeczy do „dodatkowych zakupów”'
	String get pushAdditional => 'Wysyłaj też ręcznie dopisane rzeczy do „dodatkowych zakupów”';

	/// pl: 'Synchronizuj teraz'
	String get syncNow => 'Synchronizuj teraz';

	/// pl: 'Odłącz'
	String get disconnect => 'Odłącz';

	/// pl: 'Cookidoo: brak połączenia'
	String get offline => 'Cookidoo: brak połączenia';

	/// pl: 'Do połączenia z Cookidoo potrzebny jest internet.'
	String get needsInternet => 'Do połączenia z Cookidoo potrzebny jest internet.';

	late final Translations$shopping$cookidoo$errors$pl errors = Translations$shopping$cookidoo$errors$pl.internal(_root);
}

// Path: shortcuts.actions
class Translations$shortcuts$actions$pl {
	Translations$shortcuts$actions$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Dodaj paragon'
	String get receipt => 'Dodaj paragon';

	/// pl: 'Lista zakupów'
	String get shopping => 'Lista zakupów';

	/// pl: 'Nowy wydatek'
	String get expense => 'Nowy wydatek';
}

// Path: shortcuts.widgets
class Translations$shortcuts$widgets$pl {
	Translations$shortcuts$widgets$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Lista zakupów'
	String get shopping => 'Lista zakupów';

	/// pl: 'Wszystko kupione'
	String get shoppingEmpty => 'Wszystko kupione';

	/// pl: '(one) {i jeszcze {n} pozycja} (few) {i jeszcze {n} pozycje} (many) {i jeszcze {n} pozycji} (other) {i jeszcze {n} pozycji}'
	String more({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: 'i jeszcze ${n} pozycja',
		few: 'i jeszcze ${n} pozycje',
		many: 'i jeszcze ${n} pozycji',
		other: 'i jeszcze ${n} pozycji',
	);

	/// pl: 'Zadania na dziś'
	String get tasks => 'Zadania na dziś';

	/// pl: 'Na dziś nic'
	String get tasksEmpty => 'Na dziś nic';

	/// pl: 'zaległe'
	String get overdue => 'zaległe';

	/// pl: 'Sprzęt cukrzycowy'
	String get supplies => 'Sprzęt cukrzycowy';

	/// pl: 'Brak zaplanowanych wykupów'
	String get suppliesEmpty => 'Brak zaplanowanych wykupów';

	/// pl: 'wykup {when}'
	String purchase({required Object when}) => 'wykup ${when}';

	/// pl: 'Saldo: {month}'
	String balance({required Object month}) => 'Saldo: ${month}';

	/// pl: 'Najbliższe terminy'
	String get deadlines => 'Najbliższe terminy';

	/// pl: 'Nic w sejfie'
	String get deadlinesEmpty => 'Nic w sejfie';

	/// pl: 'Nowy wydatek'
	String get newExpense => 'Nowy wydatek';
}

// Path: shortcuts.share
class Translations$shortcuts$share$pl {
	Translations$shortcuts$share$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Udostępnione z telefonu'
	String get sender => 'Udostępnione z telefonu';

	/// pl: 'Dodano do „Do przejrzenia”'
	String get saved => 'Dodano do „Do przejrzenia”';

	/// pl: 'Nie udało się zapisać udostępnionego pliku'
	String get failed => 'Nie udało się zapisać udostępnionego pliku';
}

// Path: shortcuts.voice
class Translations$shortcuts$voice$pl {
	Translations$shortcuts$voice$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: '(one) {Dodano {n} pozycję do listy} (few) {Dodano {n} pozycje do listy} (many) {Dodano {n} pozycji do listy} (other) {Dodano {n} pozycji do listy}'
	String added({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: 'Dodano ${n} pozycję do listy',
		few: 'Dodano ${n} pozycje do listy',
		many: 'Dodano ${n} pozycji do listy',
		other: 'Dodano ${n} pozycji do listy',
	);
}

// Path: today.modules
class Translations$today$modules$pl {
	Translations$today$modules$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Przepisy'
	String get recipes => 'Przepisy';

	/// pl: 'Baza przepisów'
	String get recipesStatus => 'Baza przepisów';

	/// pl: 'Terminy'
	String get deadlines => 'Terminy';

	/// pl: 'Nic w sejfie'
	String get deadlinesEmpty => 'Nic w sejfie';

	/// pl: 'Apteczka'
	String get medicine => 'Apteczka';

	/// pl: 'Leki i sprzęt cukrzycowy'
	String get medicineEmpty => 'Leki i sprzęt cukrzycowy';

	/// pl: '(one) {{n} przeterminowany} (few) {{n} przeterminowane} (many) {{n} przeterminowanych} (other) {{n} przeterminowanego}'
	String medicineExpired({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} przeterminowany',
		few: '${n} przeterminowane',
		many: '${n} przeterminowanych',
		other: '${n} przeterminowanego',
	);

	/// pl: 'wykup {when}'
	String medicinePurchase({required Object when}) => 'wykup ${when}';

	/// pl: 'Lista zakupów'
	String get shopping => 'Lista zakupów';

	/// pl: 'Lista jest pusta'
	String get shoppingEmpty => 'Lista jest pusta';

	/// pl: '(one) {{n} pozycja} (few) {{n} pozycje} (many) {{n} pozycji} (other) {{n} pozycji}'
	String shoppingCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${n} pozycja',
		few: '${n} pozycje',
		many: '${n} pozycji',
		other: '${n} pozycji',
	);
}

// Path: today.balance
class Translations$today$balance$pl {
	Translations$today$balance$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Jesteście rozliczeni'
	String get settled => 'Jesteście rozliczeni';

	/// pl: '{name} oddaje Ci'
	String owesYou({required Object name}) => '${name} oddaje Ci';

	/// pl: 'Oddajesz: {name}'
	String youOwe({required Object name}) => 'Oddajesz: ${name}';

	/// pl: '(one) {{month} do dziś · {n} wydatek} (few) {{month} do dziś · {n} wydatki} (many) {{month} do dziś · {n} wydatków} (other) {{month} do dziś · {n} wydatku}'
	String monthSoFar({required num n, required Object month}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n,
		one: '${month} do dziś · ${n} wydatek',
		few: '${month} do dziś · ${n} wydatki',
		many: '${month} do dziś · ${n} wydatków',
		other: '${month} do dziś · ${n} wydatku',
	);

	/// pl: 'Rozpiska'
	String get open => 'Rozpiska';
}

// Path: today.sync
class Translations$today$sync$pl {
	Translations$today$sync$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'zsynchronizowano'
	String get synced => 'zsynchronizowano';

	/// pl: 'synchronizuję'
	String get pending => 'synchronizuję';

	/// pl: 'offline'
	String get offline => 'offline';
}

// Path: today.report
class Translations$today$report$pl {
	Translations$today$report$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Raport za {month}'
	String title({required Object month}) => 'Raport za ${month}';

	/// pl: 'Wydatki, kategorie i rozliczenie'
	String get hint => 'Wydatki, kategorie i rozliczenie';
}

// Path: today.board
class Translations$today$board$pl {
	Translations$today$board$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Zamknij tryb tablicy'
	String get exit => 'Zamknij tryb tablicy';
}

// Path: calendar.event.repeat
class Translations$calendar$event$repeat$pl {
	Translations$calendar$event$repeat$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Nie'
	String get none => 'Nie';

	/// pl: 'Codziennie'
	String get daily => 'Codziennie';

	/// pl: 'Co tydzień'
	String get weekly => 'Co tydzień';

	/// pl: 'Co miesiąc'
	String get monthly => 'Co miesiąc';

	/// pl: 'Co rok'
	String get yearly => 'Co rok';
}

// Path: calendar.tasks.repeat
class Translations$calendar$tasks$repeat$pl {
	Translations$calendar$tasks$repeat$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Nie powtarza się'
	String get none => 'Nie powtarza się';

	/// pl: 'codziennie'
	String get daily => 'codziennie';

	/// pl: 'co tydzień'
	String get weekly => 'co tydzień';

	/// pl: 'co tydzień, {weekday}'
	String weeklyOn({required Object weekday}) => 'co tydzień, ${weekday}';

	/// pl: 'co miesiąc'
	String get monthly => 'co miesiąc';
}

// Path: calendar.tasks.pending
class Translations$calendar$tasks$pending$pl {
	Translations$calendar$tasks$pending$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Prośba o odhaczenie, decyduje {name}'
	String complete({required Object name}) => 'Prośba o odhaczenie, decyduje ${name}';

	/// pl: 'Prośba o usunięcie, decyduje {name}'
	String delete({required Object name}) => 'Prośba o usunięcie, decyduje ${name}';

	/// pl: 'Prośba o przeniesienie do wspólnych, decyduje {name}'
	String moveToShared({required Object name}) => 'Prośba o przeniesienie do wspólnych, decyduje ${name}';
}

// Path: calendar.tasks.request
class Translations$calendar$tasks$request$pl {
	Translations$calendar$tasks$request$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: '{name} prosi o odhaczenie: {task}'
	String complete({required Object name, required Object task}) => '${name} prosi o odhaczenie: ${task}';

	/// pl: '{name} prosi o usunięcie: {task}'
	String delete({required Object name, required Object task}) => '${name} prosi o usunięcie: ${task}';

	/// pl: '{name} prosi o przeniesienie do wspólnych: {task}'
	String moveToShared({required Object name, required Object task}) => '${name} prosi o przeniesienie do wspólnych: ${task}';
}

// Path: calendar.tasks.sheet
class Translations$calendar$tasks$sheet$pl {
	Translations$calendar$tasks$sheet$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Zadanie'
	String get title => 'Zadanie';

	/// pl: 'Co'
	String get titleLabel => 'Co';

	/// pl: 'Notatka'
	String get notesLabel => 'Notatka';

	/// pl: 'Termin'
	String get dueLabel => 'Termin';

	/// pl: 'Powtarzanie'
	String get repeatLabel => 'Powtarzanie';

	/// pl: 'Lista'
	String get listLabel => 'Lista';

	/// pl: 'Przenieś do wspólnych'
	String get moveToShared => 'Przenieś do wspólnych';

	/// pl: 'Przywróć'
	String get reopen => 'Przywróć';
}

// Path: calendar.google.parts
class Translations$calendar$google$parts$pl {
	Translations$calendar$google$parts$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'tytuł'
	String get title => 'tytuł';

	/// pl: 'czas'
	String get time => 'czas';

	/// pl: 'miejsce'
	String get place => 'miejsce';

	/// pl: 'notatka'
	String get notes => 'notatka';
}

// Path: calendar.google.errors
class Translations$calendar$google$errors$pl {
	Translations$calendar$google$errors$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Google prosi o ponowne zalogowanie.'
	String get authorization => 'Google prosi o ponowne zalogowanie.';

	/// pl: 'Brak połączenia z Google. Zmiany poczekają.'
	String get offline => 'Brak połączenia z Google. Zmiany poczekają.';

	/// pl: 'Synchronizacja się nie udała. Spróbujemy ponownie.'
	String get failed => 'Synchronizacja się nie udała. Spróbujemy ponownie.';

	/// pl: 'Nie udało się połączyć z Google.'
	String get connect => 'Nie udało się połączyć z Google.';
}

// Path: expenses.charges.sheet
class Translations$expenses$charges$sheet$pl {
	Translations$expenses$charges$sheet$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Nowa stała opłata'
	String get newTitle => 'Nowa stała opłata';

	/// pl: 'Stała opłata'
	String get editTitle => 'Stała opłata';

	/// pl: 'Nazwa'
	String get titleLabel => 'Nazwa';

	/// pl: 'np. Czynsz'
	String get titleHint => 'np. Czynsz';

	/// pl: 'Kwota'
	String get amountLabel => 'Kwota';

	/// pl: 'Przybliżona kwota'
	String get amountVariableLabel => 'Przybliżona kwota';

	/// pl: 'Dzień miesiąca'
	String get dayLabel => 'Dzień miesiąca';

	/// pl: 'Kwota zmienna (np. prąd)'
	String get variable => 'Kwota zmienna (np. prąd)';

	/// pl: 'Aktywna'
	String get active => 'Aktywna';
}

// Path: medicine.supplies.presets
class Translations$medicine$supplies$presets$pl {
	Translations$medicine$supplies$presets$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Insulina'
	String get insulin => 'Insulina';

	/// pl: 'Sensory'
	String get sensors => 'Sensory';

	/// pl: 'Paski do glukometru'
	String get strips => 'Paski do glukometru';

	/// pl: 'Lancety'
	String get lancets => 'Lancety';

	/// pl: 'Igły do penów'
	String get needles => 'Igły do penów';

	/// pl: 'Zestawy infuzyjne'
	String get infusionSets => 'Zestawy infuzyjne';

	/// pl: 'Plastry'
	String get patches => 'Plastry';
}

// Path: recipes.edit.import
class Translations$recipes$edit$import$pl {
	Translations$recipes$edit$import$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Przepis z internetu'
	String get title => 'Przepis z internetu';

	/// pl: 'Wklej link do przepisu'
	String get hint => 'Wklej link do przepisu';

	/// pl: 'Uzupełnij z linku'
	String get button => 'Uzupełnij z linku';

	/// pl: 'To nie wygląda na link do strony.'
	String get invalidUrl => 'To nie wygląda na link do strony.';

	/// pl: 'Na tej stronie nie ma przepisu, który umiem odczytać.'
	String get notFound => 'Na tej stronie nie ma przepisu, który umiem odczytać.';

	/// pl: 'Nie udało się otworzyć tej strony.'
	String get unreachable => 'Nie udało się otworzyć tej strony.';

	/// pl: 'Do pobrania przepisu potrzebny jest internet.'
	String get offline => 'Do pobrania przepisu potrzebny jest internet.';
}

// Path: shopping.cookidoo.errors
class Translations$shopping$cookidoo$errors$pl {
	Translations$shopping$cookidoo$errors$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Cookidoo nie przyjęło logowania. Sprawdź e-mail i hasło albo połącz ponownie.'
	String get signInFailed => 'Cookidoo nie przyjęło logowania. Sprawdź e-mail i hasło albo połącz ponownie.';

	/// pl: 'Cookidoo teraz nie odpowiada. Lista działa dalej, spróbujemy później.'
	String get unreachable => 'Cookidoo teraz nie odpowiada. Lista działa dalej, spróbujemy później.';

	/// pl: 'Konto Cookidoo nie jest połączone.'
	String get notConnected => 'Konto Cookidoo nie jest połączone.';

	/// pl: 'Nie masz dostępu do tego domu.'
	String get notMember => 'Nie masz dostępu do tego domu.';
}

/// The flat map containing all translations for locale <pl>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'auth.title' => 'Domownik',
			'auth.subtitle' => 'Zaloguj się, żeby zacząć',
			'auth.emailLabel' => 'Twój e-mail',
			'auth.emailHint' => 'ola@example.com',
			'auth.sendCode' => 'Wyślij kod',
			'auth.codeLabel' => 'Kod z e-maila',
			'auth.codeSent' => ({required Object email}) => 'Wysłaliśmy kod na ${email}',
			'auth.signIn' => 'Zaloguj',
			'auth.newAccount' => 'Nie masz jeszcze konta. Założymy je dla tego adresu.',
			'auth.createAccount' => 'Załóż konto',
			'auth.changeEmail' => 'Zmień adres',
			'auth.error' => 'Nie udało się. Sprawdź połączenie i spróbuj jeszcze raz.',
			'auth.google' => 'Kontynuuj z Google',
			'calendar.title' => 'Kalendarz i zadania',
			'calendar.subtitle' => ({required Object monthYear, required Object week}) => '${monthYear} · ${week}',
			'calendar.previousWeek' => 'Poprzedni tydzień',
			'calendar.nextWeek' => 'Następny tydzień',
			'calendar.addEvent' => 'Dodaj wydarzenie',
			'calendar.nothingThisDay' => 'Tego dnia nic nie ma.',
			'calendar.allDay' => 'cały dzień',
			'calendar.until' => ({required Object time}) => 'do ${time}',
			'calendar.home' => 'Dom',
			'calendar.calendarOf' => ({required Object name}) => 'kalendarz: ${name}',
			'calendar.taskBadge' => 'zadanie',
			'calendar.event.newTitle' => 'Nowe wydarzenie',
			'calendar.event.editTitle' => 'Wydarzenie',
			'calendar.event.titleLabel' => 'Co',
			'calendar.event.titleHint' => 'np. Odbiór komody',
			'calendar.event.dayLabel' => 'Dzień',
			'calendar.event.allDayLabel' => 'Cały dzień',
			'calendar.event.startLabel' => 'Od',
			'calendar.event.endLabel' => 'Do',
			'calendar.event.placeLabel' => 'Gdzie',
			'calendar.event.notesLabel' => 'Notatka',
			'calendar.event.whoLabel' => 'Czyje',
			'calendar.event.endBeforeStart' => 'Koniec musi być po początku',
			'calendar.event.busy' => 'Zajęte',
			'calendar.event.scopeOne' => 'Tylko ten dzień',
			'calendar.event.scopeSeries' => 'Cała seria',
			'calendar.event.repeatLabel' => 'Powtarza się',
			'calendar.event.repeat.none' => 'Nie',
			'calendar.event.repeat.daily' => 'Codziennie',
			'calendar.event.repeat.weekly' => 'Co tydzień',
			'calendar.event.repeat.monthly' => 'Co miesiąc',
			'calendar.event.repeat.yearly' => 'Co rok',
			'calendar.event.conflictOk' => 'Rozumiem',
			'calendar.event.skipOccurrence' => 'Usuń tylko ten dzień',
			'calendar.tasks.title' => 'Zadania',
			'calendar.tasks.mine' => 'Moje',
			'calendar.tasks.partner' => ({required Object name}) => '${name}',
			'calendar.tasks.shared' => 'Wspólne',
			'calendar.tasks.addHint' => 'Dodaj zadanie',
			'calendar.tasks.empty' => 'Pusto. Dopisz coś powyżej.',
			'calendar.tasks.take' => 'Biorę to',
			'calendar.tasks.due' => ({required Object day}) => 'do ${day}',
			'calendar.tasks.overdue' => ({required Object day}) => 'po terminie: ${day}',
			'calendar.tasks.repeat.none' => 'Nie powtarza się',
			'calendar.tasks.repeat.daily' => 'codziennie',
			'calendar.tasks.repeat.weekly' => 'co tydzień',
			'calendar.tasks.repeat.weeklyOn' => ({required Object weekday}) => 'co tydzień, ${weekday}',
			'calendar.tasks.repeat.monthly' => 'co miesiąc',
			'calendar.tasks.pending.complete' => ({required Object name}) => 'Prośba o odhaczenie, decyduje ${name}',
			'calendar.tasks.pending.delete' => ({required Object name}) => 'Prośba o usunięcie, decyduje ${name}',
			'calendar.tasks.pending.moveToShared' => ({required Object name}) => 'Prośba o przeniesienie do wspólnych, decyduje ${name}',
			'calendar.tasks.request.complete' => ({required Object name, required Object task}) => '${name} prosi o odhaczenie: ${task}',
			'calendar.tasks.request.delete' => ({required Object name, required Object task}) => '${name} prosi o usunięcie: ${task}',
			'calendar.tasks.request.moveToShared' => ({required Object name, required Object task}) => '${name} prosi o przeniesienie do wspólnych: ${task}',
			'calendar.tasks.accept' => 'Zatwierdź',
			'calendar.tasks.reject' => 'Odrzuć',
			'calendar.tasks.requestSent' => ({required Object name}) => 'Wysłano prośbę, decyduje ${name}',
			'calendar.tasks.done' => 'Zrobione',
			'calendar.tasks.doneBy' => ({required Object name}) => 'zrobił(a) ${name}',
			'calendar.tasks.sheet.title' => 'Zadanie',
			'calendar.tasks.sheet.titleLabel' => 'Co',
			'calendar.tasks.sheet.notesLabel' => 'Notatka',
			'calendar.tasks.sheet.dueLabel' => 'Termin',
			'calendar.tasks.sheet.repeatLabel' => 'Powtarzanie',
			'calendar.tasks.sheet.listLabel' => 'Lista',
			'calendar.tasks.sheet.moveToShared' => 'Przenieś do wspólnych',
			'calendar.tasks.sheet.reopen' => 'Przywróć',
			'calendar.tasks.dueToday' => 'na dziś',
			'calendar.tasks.dueTomorrow' => 'na jutro',
			'calendar.tasks.dueWeekday' => ({required Object weekday}) => 'do ${weekday}',
			'calendar.tasks.weekdaysUntil.0' => 'poniedziałku',
			'calendar.tasks.weekdaysUntil.1' => 'wtorku',
			'calendar.tasks.weekdaysUntil.2' => 'środy',
			'calendar.tasks.weekdaysUntil.3' => 'czwartku',
			'calendar.tasks.weekdaysUntil.4' => 'piątku',
			'calendar.tasks.weekdaysUntil.5' => 'soboty',
			'calendar.tasks.weekdaysUntil.6' => 'niedzieli',
			'calendar.today.title' => 'W kalendarzu',
			'calendar.today.week' => 'Tydzień',
			'calendar.today.tasksTitle' => 'Zadania na dziś',
			'calendar.today.tasksCount' => ({required Object done, required Object all}) => '${done} z ${all}',
			'calendar.medicine.purchase' => ({required Object name}) => '${name}: wykup',
			'calendar.medicine.prescriptionEnds' => ({required Object name}) => '${name}: koniec zlecenia',
			'calendar.medicine.detail' => 'Apteczka · Dom',
			'calendar.google.overwritten' => ({required Object parts}) => 'Google nadpisało Twoją zmianę: ${parts}',
			'calendar.google.parts.title' => 'tytuł',
			'calendar.google.parts.time' => 'czas',
			'calendar.google.parts.place' => 'miejsce',
			'calendar.google.parts.notes' => 'notatka',
			'calendar.google.title' => 'Kalendarz Google',
			'calendar.google.hint' => 'Twoje wydarzenia i wspólny kalendarz „Dom” w obie strony. „Dom” powstaje na koncie osoby, która założyła gospodarstwo, i jest udostępniany drugiej osobie, gdy połączy swoje konto. Terminy z sejfu trafiają do „Domu” jako całodniowe. Każde z Was łączy swoje konto na swoim telefonie.',
			'calendar.google.unavailable' => 'Logowanie Google nie jest skonfigurowane w tej wersji apki.',
			'calendar.google.connect' => 'Połącz z Google',
			'calendar.google.connected' => ({required Object email}) => 'Połączono: ${email}',
			'calendar.google.connectedNoEmail' => 'Połączono z Google',
			'calendar.google.syncing' => 'Synchronizuję…',
			'calendar.google.lastSync' => ({required Object time}) => 'Ostatnio o ${time}',
			'calendar.google.syncNow' => 'Synchronizuj teraz',
			'calendar.google.reconnect' => 'Zaloguj ponownie',
			'calendar.google.disconnect' => 'Odłącz',
			'calendar.google.errors.authorization' => 'Google prosi o ponowne zalogowanie.',
			'calendar.google.errors.offline' => 'Brak połączenia z Google. Zmiany poczekają.',
			'calendar.google.errors.failed' => 'Synchronizacja się nie udała. Spróbujemy ponownie.',
			'calendar.google.errors.connect' => 'Nie udało się połączyć z Google.',
			'camera.title' => 'Zdjęcie',
			'camera.reading' => 'Czytam zdjęcie…',
			'camera.question' => 'Co jest na zdjęciu?',
			'camera.again' => 'Zrób zdjęcie jeszcze raz',
			'camera.kinds.receipt' => 'Paragon',
			'camera.kinds.medicine' => 'Opakowanie leku',
			'camera.kinds.document' => 'Dokument z terminem (polisa, przegląd, dowód)',
			'camera.kinds.recipe' => 'Przepis',
			'common.appName' => 'Domownik',
			'common.notFound' => 'Nie ma takiej strony',
			'common.undo' => 'Cofnij',
			'common.close' => 'Zamknij',
			'common.save' => 'Zapisz',
			'common.cancel' => 'Anuluj',
			'common.add' => 'Dodaj',
			'common.delete' => 'Usuń',
			'common.edit' => 'Edytuj',
			'common.deleted' => ({required Object name}) => 'Usunięto „${name}”',
			'common.tabs.today' => 'Dziś',
			'common.tabs.shopping' => 'Zakupy',
			'common.tabs.calendar' => 'Kalendarz',
			'common.tabs.expenses' => 'Wydatki',
			'common.tabs.more' => 'Więcej',
			'common.camera' => 'Aparat',
			'common.back' => 'Wstecz',
			'common.validation.required' => 'Uzupełnij to pole',
			'common.validation.email' => 'To nie wygląda na adres e-mail',
			'common.validation.number' => 'Wpisz liczbę',
			'common.validation.time' => 'Wpisz godzinę, np. 18:30',
			'common.validation.amount' => 'Wpisz kwotę, np. 12,50',
			'common.validation.dayOfMonth' => 'Wpisz dzień od 1 do 31',
			'common.loadError' => 'Nie udało się wczytać danych.',
			'common.dates.months.0' => 'styczeń',
			'common.dates.months.1' => 'luty',
			'common.dates.months.2' => 'marzec',
			'common.dates.months.3' => 'kwiecień',
			'common.dates.months.4' => 'maj',
			'common.dates.months.5' => 'czerwiec',
			'common.dates.months.6' => 'lipiec',
			'common.dates.months.7' => 'sierpień',
			'common.dates.months.8' => 'wrzesień',
			'common.dates.months.9' => 'październik',
			'common.dates.months.10' => 'listopad',
			'common.dates.months.11' => 'grudzień',
			'common.dates.monthsOf.0' => 'stycznia',
			'common.dates.monthsOf.1' => 'lutego',
			'common.dates.monthsOf.2' => 'marca',
			'common.dates.monthsOf.3' => 'kwietnia',
			'common.dates.monthsOf.4' => 'maja',
			'common.dates.monthsOf.5' => 'czerwca',
			'common.dates.monthsOf.6' => 'lipca',
			'common.dates.monthsOf.7' => 'sierpnia',
			'common.dates.monthsOf.8' => 'września',
			'common.dates.monthsOf.9' => 'października',
			'common.dates.monthsOf.10' => 'listopada',
			'common.dates.monthsOf.11' => 'grudnia',
			'common.dates.weekdaysShort.0' => 'pon',
			'common.dates.weekdaysShort.1' => 'wt',
			'common.dates.weekdaysShort.2' => 'śr',
			'common.dates.weekdaysShort.3' => 'czw',
			'common.dates.weekdaysShort.4' => 'pt',
			'common.dates.weekdaysShort.5' => 'sob',
			'common.dates.weekdaysShort.6' => 'nd',
			'common.dates.weekdaysLong.0' => 'poniedziałek',
			'common.dates.weekdaysLong.1' => 'wtorek',
			'common.dates.weekdaysLong.2' => 'środa',
			'common.dates.weekdaysLong.3' => 'czwartek',
			'common.dates.weekdaysLong.4' => 'piątek',
			'common.dates.weekdaysLong.5' => 'sobota',
			'common.dates.weekdaysLong.6' => 'niedziela',
			'common.dates.monthYear' => ({required Object month, required Object year}) => '${month} ${year}',
			'common.dates.dayMonth' => ({required Object day, required Object month}) => '${day} ${month}',
			'common.dates.dayMonthYear' => ({required Object day, required Object month, required Object year}) => '${day} ${month} ${year}',
			'common.dates.week' => ({required Object n}) => 'tydzień ${n}',
			'common.dates.today' => 'dziś',
			'common.dates.tomorrow' => 'jutro',
			'common.dates.yesterday' => 'wczoraj',
			'common.dates.pickDate' => 'Wybierz datę',
			'common.dates.previousMonth' => 'Poprzedni miesiąc',
			'common.dates.nextMonth' => 'Następny miesiąc',
			'common.dates.noDate' => 'Bez daty',
			'common.dates.clear' => 'Wyczyść',
			'common.dates.onWeekday.0' => 'w poniedziałek',
			'common.dates.onWeekday.1' => 'we wtorek',
			'common.dates.onWeekday.2' => 'w środę',
			'common.dates.onWeekday.3' => 'w czwartek',
			'common.dates.onWeekday.4' => 'w piątek',
			'common.dates.onWeekday.5' => 'w sobotę',
			'common.dates.onWeekday.6' => 'w niedzielę',
			'common.deadlineTypes.carInsurance' => 'OC i AC',
			'common.deadlineTypes.carInspection' => 'Przegląd auta',
			'common.deadlineTypes.idCard' => 'Dowód osobisty',
			'common.deadlineTypes.passport' => 'Paszport',
			'common.deadlineTypes.drivingLicence' => 'Prawo jazdy',
			'common.deadlineTypes.warranty' => 'Gwarancja',
			'common.deadlineTypes.lease' => 'Umowa najmu',
			'common.deadlineTypes.internetPhone' => 'Internet i telefon',
			'common.deadlineTypes.medicalCheck' => 'Badania',
			'common.deadlineTypes.subscription' => 'Abonament',
			'common.deadlineTypes.invoice' => 'Faktura',
			'common.deadlineTypes.other' => 'Inne',
			'common.inDays' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, zero: 'dziś', one: 'jutro', few: 'za ${n} dni', many: 'za ${n} dni', other: 'za ${n} dnia', ), 
			'common.daysAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} dzień temu', few: '${n} dni temu', many: '${n} dni temu', other: '${n} dnia temu', ), 
			'common.attachments.title' => 'Załączniki',
			'common.attachments.addPhoto' => 'Zdjęcie',
			'common.attachments.addFile' => 'Plik PDF',
			'common.attachments.remove' => 'Usuń załącznik',
			'common.attachments.tooBig' => 'Plik jest za duży. Limit to 15 MB.',
			'common.shared' => 'wspólne',
			'common.money' => ({required Object amount}) => '${amount} zł',
			'common.expenseCategories.groceries' => 'Spożywcze',
			'common.expenseCategories.home' => 'Dom',
			'common.expenseCategories.bills' => 'Rachunki',
			'common.expenseCategories.transport' => 'Transport',
			'common.expenseCategories.health' => 'Zdrowie',
			'common.expenseCategories.cosmetics' => 'Drogeria',
			'common.expenseCategories.eatingOut' => 'Na mieście',
			'common.expenseCategories.entertainment' => 'Rozrywka',
			'common.expenseCategories.clothes' => 'Ubrania',
			'common.expenseCategories.gifts' => 'Prezenty',
			'common.expenseCategories.travel' => 'Podróże',
			'common.expenseCategories.other' => 'Inne',
			'common.copy' => 'Kopiuj',
			'deadlines.title' => 'Sejf terminów',
			'deadlines.subtitle' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, zero: 'Brak aktywnych · widoczne w kalendarzu „Dom”', one: '${n} aktywny · widoczne w kalendarzu „Dom”', few: '${n} aktywne · widoczne w kalendarzu „Dom”', many: '${n} aktywnych · widoczne w kalendarzu „Dom”', other: '${n} aktywnego · widoczne w kalendarzu „Dom”', ), 
			'deadlines.add' => 'Dodaj termin',
			'deadlines.empty' => 'Sejf jest pusty. Dodajcie OC, przegląd, dowody i gwarancje, a apka przypomni o nich w kalendarzu.',
			'deadlines.groups.week' => 'W ciągu 7 dni',
			'deadlines.groups.soon' => 'W najbliższych 2 miesiącach',
			'deadlines.groups.later' => 'Później',
			'deadlines.overdue' => 'po terminie',
			'deadlines.done' => 'Załatwione',
			'deadlines.doneNext' => ({required Object day}) => 'Załatwione, następny termin: ${day}',
			'deadlines.repeat.once' => 'jednorazowo',
			'deadlines.repeat.yearly' => 'co rok',
			'deadlines.repeat.everyTwoYears' => 'co 2 lata',
			'deadlines.templates.title' => 'Szablony sezonowe',
			'deadlines.templates.hint' => 'Dodaj jednym ruchem',
			'deadlines.templates.badge' => 'szablon sezonowy',
			'deadlines.templates.tyresSpring' => 'Zmiana opon na letnie',
			'deadlines.templates.tyresAutumn' => 'Zmiana opon na zimowe',
			'deadlines.templates.pit' => ({required Object year}) => 'PIT za ${year}',
			'deadlines.templates.radiators' => 'Odpowietrzyć grzejniki',
			'deadlines.templates.medicineCheck' => 'Przegląd apteczki',
			'deadlines.sheet.newTitle' => 'Nowy termin',
			'deadlines.sheet.editTitle' => 'Termin',
			'deadlines.sheet.typeLabel' => 'Rodzaj',
			'deadlines.sheet.titleLabel' => 'Nazwa',
			'deadlines.sheet.titleHint' => 'np. OC i AC auta',
			'deadlines.sheet.dueLabel' => 'Data',
			'deadlines.sheet.whoLabel' => 'Czyje',
			'deadlines.sheet.repeatLabel' => 'Powtarzanie',
			'deadlines.sheet.notesLabel' => 'Notatka',
			'deadlines.sheet.notesHint' => 'np. Skoda, polisa w szufladzie',
			'deadlines.reminders.title' => 'Przypomnienia',
			'deadlines.reminders.button' => 'Przypomnienia o terminach',
			'deadlines.reminders.hint' => 'Kiedy przypominać o terminach każdego typu. Ustawienie jest wspólne dla Was obojga.',
			'deadlines.reminders.onTheDay' => 'w dniu',
			'deadlines.reminders.daysBefore' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} dzień przed', few: '${n} dni przed', many: '${n} dni przed', other: '${n} dnia przed', ), 
			'deadlines.deletedInGoogle.message' => ({required Object title}) => '„${title}” usunięto w kalendarzu Google. Usunąć też z sejfu?',
			'deadlines.deletedInGoogle.keep' => 'Zostaw i przywróć w Google',
			'deadlines.deletedInGoogle.delete' => 'Usuń z sejfu',
			'expenses.title' => 'Wydatki',
			'expenses.monthTotal' => ({required Object month, required Object amount}) => '${month} · razem ${amount}',
			'expenses.add' => 'Dodaj wydatek',
			'expenses.empty' => 'W tym miesiącu nic jeszcze nie ma. Dodaj paragon albo szybki wpis.',
			'expenses.personal.title' => ({required Object name}) => 'Osobiste: ${name}',
			'expenses.personal.detail' => 'Widać tylko sumę miesiąca',
			'expenses.personal.hidden' => 'To wydatek osobisty drugiej osoby. Widać tylko sumę miesiąca.',
			'expenses.balance.title' => 'Saldo miesiąca',
			'expenses.balance.settled' => 'Jesteście rozliczeni',
			'expenses.balance.transfer' => ({required Object from, required Object to}) => 'Przelew: ${from} → ${to}',
			'expenses.balance.joint' => ({required Object amount}) => 'Ze wspólnego konta ${amount}, poza saldem',
			'expenses.balance.open' => 'Rozliczenie',
			'expenses.due.title' => 'Stałe opłaty do dodania',
			'expenses.due.variable' => 'kwota zmienna, wpisz faktyczną',
			'expenses.due.add' => 'Dodaj',
			'expenses.due.booked' => ({required Object title}) => 'Dodano: ${title}',
			'expenses.due.amountTitle' => ({required Object title}) => '${title}: faktyczna kwota',
			'expenses.row.joint' => 'wspólne konto',
			'expenses.row.paidBy' => ({required Object name}) => 'płaci ${name}',
			'expenses.row.shared' => ({required Object ratio}) => 'wspólne ${ratio}',
			'expenses.row.only' => ({required Object name}) => 'tylko ${name}',
			'expenses.row.custom' => ({required Object ratio}) => 'podział ${ratio}',
			'expenses.row.foreign' => ({required Object amount, required Object currency}) => '${amount} ${currency}',
			'expenses.row.items' => 'po pozycjach',
			'expenses.edit.newTitle' => 'Nowy wydatek',
			'expenses.edit.editTitle' => 'Wydatek',
			'expenses.edit.amountLabel' => 'Kwota w złotych',
			'expenses.edit.amountHint' => 'np. 86,47',
			'expenses.edit.titleLabel' => 'Co',
			'expenses.edit.titleHint' => 'np. zakupy na weekend',
			'expenses.edit.storeLabel' => 'Sklep',
			'expenses.edit.storeHint' => 'np. Biedronka',
			'expenses.edit.dateLabel' => 'Data',
			'expenses.edit.payerLabel' => 'Kto zapłacił',
			'expenses.edit.joint' => 'Wspólne konto',
			'expenses.edit.splitLabel' => 'Jak dzielimy',
			'expenses.edit.splitShared' => ({required Object ratio}) => 'Wspólne ${ratio}',
			'expenses.edit.splitOnly' => ({required Object name}) => 'Tylko ${name}',
			'expenses.edit.splitCustom' => 'Inaczej',
			'expenses.edit.customShare' => ({required Object name, required Object percent}) => '${name}: ${percent}%',
			'expenses.edit.less' => ({required Object name}) => 'Mniej dla: ${name}',
			'expenses.edit.more' => ({required Object name}) => 'Więcej dla: ${name}',
			'expenses.edit.categoryLabel' => 'Kategoria',
			'expenses.edit.suggested' => 'podpowiedź ze sklepu',
			'expenses.edit.notesLabel' => 'Notatka',
			'expenses.edit.share' => ({required Object name, required Object amount}) => '${name}: ${amount}',
			'expenses.edit.debt' => ({required Object from, required Object to, required Object amount}) => 'Do oddania: ${from} → ${to}, ${amount}',
			'expenses.edit.noDebt' => 'Nikt nikomu nic nie oddaje',
			'expenses.edit.jointNote' => 'Ze wspólnego konta: liczy się w raportach, nie w saldzie',
			'expenses.edit.duplicate' => ({required Object store, required Object day, required Object amount}) => 'Taki paragon już jest (${store}, ${day}, ${amount}). Sprawdźcie, czy nie dodaliście go oboje.',
			'expenses.edit.save' => 'Zapisz wydatek',
			'expenses.edit.notFound' => 'Tego wydatku już nie ma.',
			'expenses.edit.splitItems' => 'Po pozycjach',
			'expenses.charges.title' => 'Stałe opłaty',
			'expenses.charges.subtitle' => 'Czynsz, media, abonamenty: co miesiąc do dodania jednym tapnięciem',
			'expenses.charges.open' => 'Stałe opłaty',
			'expenses.charges.empty' => 'Dodaj czynsz, media albo abonamenty. Co miesiąc pojawią się w wydatkach do dodania.',
			'expenses.charges.add' => 'Dodaj opłatę',
			'expenses.charges.every' => ({required Object day}) => 'co miesiąc, ${day}. dnia',
			'expenses.charges.variable' => 'kwota zmienna',
			'expenses.charges.paused' => 'wstrzymana',
			'expenses.charges.sheet.newTitle' => 'Nowa stała opłata',
			'expenses.charges.sheet.editTitle' => 'Stała opłata',
			'expenses.charges.sheet.titleLabel' => 'Nazwa',
			'expenses.charges.sheet.titleHint' => 'np. Czynsz',
			'expenses.charges.sheet.amountLabel' => 'Kwota',
			'expenses.charges.sheet.amountVariableLabel' => 'Przybliżona kwota',
			'expenses.charges.sheet.dayLabel' => 'Dzień miesiąca',
			'expenses.charges.sheet.variable' => 'Kwota zmienna (np. prąd)',
			'expenses.charges.sheet.active' => 'Aktywna',
			'expenses.ratios.open' => 'Proporcje',
			'expenses.ratios.title' => 'Proporcje',
			'expenses.ratios.subtitle' => 'Jak dzielicie wspólne wydatki',
			'expenses.ratios.householdTitle' => 'Proporcja domu',
			'expenses.ratios.newOnly' => 'Dotyczy nowych wydatków. Zapisane zostają podzielone tak jak były.',
			'expenses.ratios.categoriesTitle' => 'Wyjątki dla kategorii',
			'expenses.ratios.categoriesHint' => 'Np. czynsz po połowie, a jedzenie według proporcji domu.',
			'expenses.ratios.exception' => 'wyjątek',
			'expenses.ratios.likeHouseholdShort' => 'jak w domu',
			'expenses.ratios.likeHousehold' => ({required Object ratio}) => 'Jak w domu (${ratio})',
			'expenses.ratios.ownRatio' => 'Inna proporcja',
			'expenses.ratios.categorySaved' => ({required Object category}) => 'Zapisano: ${category}',
			'expenses.ratios.schemesTitle' => 'Schematy',
			'expenses.ratios.schemesEmpty' => 'Zapisz schemat w wydatku, np. Rossmann: tylko Ola, kosmetyki. Przy tym sklepie wypełni się sam.',
			'expenses.ratios.schemeNameLabel' => 'Nazwa schematu',
			'expenses.ratios.schemeNameHint' => 'np. Rossmann: kosmetyki osobno',
			'expenses.ratios.saveScheme' => 'Zapisz jako schemat',
			'expenses.ratios.schemeSaved' => ({required Object name}) => 'Zapisano schemat ${name}',
			'expenses.ratios.schemeApplied' => ({required Object name}) => 'schemat: ${name}',
			'expenses.ratios.byHousehold' => 'wspólne według proporcji',
			'expenses.lines.newTitle' => 'Nowa pozycja',
			'expenses.lines.hint' => 'Dopisz tylko to, co dzielicie inaczej. Reszta paragonu idzie wspólnie.',
			'expenses.lines.nameLabel' => 'Pozycja',
			'expenses.lines.nameHint' => 'np. krem do twarzy',
			'expenses.lines.priceLabel' => 'Cena',
			'expenses.lines.discountLabel' => 'Rabat',
			'expenses.lines.discount' => ({required Object amount}) => '−${amount}',
			'expenses.lines.shared' => 'Wspólne',
			'expenses.lines.rest' => ({required Object amount, required Object ratio}) => 'Reszta paragonu ${amount}, wspólnie ${ratio}',
			'expenses.lines.tooMuch' => ({required Object amount}) => 'Pozycje są o ${amount} wyższe niż kwota paragonu',
			'expenses.lines.add' => 'Dodaj pozycję',
			'expenses.scan.button' => 'Zeskanuj paragon',
			'expenses.scan.check' => 'Odczytano paragon. Sprawdź kwotę, sklep i datę przed zapisaniem.',
			'expenses.scan.nothing' => 'Nie udało się odczytać paragonu. Wpisz dane ręcznie.',
			'expenses.currency.title' => 'Waluta',
			'expenses.currency.converted' => ({required Object amount, required Object rate, required Object day}) => '= ${amount} po kursie NBP ${rate} z ${day}',
			'expenses.currency.loading' => 'Pobieram kurs NBP…',
			'expenses.currency.offline' => 'Brak kursu NBP. Połącz się z internetem, żeby zapisać.',
			'expenses.inbox.paymentTitle' => ({required Object name}) => 'Zapłata: ${name}',
			'inbox.title' => 'Do przejrzenia',
			'inbox.subtitle' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, zero: 'Nic nie czeka', one: '${n} wiadomość z e-maila Domownika', few: '${n} wiadomości z e-maila Domownika', many: '${n} wiadomości z e-maila Domownika', other: '${n} wiadomości z e-maila Domownika', ), 
			'inbox.empty' => 'Pusto. Faktury i e-paragony przesłane na adres Domownika pojawią się tutaj do zatwierdzenia.',
			'inbox.addressTitle' => 'E-mail Domownika',
			'inbox.addressHint' => 'Przekazuj tu faktury, e-paragony i polisy. Przyjmujemy maile od Was i od zaufanych nadawców z ustawień.',
			'inbox.addressMissing' => 'Adres pojawi się, gdy będziesz online i serwer będzie miał skonfigurowaną skrzynkę.',
			'inbox.copied' => 'Skopiowano adres',
			'inbox.from' => ({required Object sender, required Object day}) => 'Od ${sender} · ${day}',
			'inbox.due' => ({required Object day}) => 'termin ${day}',
			'inbox.kinds.invoice' => 'Faktura',
			'inbox.kinds.receipt' => 'Paragon',
			'inbox.kinds.document' => 'Dokument',
			'inbox.kinds.unknown' => 'Wiadomość',
			'inbox.saveExpense' => 'Jako wydatek',
			'inbox.saveDeadline' => 'Do sejfu',
			'inbox.dismiss' => 'Odrzuć',
			'inbox.dismissed' => 'Odrzucono wiadomość',
			'inbox.trusted.title' => 'Zaufani nadawcy',
			'inbox.trusted.hint' => 'Poza Wami. Wpisz adres (faktury@dostawca.pl) albo całą domenę (@pge.pl).',
			'inbox.trusted.add' => 'Dodaj',
			'inbox.trusted.placeholder' => 'adres lub @domena',
			'inbox.trusted.remove' => ({required Object sender}) => 'Usuń ${sender}',
			'inbox.trusted.invalid' => 'To nie wygląda na adres ani domenę.',
			'inbox.trusted.failed' => 'Nie udało się zapisać. Potrzebny jest internet.',
			'inbox.trusted.none' => 'Na razie tylko Wasze adresy.',
			'medicine.title' => 'Apteczka',
			'medicine.subtitleDiabetes' => ({required Object name}) => '${name} · leczenie cukrzycy',
			'medicine.subtitleShared' => 'Cukrzyca i pozostałe leki',
			'medicine.tabs.diabetes' => 'Cukrzyca',
			'medicine.tabs.medicines' => ({required Object n}) => 'Pozostałe leki · ${n}',
			'medicine.add' => 'Dodaj',
			'medicine.next.title' => 'Następny wykup',
			'medicine.next.detail' => ({required Object name, required Object day}) => '${name}, ${day}.',
			'medicine.next.detailEarliest' => ({required Object name, required Object day, required Object earliest}) => '${name}, ${day}. Można iść do apteki już od ${earliest}.',
			'medicine.next.record' => 'Zapisz wykup',
			'medicine.next.history' => 'Historia dla lekarza',
			'medicine.next.noneTitle' => 'Brak zaplanowanego wykupu',
			'medicine.next.noneHint' => 'Zapisz wykup, a apka wyliczy, kiedy iść po następny.',
			'medicine.prescription.ending' => ({required Object name, required Object when}) => '${name}: zlecenie kończy się ${when}',
			'medicine.prescription.ended' => ({required Object name}) => '${name}: zlecenie już się skończyło',
			'medicine.prescription.hint' => ({required Object day}) => 'Umów wizytę po nowe przed ${day}',
			'medicine.prescription.hintEnded' => 'Umów wizytę po nowe',
			'medicine.supplies.title' => 'Zapasy',
			'medicine.supplies.empty' => 'Dodaj insulinę, sensory, paski albo igły. Apka przypilnuje zleceń, wykupów i ważności partii.',
			'medicine.supplies.batch' => ({required Object date}) => 'partia do ${date}',
			'medicine.supplies.nextPurchase' => ({required Object when}) => 'wykup ${when}',
			'medicine.supplies.presets.insulin' => 'Insulina',
			'medicine.supplies.presets.sensors' => 'Sensory',
			'medicine.supplies.presets.strips' => 'Paski do glukometru',
			'medicine.supplies.presets.lancets' => 'Lancety',
			'medicine.supplies.presets.needles' => 'Igły do penów',
			'medicine.supplies.presets.infusionSets' => 'Zestawy infuzyjne',
			'medicine.supplies.presets.patches' => 'Plastry',
			'medicine.supplies.stock' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} w zapasie', few: '${n} w zapasie', many: '${n} w zapasie', other: '${n} w zapasie', ), 
			'medicine.supplies.change' => ({required Object when}) => 'wymiana ${when}',
			'medicine.supplies.changeOverdue' => 'wymiana po terminie',
			'medicine.supplies.short' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: 'Skończy się ${n} dzień przed wykupem', few: 'Skończy się ${n} dni przed wykupem', many: 'Skończy się ${n} dni przed wykupem', other: 'Skończy się ${n} dnia przed wykupem', ), 
			'medicine.supplies.tooFew' => 'za mało',
			'medicine.supplies.used' => 'Otwarte nowe',
			'medicine.supplies.usedSaved' => ({required Object name}) => '${name}: zapisano nową sztukę',
			'medicine.medicines.searchHint' => 'Szukaj po nazwie, substancji, notatce',
			'medicine.medicines.empty' => 'Apteczka jest pusta. Dodaj leki z datą ważności, a apka przypomni, zanim się przeterminują.',
			'medicine.medicines.noResults' => 'Nic nie pasuje do wyszukiwania.',
			'medicine.medicines.expiredTitle' => 'Przeterminowane',
			'medicine.medicines.expiredHint' => 'Przeterminowane leki oddaje się do pojemnika w aptece.',
			'medicine.medicines.validTitle' => 'Leki',
			'medicine.medicines.expiresOn' => ({required Object date}) => 'ważny do ${date}',
			'medicine.medicines.expired' => 'przeterminowany',
			'medicine.medicines.runningOut' => 'Kończy się',
			'medicine.medicines.addedToList' => ({required Object name}) => '${name} na liście zakupów',
			'medicine.sheet.newMedicine' => 'Nowy lek',
			'medicine.sheet.newSupply' => 'Nowy sprzęt cukrzycowy',
			'medicine.sheet.editTitle' => 'Edycja',
			'medicine.sheet.kindLabel' => 'Dział',
			'medicine.sheet.nameLabel' => 'Nazwa',
			'medicine.sheet.nameHint' => 'tak jak na opakowaniu',
			'medicine.sheet.substanceLabel' => 'Substancja czynna',
			'medicine.sheet.substanceHint' => 'np. paracetamol',
			'medicine.sheet.strengthLabel' => 'Postać i moc',
			'medicine.sheet.strengthHint' => 'np. tabletki 500 mg',
			'medicine.sheet.quantityLabel' => 'Ilość',
			'medicine.sheet.quantityHint' => 'np. 2 opakowania',
			'medicine.sheet.locationLabel' => 'Miejsce',
			'medicine.sheet.locationHint' => 'np. lodówka, szafka w łazience',
			'medicine.sheet.whoLabel' => 'Dla kogo',
			'medicine.sheet.notesLabel' => 'Na co, notatka',
			'medicine.sheet.notesHint' => 'np. na gorączkę',
			'medicine.sheet.expiresLabel' => 'Ważny do',
			'medicine.sheet.batchLabel' => 'Partia ważna do',
			'medicine.sheet.prescriptionLabel' => 'Recepta albo zlecenie ważne do',
			'medicine.sheet.earliestLabel' => 'Kolejny wykup najwcześniej od',
			'medicine.sheet.noDosage' => 'Apka nie podpowiada dawkowania. Zawsze według zaleceń lekarza i ulotki.',
			'medicine.sheet.stockLabel' => 'W zapasie',
			'medicine.sheet.stockHint' => 'np. 4',
			'medicine.sheet.wearDaysLabel' => 'Jedna sztuka na dni',
			'medicine.sheet.wearDaysHint' => 'np. 14 dla sensora',
			'medicine.sheet.countError' => 'Wpisz liczbę sztuk albo dni',
			'medicine.sheet.scan' => 'Zeskanuj opakowanie',
			'medicine.sheet.scanCheck' => 'Odczytano opakowanie. Sprawdź nazwę i datę ważności.',
			'medicine.sheet.scanNothing' => 'Nie udało się odczytać opakowania. Wpisz dane ręcznie.',
			'medicine.purchase.title' => 'Zapisz wykup',
			'medicine.purchase.itemLabel' => 'Co',
			'medicine.purchase.dateLabel' => 'Kiedy',
			'medicine.purchase.coverageLabel' => 'Na jak długo wystarczy',
			'medicine.purchase.months' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} miesiąc', few: '${n} miesiące', many: '${n} miesięcy', other: '${n} miesiąca', ), 
			'medicine.purchase.quantityLabel' => 'Ile kupione',
			'medicine.purchase.quantityHint' => 'np. 3 opakowania',
			'medicine.purchase.saved' => ({required Object day}) => 'Zapisano wykup, następny ${day}',
			'medicine.purchase.noSupplies' => 'Najpierw dodaj sprzęt cukrzycowy.',
			'medicine.purchase.unitsLabel' => 'Ile sztuk do zapasu',
			'medicine.purchase.unitsHint' => 'np. 6 sensorów',
			'medicine.history.title' => 'Historia wykupów i zużycia',
			'medicine.history.empty' => 'Jeszcze nie ma wykupów ani zużycia.',
			'medicine.history.coverage' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: 'na ${n} dzień', few: 'na ${n} dni', many: 'na ${n} dni', other: 'na ${n} dnia', ), 
			'medicine.history.used' => 'otwarte nowe',
			'medicine.review.button' => 'Przegląd apteczki',
			'medicine.review.title' => 'Przegląd apteczki',
			'medicine.review.hint' => 'Przejrzyj każdy lek. Przeterminowane oddaje się do pojemnika w aptece.',
			'medicine.review.progress' => ({required Object done, required Object all}) => 'Przejrzane: ${done} z ${all}',
			'medicine.review.keep' => 'Zostaje',
			'medicine.review.discard' => 'Wyrzucony',
			'more.title' => 'Więcej',
			'more.modules.recipes' => 'Przepisy',
			'more.modules.medicine' => 'Apteczka',
			_ => null,
		} ?? switch (path) {
			'more.modules.deadlines' => 'Sejf terminów',
			'more.modules.charges' => 'Stałe opłaty',
			'more.modules.report' => 'Raport miesiąca',
			'more.modules.inbox' => 'Do przejrzenia',
			'more.modules.settings' => 'Ustawienia',
			'more.inboxBadge' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} do przejrzenia', few: '${n} do przejrzenia', many: '${n} do przejrzenia', other: '${n} do przejrzenia', ), 
			'onboarding.title' => 'Onboarding',
			'onboarding.step' => ({required Object current, required Object count}) => 'Krok ${current} z ${count}',
			'onboarding.next' => 'Dalej',
			'onboarding.done' => 'Gotowe',
			'onboarding.myNameLabel' => 'Jak masz na imię?',
			'onboarding.myNameHint' => 'Szymon',
			'onboarding.error' => 'Nie udało się. Do tego kroku potrzebny jest internet, spróbuj jeszcze raz.',
			'onboarding.household.title' => 'Wasz wspólny dom w jednej apce',
			'onboarding.household.subtitle' => 'Przepisy, zakupy, apteczka, terminy i rozliczenia. Działa też bez zasięgu.',
			'onboarding.household.nameLabel' => 'Jak nazwiecie gospodarstwo?',
			'onboarding.household.nameHint' => 'Dom na Krzykach',
			'onboarding.household.create' => 'Załóż gospodarstwo',
			'onboarding.household.haveCode' => 'Mam kod zaproszenia',
			'onboarding.join.title' => 'Dołącz do gospodarstwa',
			'onboarding.join.subtitle' => 'Wpisz kod, który dostałeś od drugiej osoby.',
			'onboarding.join.codeLabel' => 'Kod zaproszenia',
			'onboarding.join.codeHint' => 'K7Q2PX',
			'onboarding.join.join' => 'Dołącz',
			'onboarding.join.back' => 'Załóż nowe gospodarstwo',
			'onboarding.invite.title' => 'Zaproś drugą osobę',
			'onboarding.invite.subtitle' => 'Wyślij jej ten kod. Po zalogowaniu wybierze „Mam kod zaproszenia”.',
			'onboarding.invite.codeLabel' => 'Kod zaproszenia',
			'onboarding.invite.copy' => 'Kopiuj kod',
			'onboarding.invite.retry' => 'Spróbuj jeszcze raz',
			'onboarding.invite.validity' => 'Kod działa przez 7 dni. Nowy wygenerujesz w ustawieniach.',
			'onboarding.calendars.title' => 'Kalendarze',
			'onboarding.calendars.subtitle' => 'Wasze kalendarze Google i wspólny kalendarz „Dom”.',
			'onboarding.calendars.later' => 'Połączenie z Google podłączysz w ustawieniach. Do tego czasu wydarzenia i terminy zapisują się w Domowniku.',
			'onboarding.cookidoo.title' => 'Cookidoo',
			'onboarding.cookidoo.subtitle' => 'Składniki z Cookidoo same trafią na listę zakupów.',
			'onboarding.cookidoo.later' => 'Konto Cookidoo podasz w ustawieniach, jedno na gospodarstwo. Lista zakupów działa bez niego.',
			'onboarding.ratio.title' => 'Jak dzielicie wspólne wydatki?',
			'onboarding.ratio.subtitle' => 'Pierwsza liczba to Twój udział. Zmienisz to później od wybranego miesiąca.',
			'onboarding.ratio.hint' => 'Wyjątki dla kategorii i pojedynczych wydatków ustawisz przy wydatkach.',
			'recipes.title' => 'Przepisy',
			'recipes.searchHint' => 'Szukaj po nazwie, składniku albo tagu',
			'recipes.favorites' => 'Ulubione',
			'recipes.add' => 'Dodaj przepis',
			'recipes.empty' => 'Nie macie jeszcze przepisów. Dodajcie pierwszy, a jego składniki jednym ruchem trafią na listę.',
			'recipes.noResults' => 'Nic nie pasuje do wyszukiwania.',
			'recipes.minutes' => ({required Object n}) => '${n} min',
			'recipes.servings' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} porcja', few: '${n} porcje', many: '${n} porcji', other: '${n} porcji', ), 
			'recipes.cooked' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: 'robiony ${n} raz', few: 'robiony ${n} razy', many: 'robiony ${n} razy', other: 'robiony ${n} razy', ), 
			'recipes.lastCooked' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, zero: 'ostatnio dziś', one: 'ostatnio wczoraj', few: 'ostatnio ${n} dni temu', many: 'ostatnio ${n} dni temu', other: 'ostatnio ${n} dnia temu', ), 
			'recipes.neverCooked' => 'jeszcze nie robiony',
			'recipes.ingredients' => 'Składniki',
			'recipes.steps' => 'Kroki',
			'recipes.notes' => 'Notatka',
			'recipes.ratings' => 'Oceny',
			'recipes.rating' => ({required Object name, required Object rating}) => '${name} ${rating}/5',
			'recipes.onList' => 'na liście',
			'recipes.missing' => 'brak',
			'recipes.markMissingHint' => 'Dotknij składnika, którego brakuje w domu.',
			'recipes.addMissing' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: 'Dodaj ${n} brakujący do listy', few: 'Dodaj ${n} brakujące do listy', many: 'Dodaj ${n} brakujących do listy', other: 'Dodaj ${n} brakującego do listy', ), 
			'recipes.addedToList' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: 'Dodano ${n} składnik do listy', few: 'Dodano ${n} składniki do listy', many: 'Dodano ${n} składników do listy', other: 'Dodano ${n} składnika do listy', ), 
			'recipes.cook' => 'Gotuj',
			'recipes.favorite' => 'Dodaj do ulubionych',
			'recipes.unfavorite' => 'Usuń z ulubionych',
			'recipes.lessServings' => 'Mniej porcji',
			'recipes.moreServings' => 'Więcej porcji',
			'recipes.notFound' => 'Tego przepisu już nie ma.',
			'recipes.edit.newTitle' => 'Nowy przepis',
			'recipes.edit.editTitle' => 'Edytuj przepis',
			'recipes.edit.titleLabel' => 'Nazwa',
			'recipes.edit.titleHint' => 'np. Żurek z jajkiem',
			'recipes.edit.servingsLabel' => 'Porcje',
			'recipes.edit.minutesLabel' => 'Czas (min)',
			'recipes.edit.sourceLabel' => 'Źródło',
			'recipes.edit.sourceHint' => 'np. od mamy, Kwestia Smaku',
			'recipes.edit.sourceUrlLabel' => 'Link',
			'recipes.edit.tagsLabel' => 'Tagi',
			'recipes.edit.tagsHint' => 'obiad, szybkie, Thermomix',
			'recipes.edit.ingredientsLabel' => 'Składniki, każdy w osobnej linii',
			'recipes.edit.ingredientsHint' => '300 g białej kiełbasy\n2 szt. cebuli\nSos:\n1 łyżka miodu',
			'recipes.edit.stepsLabel' => 'Kroki, każdy w osobnej linii',
			'recipes.edit.stepsHint' => 'Cebulę podsmaż na maśle.\nZalej wodą i gotuj 20 minut.',
			'recipes.edit.notesLabel' => 'Notatka',
			'recipes.edit.notesHint' => 'np. dać mniej soli',
			'recipes.edit.deleteRecipe' => 'Usuń przepis',
			'recipes.edit.import.title' => 'Przepis z internetu',
			'recipes.edit.import.hint' => 'Wklej link do przepisu',
			'recipes.edit.import.button' => 'Uzupełnij z linku',
			'recipes.edit.import.invalidUrl' => 'To nie wygląda na link do strony.',
			'recipes.edit.import.notFound' => 'Na tej stronie nie ma przepisu, który umiem odczytać.',
			'recipes.edit.import.unreachable' => 'Nie udało się otworzyć tej strony.',
			'recipes.edit.import.offline' => 'Do pobrania przepisu potrzebny jest internet.',
			'recipes.edit.photo' => 'Przepis ze zdjęcia',
			'recipes.cooking.stepOf' => ({required Object current, required Object total}) => 'Krok ${current} z ${total}',
			'recipes.cooking.next' => 'Dalej',
			'recipes.cooking.previous' => 'Wstecz',
			'recipes.cooking.startTimer' => 'Start minutnika',
			'recipes.cooking.stopTimer' => 'Zatrzymaj',
			'recipes.cooking.timerDone' => 'Czas minął',
			'recipes.cooking.finish' => 'Gotowe, oceń danie',
			'recipes.cooking.rateTitle' => 'Jak wyszło?',
			'recipes.cooking.rateStar' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} gwiazdka', few: '${n} gwiazdki', many: '${n} gwiazdek', other: '${n} gwiazdki', ), 
			'recipes.cooking.saveCooked' => 'Zapisz, że gotowaliśmy',
			'reminders.channel' => 'Przypomnienia',
			'reminders.channelDescription' => 'Terminy, recepty, wykupy, leki i rozliczenie miesiąca',
			'reminders.deadline' => ({required Object when, required Object day}) => 'Termin ${when}, ${day}',
			'reminders.expiry' => ({required Object day}) => 'Ważny do ${day}. Sprawdź apteczkę.',
			'reminders.prescriptionTitle' => ({required Object name}) => '${name}: kończy się zlecenie',
			'reminders.prescription' => ({required Object day}) => 'Umów wizytę po nowe przed ${day}.',
			'reminders.purchaseTitle' => ({required Object name, required Object when}) => '${name}: wykup ${when}',
			'reminders.purchase' => 'Zapisz wykup w apteczce, a apka wyliczy następny.',
			'reminders.changeTitle' => ({required Object name}) => '${name}: dziś wymiana',
			'reminders.change' => 'Po założeniu nowej stuknij „Otwarte nowe”.',
			'reminders.settlementTitle' => ({required Object month}) => 'Czas rozliczyć: ${month}',
			'reminders.settlement' => 'Saldo i przelew czekają w wydatkach.',
			'reminders.reviewTitle' => 'Przegląd apteczki',
			'reminders.review' => 'Sprawdź daty ważności. Przeterminowane leki oddaje się do pojemnika w aptece.',
			'reminders.sundayTitle' => 'W niedzielę sklepy są zamknięte',
			'reminders.sunday' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: 'Na liście zakupów jest ${n} pozycja.', few: 'Na liście zakupów są ${n} pozycje.', many: 'Na liście zakupów jest ${n} pozycji.', other: 'Na liście zakupów jest ${n} pozycji.', ), 
			'reminders.actions.done' => 'Załatwione',
			'reminders.actions.snooze' => 'Przypomnij jutro',
			'reminders.tasksChannel' => 'Zadania',
			'reminders.tasksChannelDescription' => 'Zadania i prośby od drugiej osoby',
			'reminders.taskForYou' => ({required Object name}) => '${name}: nowe zadanie dla Ciebie',
			'reminders.suggestion.complete' => ({required Object name}) => '${name} prosi o odhaczenie zadania',
			'reminders.suggestion.delete' => ({required Object name}) => '${name} prosi o usunięcie zadania',
			'reminders.suggestion.moveToShared' => ({required Object name}) => '${name} prosi o przeniesienie zadania na wspólną listę',
			'reports.title' => 'Raport miesiąca',
			'reports.subtitle' => ({required Object month}) => '${month}',
			'reports.total' => 'Wydane razem',
			'reports.vsPrevious' => ({required Object change}) => '${change} względem poprzedniego miesiąca',
			'reports.sameAsPrevious' => 'Tyle samo co w poprzednim miesiącu',
			'reports.noPrevious' => 'Brak danych z poprzedniego miesiąca',
			'reports.split.title' => 'Wspólne i osobiste',
			'reports.split.shared' => 'Wspólne',
			'reports.split.joint' => 'Ze wspólnego konta',
			'reports.split.personal' => ({required Object name}) => 'Osobiste: ${name}',
			'reports.categories' => 'Kategorie',
			'reports.stores' => 'Sklepy',
			'reports.storeCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} wydatek', few: '${n} wydatki', many: '${n} wydatków', other: '${n} wydatku', ), 
			'reports.changes.title' => 'Co się zmieniło',
			'reports.changes.up' => ({required Object category, required Object amount}) => 'Więcej: ${category} (+${amount})',
			'reports.changes.down' => ({required Object category, required Object amount}) => 'Mniej: ${category} (−${amount})',
			'reports.changes.none' => 'Bez większych zmian.',
			'reports.settlement.title' => 'Rozliczenie',
			'reports.settlement.settled' => 'Jesteście rozliczeni',
			'reports.settlement.transfer' => ({required Object from, required Object to, required Object amount}) => '${from} → ${to}: ${amount}',
			'reports.settlement.open' => 'Miesiąc jeszcze otwarty',
			'reports.settlement.closed' => 'Zamknięte',
			'reports.settlement.transferred' => 'Przelew zrobiony',
			'reports.settlement.notTransferred' => 'Przelew jeszcze nie',
			'reports.settlement.openButton' => 'Otwórz rozliczenie',
			'reports.home.title' => 'Z domu',
			'reports.home.deadlines' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, zero: 'Żaden termin nie został załatwiony', one: 'Załatwiony ${n} termin', few: 'Załatwione ${n} terminy', many: 'Załatwionych ${n} terminów', other: 'Załatwione ${n} terminu', ), 
			'reports.home.medicines' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, zero: 'Żadnemu lekowi nie kończy się ważność', one: '${n} lekowi kończy się ważność', few: '${n} lekom kończy się ważność', many: '${n} lekom kończy się ważność', other: '${n} leku kończy się ważność', ), 
			'reports.home.recipe' => ({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: 'Najczęściej gotowane: ${name} (${n} raz)', few: 'Najczęściej gotowane: ${name} (${n} razy)', many: 'Najczęściej gotowane: ${name} (${n} razy)', other: 'Najczęściej gotowane: ${name} (${n} razy)', ), 
			'search.title' => 'Szukaj',
			'search.button' => 'Szukaj w Domowniku',
			'search.hint' => 'Przepis, lek, termin, zadanie, wydatek…',
			'search.start' => 'Wpisz co najmniej dwie litery',
			'search.empty' => 'Nic nie znaleziono',
			'search.ingredient' => ({required Object name}) => 'składnik: ${name}',
			'search.done' => 'zrobione',
			'search.kinds.recipes' => 'Przepisy',
			'search.kinds.medicines' => 'Apteczka',
			'search.kinds.deadlines' => 'Terminy',
			'search.kinds.tasks' => 'Zadania',
			'search.kinds.expenses' => 'Wydatki',
			'settings.title' => 'Ustawienia',
			'settings.appearance.title' => 'Wygląd',
			'settings.appearance.themeSystem' => 'Jak system',
			'settings.appearance.themeLight' => 'Jasny',
			'settings.appearance.themeDark' => 'Ciemny',
			'settings.language.title' => 'Język',
			'settings.language.device' => 'Jak telefon',
			'settings.language.pl' => 'Polski',
			'settings.language.en' => 'English',
			'settings.household.title' => 'Gospodarstwo',
			'settings.household.newInvite' => 'Nowy kod zaproszenia',
			'settings.household.inviteError' => 'Do kodu potrzebny jest internet.',
			'settings.household.waitingForPartner' => 'Druga osoba jeszcze nie dołączyła.',
			'settings.household.ratio' => 'Podział wspólnych wydatków',
			'settings.household.changeRatio' => 'Zmień',
			'settings.connections' => 'Połączenia',
			'settings.board.title' => 'Tryb tablicy',
			'settings.board.hint' => 'Ekran Dziś na całym ekranie, np. na tablecie w przedpokoju. Ekran nie gaśnie.',
			'settings.board.open' => 'Włącz tryb tablicy',
			'settings.export.title' => 'Eksport danych',
			'settings.export.hint' => 'Wszystko w jednym pliku ZIP: dane w JSON oraz zdjęcia i PDF-y. Wydatki osobiste drugiej osoby zostają poza eksportem.',
			'settings.export.button' => 'Eksportuj wszystko',
			'settings.export.working' => ({required Object done, required Object total}) => 'Pakuję pliki: ${done} z ${total}',
			'settings.export.failed' => 'Nie udało się przygotować eksportu.',
			'settings.export.fileName' => ({required Object date}) => 'domownik-${date}.zip',
			'settings.export.readme' => 'Eksport Domownika.\n\ndata/*.json - każda tabela jako lista rekordów JSON (kwoty w groszach, daty w UTC).\nfiles/ - zdjęcia i PDF-y, w ścieżkach z pola storagePath w data/attachments.json.\nmanifest.json - data eksportu, liczba rekordów i plików, pliki, których nie udało się pobrać.\n',
			'settings.signOut' => 'Wyloguj',
			'settlement.title' => 'Rozliczenie',
			'settlement.subtitle' => ({required Object month, required Object ratio}) => '${month} · proporcja ${ratio}',
			'settlement.transfer' => ({required Object from, required Object to}) => 'Przelew: ${from} → ${to}',
			'settlement.settled' => 'Jesteście rozliczeni',
			'settlement.closed' => ({required Object day}) => 'Zamknięte ${day}',
			'settlement.transferred' => ({required Object day}) => 'Przelew zrobiony ${day}',
			'settlement.notTransferred' => 'Przelew jeszcze nie',
			'settlement.changedAfterClosing' => ({required Object amount, required Object month}) => 'Po zamknięciu wydatki zmieniły saldo o ${amount}. Różnica przejdzie do rozliczenia za ${month} jako korekta.',
			'settlement.review' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: 'Do przejrzenia: ${n} możliwy duplikat', few: 'Do przejrzenia: ${n} możliwe duplikaty', many: 'Do przejrzenia: ${n} możliwych duplikatów', other: 'Do przejrzenia: ${n} możliwego duplikatu', ), 
			'settlement.steps.title' => 'Krok po kroku',
			'settlement.steps.paid' => 'Zapłacone wspólne',
			'settlement.steps.share' => ({required Object ratio}) => 'Udział ${ratio}',
			'settlement.steps.shareMixed' => 'Udział',
			'settlement.steps.difference' => 'Różnica',
			'settlement.steps.forOther' => 'Za drugą osobę',
			'settlement.steps.balance' => 'Saldo',
			'settlement.steps.hint' => ({required Object amount}) => 'Wspólne razem ${amount}. Stuknij liczbę, żeby zobaczyć wydatki, z których powstała.',
			'settlement.steps.correction' => 'Korekty z poprzednich miesięcy',
			'settlement.categories.title' => 'Wspólne według kategorii',
			'settlement.categories.mixed' => 'różnie',
			'settlement.categories.joint' => 'Wspólne konto, poza saldem',
			'settlement.empty' => 'W tym miesiącu nie ma wspólnych wydatków do rozliczenia.',
			'settlement.close' => 'Zamknij miesiąc',
			'settlement.closedMessage' => ({required Object month}) => 'Zamknięto rozliczenie: ${month}',
			'settlement.markTransferred' => 'Przelew zrobiony',
			'settlement.unmarkTransferred' => 'Cofnij oznaczenie przelewu',
			'settlement.reopen' => 'Otwórz ponownie',
			'settlement.reopenedMessage' => ({required Object month}) => 'Otwarto ponownie: ${month}',
			'settlement.expensesOf' => ({required Object label, required Object name}) => '${label}: ${name}',
			'settlement.export.title' => ({required Object month}) => 'Rozliczenie: ${month}',
			'settlement.export.date' => 'Data',
			'settlement.export.what' => 'Co',
			'settlement.export.store' => 'Sklep',
			'settlement.export.category' => 'Kategoria',
			'settlement.export.payer' => 'Kto zapłacił',
			'settlement.export.split' => 'Podział',
			'settlement.export.amount' => 'Kwota',
			'settlement.export.share' => ({required Object name}) => 'Udział: ${name}',
			'settlement.export.joint' => 'Wspólne konto',
			'settlement.export.splitShared' => 'wspólne',
			'settlement.export.splitOnly' => ({required Object name}) => 'tylko ${name}',
			'settlement.export.splitCustom' => 'inaczej',
			'settlement.export.splitItems' => 'po pozycjach',
			'settlement.export.paid' => 'Zapłacone wspólne (P)',
			'settlement.export.shareOfShared' => 'Udział we wspólnych (U)',
			'settlement.export.forOther' => 'Za drugą osobę (Z)',
			'settlement.export.balance' => 'Saldo',
			'settlement.export.button' => 'Eksportuj do arkusza',
			'settlement.export.fileName' => ({required Object month}) => 'domownik-rozliczenie-${month}.xlsx',
			'settlement.export.range' => 'Eksportuj kilka miesięcy',
			'settlement.export.rangeTitle' => 'Eksport do arkusza',
			'settlement.export.from' => 'Od',
			'settlement.export.to' => 'Do',
			'settlement.export.month' => 'Miesiąc',
			'settlement.export.monthsTitle' => ({required Object from, required Object to}) => 'Miesiące ${from} – ${to}',
			'settlement.export.correction' => 'Korekty',
			'settlement.export.status' => 'Status',
			'settlement.export.statusClosed' => 'zamknięte',
			'settlement.export.statusOpen' => 'otwarte',
			'settlement.export.rangeFileName' => ({required Object from, required Object to}) => 'domownik-rozliczenie-${from}-${to}.xlsx',
			'settlement.export.create' => 'Eksportuj',
			'settlement.qr.button' => 'Kod przelewu',
			'settlement.qr.account' => 'Numer konta',
			'settlement.qr.accountHint' => '26 cyfr',
			'settlement.qr.name' => 'Odbiorca',
			'settlement.qr.blik' => 'Telefon do BLIK-a',
			'settlement.qr.blikHint' => 'opcjonalnie',
			'settlement.qr.missing' => 'Wpisz 26 cyfr numeru konta i imię odbiorcy, a pojawi się kod do zeskanowania w banku.',
			'settlement.qr.save' => 'Zapamiętaj na tym telefonie',
			'settlement.qr.saved' => 'Zapisano dane do przelewu',
			'settlement.qr.copyBlik' => 'Kopiuj numer BLIK',
			'settlement.request.button' => 'Wyślij prośbę o przelew',
			'settlement.request.message' => ({required Object month, required Object from, required Object to, required Object amount}) => '${month}: przelew ${from} → ${to}, ${amount}. Rozliczenie jest w Domowniku.',
			'settlement.approve' => 'Zatwierdzam saldo',
			'settlement.withdraw' => 'Cofnij zatwierdzenie',
			'settlement.approval.waiting' => ({required Object name}) => 'Czeka na zatwierdzenie: ${name}',
			'settlement.approval.approved' => ({required Object name}) => '${name}: zatwierdzone',
			'settlement.approval.stale' => ({required Object name, required Object amount}) => '${name} zatwierdza ${amount}, ale saldo się zmieniło',
			'settlement.approval.both' => 'Oboje zatwierdziliście saldo. Zamknijcie miesiąc.',
			'settlement.openReport' => 'Raport miesiąca',
			'shopping.title' => 'Lista zakupów',
			'shopping.summary' => ({required Object toBuy, required Object checked}) => '${toBuy} do kupienia · ${checked} odhaczone',
			'shopping.quickAddHint' => 'Dodaj produkt, np. 2 l mleka',
			'shopping.quickAddLabel' => 'Dodaj produkt',
			'shopping.storeOrderHint' => 'Kolejność działów jak na Waszej trasie',
			'shopping.noStore' => 'Dodaj sklep',
			'shopping.noStoreHint' => 'Ustaw kolejność działów jak na Waszej trasie',
			'shopping.checkedSection' => 'Odhaczone',
			'shopping.checkedBy' => ({required Object name}) => 'odhaczył(a) ${name}',
			'shopping.addReceipt' => 'Dodaj paragon',
			'shopping.clearChecked' => 'Wyczyść odhaczone',
			'shopping.cleared' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: 'Usunięto ${n} produkt', few: 'Usunięto ${n} produkty', many: 'Usunięto ${n} produktów', other: 'Usunięto ${n} produktu', ), 
			'shopping.empty' => 'Lista jest pusta. Dopisz coś powyżej albo dodaj składniki z przepisu.',
			'shopping.recipes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} przepis', few: '${n} przepisy', many: '${n} przepisów', other: '${n} przepisu', ), 
			'shopping.itemCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} pozycja', few: '${n} pozycje', many: '${n} pozycji', other: '${n} pozycji', ), 
			'shopping.sources.manual' => 'ręcznie',
			'shopping.sources.recipe' => 'przepis',
			'shopping.sources.cookidoo' => 'Cookidoo',
			'shopping.sources.medicine' => 'apteczka',
			'shopping.sections.vegetables' => 'Warzywa i owoce',
			'shopping.sections.bakery' => 'Pieczywo',
			'shopping.sections.dairy' => 'Nabiał',
			'shopping.sections.meat' => 'Mięso i ryby',
			'shopping.sections.dry' => 'Produkty suche',
			'shopping.sections.frozen' => 'Mrożonki',
			'shopping.sections.drinks' => 'Napoje',
			'shopping.sections.sweets' => 'Słodycze i przekąski',
			'shopping.sections.household' => 'Chemia',
			'shopping.sections.cosmetics' => 'Kosmetyki',
			'shopping.sections.pharmacy' => 'Apteka',
			'shopping.sections.other' => 'Inne',
			'shopping.stores.title' => 'Sklepy',
			'shopping.stores.newStore' => 'Nowy sklep',
			'shopping.stores.nameLabel' => 'Nazwa sklepu',
			'shopping.stores.nameHint' => 'np. Biedronka, Kromera',
			'shopping.stores.orderTitle' => 'Kolejność działów',
			'shopping.stores.orderHint' => 'Przeciągnij działy w kolejności, w jakiej je mijacie.',
			'shopping.stores.deleteStore' => 'Usuń sklep',
			'shopping.item.title' => 'Produkt',
			'shopping.item.nameLabel' => 'Nazwa',
			'shopping.item.quantityLabel' => 'Ilość',
			'shopping.item.unitLabel' => 'Jednostka',
			'shopping.item.sectionLabel' => 'Dział',
			'shopping.item.addedBy' => ({required Object name}) => 'Dodał(a) ${name}',
			'shopping.cookidoo.title' => 'Cookidoo',
			'shopping.cookidoo.hint' => 'Przepisy z listy zakupów Cookidoo trafiają na Waszą listę, a odhaczenia wracają do Cookidoo. Jedno konto na dom. Hasło idzie tylko do Vorwerk, nie zapisujemy go. To nieoficjalne połączenie: gdy Vorwerk coś zmieni, lista działa dalej bez Cookidoo.',
			'shopping.cookidoo.email' => 'E-mail w Cookidoo',
			'shopping.cookidoo.password' => 'Hasło',
			'shopping.cookidoo.connect' => 'Połącz',
			'shopping.cookidoo.connected' => ({required Object email}) => 'Połączono jako ${email}',
			'shopping.cookidoo.pushAdditional' => 'Wysyłaj też ręcznie dopisane rzeczy do „dodatkowych zakupów”',
			'shopping.cookidoo.syncNow' => 'Synchronizuj teraz',
			'shopping.cookidoo.disconnect' => 'Odłącz',
			'shopping.cookidoo.offline' => 'Cookidoo: brak połączenia',
			'shopping.cookidoo.needsInternet' => 'Do połączenia z Cookidoo potrzebny jest internet.',
			'shopping.cookidoo.errors.signInFailed' => 'Cookidoo nie przyjęło logowania. Sprawdź e-mail i hasło albo połącz ponownie.',
			'shopping.cookidoo.errors.unreachable' => 'Cookidoo teraz nie odpowiada. Lista działa dalej, spróbujemy później.',
			'shopping.cookidoo.errors.notConnected' => 'Konto Cookidoo nie jest połączone.',
			'shopping.cookidoo.errors.notMember' => 'Nie masz dostępu do tego domu.',
			'shortcuts.actions.receipt' => 'Dodaj paragon',
			'shortcuts.actions.shopping' => 'Lista zakupów',
			'shortcuts.actions.expense' => 'Nowy wydatek',
			'shortcuts.widgets.shopping' => 'Lista zakupów',
			'shortcuts.widgets.shoppingEmpty' => 'Wszystko kupione',
			'shortcuts.widgets.more' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: 'i jeszcze ${n} pozycja', few: 'i jeszcze ${n} pozycje', many: 'i jeszcze ${n} pozycji', other: 'i jeszcze ${n} pozycji', ), 
			'shortcuts.widgets.tasks' => 'Zadania na dziś',
			'shortcuts.widgets.tasksEmpty' => 'Na dziś nic',
			'shortcuts.widgets.overdue' => 'zaległe',
			'shortcuts.widgets.supplies' => 'Sprzęt cukrzycowy',
			'shortcuts.widgets.suppliesEmpty' => 'Brak zaplanowanych wykupów',
			'shortcuts.widgets.purchase' => ({required Object when}) => 'wykup ${when}',
			'shortcuts.widgets.balance' => ({required Object month}) => 'Saldo: ${month}',
			'shortcuts.widgets.deadlines' => 'Najbliższe terminy',
			'shortcuts.widgets.deadlinesEmpty' => 'Nic w sejfie',
			'shortcuts.widgets.newExpense' => 'Nowy wydatek',
			'shortcuts.share.sender' => 'Udostępnione z telefonu',
			'shortcuts.share.saved' => 'Dodano do „Do przejrzenia”',
			'shortcuts.share.failed' => 'Nie udało się zapisać udostępnionego pliku',
			'shortcuts.voice.added' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: 'Dodano ${n} pozycję do listy', few: 'Dodano ${n} pozycje do listy', many: 'Dodano ${n} pozycji do listy', other: 'Dodano ${n} pozycji do listy', ), 
			'today.title' => 'Dziś',
			'today.modules.recipes' => 'Przepisy',
			'today.modules.recipesStatus' => 'Baza przepisów',
			'today.modules.deadlines' => 'Terminy',
			'today.modules.deadlinesEmpty' => 'Nic w sejfie',
			'today.modules.medicine' => 'Apteczka',
			'today.modules.medicineEmpty' => 'Leki i sprzęt cukrzycowy',
			'today.modules.medicineExpired' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} przeterminowany', few: '${n} przeterminowane', many: '${n} przeterminowanych', other: '${n} przeterminowanego', ), 
			'today.modules.medicinePurchase' => ({required Object when}) => 'wykup ${when}',
			'today.modules.shopping' => 'Lista zakupów',
			'today.modules.shoppingEmpty' => 'Lista jest pusta',
			'today.modules.shoppingCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${n} pozycja', few: '${n} pozycje', many: '${n} pozycji', other: '${n} pozycji', ), 
			'today.date' => ({required Object weekday, required Object day}) => '${weekday}, ${day}',
			'today.balance.settled' => 'Jesteście rozliczeni',
			'today.balance.owesYou' => ({required Object name}) => '${name} oddaje Ci',
			'today.balance.youOwe' => ({required Object name}) => 'Oddajesz: ${name}',
			'today.balance.monthSoFar' => ({required num n, required Object month}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('pl'))(n, one: '${month} do dziś · ${n} wydatek', few: '${month} do dziś · ${n} wydatki', many: '${month} do dziś · ${n} wydatków', other: '${month} do dziś · ${n} wydatku', ), 
			'today.balance.open' => 'Rozpiska',
			'today.sync.synced' => 'zsynchronizowano',
			'today.sync.pending' => 'synchronizuję',
			'today.sync.offline' => 'offline',
			'today.report.title' => ({required Object month}) => 'Raport za ${month}',
			'today.report.hint' => 'Wydatki, kategorie i rozliczenie',
			'today.board.exit' => 'Zamknij tryb tablicy',
			_ => null,
		};
	}
}
