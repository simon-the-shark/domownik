///
/// Generated file. Do not edit.
///
// coverage:ignore-file
// ignore_for_file: type=lint, unused_import
// dart format off

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:slang/generated.dart';
import 'strings.g.dart';

// Path: <root>
class TranslationsEn extends Translations with BaseTranslations<AppLocale, Translations> {
	/// You can call this constructor and build your own translation instance of this locale.
	/// Constructing via the enum [AppLocale.build] is preferred.
	TranslationsEn({Map<String, Node>? overrides, PluralResolver? cardinalResolver, PluralResolver? ordinalResolver, TranslationMetadata<AppLocale, Translations>? meta})
		: assert(overrides == null, 'Set "translation_overrides: true" in order to enable this feature.'),
		  _meta = meta ?? TranslationMetadata(
		    locale: AppLocale.en,
		    overrides: overrides ?? {},
		    cardinalResolver: cardinalResolver,
		    ordinalResolver: ordinalResolver,
		  ),
		  super(cardinalResolver: cardinalResolver, ordinalResolver: ordinalResolver) {
		_meta.setFlatMapFunction(_flatMapFunction);
	}

	/// Metadata for the translations of <en>.
	final TranslationMetadata<AppLocale, Translations> _meta;
	@override TranslationMetadata<AppLocale, Translations> get $meta => _meta;

	/// Access flat map
	@override dynamic operator[](String key) => _meta.getTranslation(key) ?? super[key];

	late final TranslationsEn _root = this; // ignore: unused_field

	@override 
	TranslationsEn $copyWith({TranslationMetadata<AppLocale, Translations>? meta}) => TranslationsEn(meta: meta ?? this.$meta);

	// Translations
	@override late final _Translations$calendar$en calendar = _Translations$calendar$en._(_root);
	@override late final _Translations$common$en common = _Translations$common$en._(_root);
	@override late final _Translations$expenses$en expenses = _Translations$expenses$en._(_root);
	@override late final _Translations$more$en more = _Translations$more$en._(_root);
	@override late final _Translations$shopping$en shopping = _Translations$shopping$en._(_root);
	@override late final _Translations$today$en today = _Translations$today$en._(_root);
}

// Path: calendar
class _Translations$calendar$en extends Translations$calendar$pl {
	_Translations$calendar$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Calendar';
}

// Path: common
class _Translations$common$en extends Translations$common$pl {
	_Translations$common$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get appName => 'Domownik';
	@override String get notFound => 'This page doesn\'t exist';
	@override String get undo => 'Undo';
	@override String get close => 'Close';
	@override String get save => 'Save';
	@override String get cancel => 'Cancel';
	@override String get add => 'Add';
	@override String get delete => 'Delete';
	@override String get edit => 'Edit';
	@override String get deleted => 'Deleted “{name}”';
	@override late final _Translations$common$tabs$en tabs = _Translations$common$tabs$en._(_root);
	@override String get camera => 'Camera';
	@override String get back => 'Back';
}

// Path: expenses
class _Translations$expenses$en extends Translations$expenses$pl {
	_Translations$expenses$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Expenses';
}

// Path: more
class _Translations$more$en extends Translations$more$pl {
	_Translations$more$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'More';
	@override String get appearance => 'Appearance';
	@override String get themeSystem => 'System';
	@override String get themeLight => 'Light';
	@override String get themeDark => 'Dark';
}

// Path: shopping
class _Translations$shopping$en extends Translations$shopping$pl {
	_Translations$shopping$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Shopping list';
}

// Path: today
class _Translations$today$en extends Translations$today$pl {
	_Translations$today$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Today';
}

// Path: common.tabs
class _Translations$common$tabs$en extends Translations$common$tabs$pl {
	_Translations$common$tabs$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get today => 'Today';
	@override String get shopping => 'Shopping';
	@override String get calendar => 'Calendar';
	@override String get expenses => 'Expenses';
	@override String get more => 'More';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'calendar.title' => 'Calendar',
			'common.appName' => 'Domownik',
			'common.notFound' => 'This page doesn\'t exist',
			'common.undo' => 'Undo',
			'common.close' => 'Close',
			'common.save' => 'Save',
			'common.cancel' => 'Cancel',
			'common.add' => 'Add',
			'common.delete' => 'Delete',
			'common.edit' => 'Edit',
			'common.deleted' => 'Deleted “{name}”',
			'common.tabs.today' => 'Today',
			'common.tabs.shopping' => 'Shopping',
			'common.tabs.calendar' => 'Calendar',
			'common.tabs.expenses' => 'Expenses',
			'common.tabs.more' => 'More',
			'common.camera' => 'Camera',
			'common.back' => 'Back',
			'expenses.title' => 'Expenses',
			'more.title' => 'More',
			'more.appearance' => 'Appearance',
			'more.themeSystem' => 'System',
			'more.themeLight' => 'Light',
			'more.themeDark' => 'Dark',
			'shopping.title' => 'Shopping list',
			'today.title' => 'Today',
			_ => null,
		};
	}
}
