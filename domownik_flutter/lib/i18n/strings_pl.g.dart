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

// Path: shopping
class Translations$shopping$pl {
	Translations$shopping$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Lista zakupów'
	String get title => 'Lista zakupów';
}

// Path: today
class Translations$today$pl {
	Translations$today$pl.internal(this._root);

	final Translations _root; // ignore: unused_field

	// Translations

	/// pl: 'Dziś'
	String get title => 'Dziś';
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
			'shopping.title' => 'Lista zakupów',
			'today.title' => 'Dziś',
			_ => null,
		};
	}
}
