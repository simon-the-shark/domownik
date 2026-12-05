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
	late final Translations$common$pl common = Translations$common$pl.internal(_root);
	late final Translations$expenses$pl expenses = Translations$expenses$pl.internal(_root);
	late final Translations$more$pl more = Translations$more$pl.internal(_root);
	late final Translations$onboarding$pl onboarding = Translations$onboarding$pl.internal(_root);
	late final Translations$recipes$pl recipes = Translations$recipes$pl.internal(_root);
	late final Translations$shopping$pl shopping = Translations$shopping$pl.internal(_root);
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
}

// Path: calendar
class Translations$calendar$pl {
	Translations$calendar$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Kalendarz'
	String get title => 'Kalendarz';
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
}

// Path: expenses
class Translations$expenses$pl {
	Translations$expenses$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Wydatki'
	String get title => 'Wydatki';
}

// Path: more
class Translations$more$pl {
	Translations$more$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Więcej'
	String get title => 'Więcej';

	/// pl: 'Wygląd'
	String get appearance => 'Wygląd';

	/// pl: 'Jak system'
	String get themeSystem => 'Jak system';

	/// pl: 'Jasny'
	String get themeLight => 'Jasny';

	/// pl: 'Ciemny'
	String get themeDark => 'Ciemny';

	/// pl: 'Gospodarstwo'
	String get household => 'Gospodarstwo';

	/// pl: 'Kod zaproszenia'
	String get inviteCode => 'Kod zaproszenia';

	/// pl: 'Nowy kod zaproszenia'
	String get newInvite => 'Nowy kod zaproszenia';

	/// pl: 'Do kodu potrzebny jest internet.'
	String get inviteError => 'Do kodu potrzebny jest internet.';

	/// pl: 'Druga osoba jeszcze nie dołączyła.'
	String get waitingForPartner => 'Druga osoba jeszcze nie dołączyła.';

	/// pl: 'Wyloguj'
	String get signOut => 'Wyloguj';

	/// pl: 'Podział wspólnych wydatków'
	String get ratio => 'Podział wspólnych wydatków';

	/// pl: 'Kopiuj'
	String get copy => 'Kopiuj';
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
}

// Path: today
class Translations$today$pl {
	Translations$today$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Dziś'
	String get title => 'Dziś';

	late final Translations$today$modules$pl modules = Translations$today$modules$pl.internal(_root);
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

// Path: today.modules
class Translations$today$modules$pl {
	Translations$today$modules$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Przepisy'
	String get recipes => 'Przepisy';

	/// pl: 'Baza przepisów'
	String get recipesStatus => 'Baza przepisów';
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
			'calendar.title' => 'Kalendarz',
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
			'common.loadError' => 'Nie udało się wczytać danych.',
			'expenses.title' => 'Wydatki',
			'more.title' => 'Więcej',
			'more.appearance' => 'Wygląd',
			'more.themeSystem' => 'Jak system',
			'more.themeLight' => 'Jasny',
			'more.themeDark' => 'Ciemny',
			'more.household' => 'Gospodarstwo',
			'more.inviteCode' => 'Kod zaproszenia',
			'more.newInvite' => 'Nowy kod zaproszenia',
			'more.inviteError' => 'Do kodu potrzebny jest internet.',
			'more.waitingForPartner' => 'Druga osoba jeszcze nie dołączyła.',
			'more.signOut' => 'Wyloguj',
			'more.ratio' => 'Podział wspólnych wydatków',
			'more.copy' => 'Kopiuj',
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
			'today.title' => 'Dziś',
			'today.modules.recipes' => 'Przepisy',
			'today.modules.recipesStatus' => 'Baza przepisów',
			_ => null,
		};
	}
}
