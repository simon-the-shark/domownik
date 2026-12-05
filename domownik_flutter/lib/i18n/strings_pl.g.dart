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
	late final Translations$calendar$pl calendar = Translations$calendar$pl.internal(_root);
	late final Translations$common$pl common = Translations$common$pl.internal(_root);
	late final Translations$expenses$pl expenses = Translations$expenses$pl.internal(_root);
	late final Translations$more$pl more = Translations$more$pl.internal(_root);
	late final Translations$shopping$pl shopping = Translations$shopping$pl.internal(_root);
	late final Translations$today$pl today = Translations$today$pl.internal(_root);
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
	String get deleted => 'Usunięto „{name}”';

	late final Translations$common$tabs$pl tabs = Translations$common$tabs$pl.internal(_root);

	/// pl: 'Aparat'
	String get camera => 'Aparat';

	/// pl: 'Wstecz'
	String get back => 'Wstecz';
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

/// The flat map containing all translations for locale <pl>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on Translations {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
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
			'common.deleted' => 'Usunięto „{name}”',
			'common.tabs.today' => 'Dziś',
			'common.tabs.shopping' => 'Zakupy',
			'common.tabs.calendar' => 'Kalendarz',
			'common.tabs.expenses' => 'Wydatki',
			'common.tabs.more' => 'Więcej',
			'common.camera' => 'Aparat',
			'common.back' => 'Wstecz',
			'expenses.title' => 'Wydatki',
			'more.title' => 'Więcej',
			'more.appearance' => 'Wygląd',
			'more.themeSystem' => 'Jak system',
			'more.themeLight' => 'Jasny',
			'more.themeDark' => 'Ciemny',
			'shopping.title' => 'Lista zakupów',
			'today.title' => 'Dziś',
			_ => null,
		};
	}
}
