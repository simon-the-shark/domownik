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
	@override late final _Translations$auth$en auth = _Translations$auth$en._(_root);
	@override late final _Translations$calendar$en calendar = _Translations$calendar$en._(_root);
	@override late final _Translations$camera$en camera = _Translations$camera$en._(_root);
	@override late final _Translations$common$en common = _Translations$common$en._(_root);
	@override late final _Translations$deadlines$en deadlines = _Translations$deadlines$en._(_root);
	@override late final _Translations$expenses$en expenses = _Translations$expenses$en._(_root);
	@override late final _Translations$inbox$en inbox = _Translations$inbox$en._(_root);
	@override late final _Translations$medicine$en medicine = _Translations$medicine$en._(_root);
	@override late final _Translations$more$en more = _Translations$more$en._(_root);
	@override late final _Translations$onboarding$en onboarding = _Translations$onboarding$en._(_root);
	@override late final _Translations$recipes$en recipes = _Translations$recipes$en._(_root);
	@override late final _Translations$reminders$en reminders = _Translations$reminders$en._(_root);
	@override late final _Translations$reports$en reports = _Translations$reports$en._(_root);
	@override late final _Translations$search$en search = _Translations$search$en._(_root);
	@override late final _Translations$settings$en settings = _Translations$settings$en._(_root);
	@override late final _Translations$settlement$en settlement = _Translations$settlement$en._(_root);
	@override late final _Translations$shopping$en shopping = _Translations$shopping$en._(_root);
	@override late final _Translations$shortcuts$en shortcuts = _Translations$shortcuts$en._(_root);
	@override late final _Translations$today$en today = _Translations$today$en._(_root);
}

// Path: auth
class _Translations$auth$en extends Translations$auth$pl {
	_Translations$auth$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Domownik';
	@override String get subtitle => 'Sign in to start';
	@override String get emailLabel => 'Your e-mail';
	@override String get emailHint => 'ola@example.com';
	@override String get sendCode => 'Send code';
	@override String get codeLabel => 'Code from the e-mail';
	@override String codeSent({required Object email}) => 'We sent a code to ${email}';
	@override String get signIn => 'Sign in';
	@override String get newAccount => 'You don\'t have an account yet. We\'ll create one for this address.';
	@override String get createAccount => 'Create account';
	@override String get changeEmail => 'Change address';
	@override String get error => 'That didn\'t work. Check your connection and try again.';
	@override String get google => 'Continue with Google';
}

// Path: calendar
class _Translations$calendar$en extends Translations$calendar$pl {
	_Translations$calendar$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Calendar & tasks';
	@override String subtitle({required Object monthYear, required Object week}) => '${monthYear} · ${week}';
	@override String get previousWeek => 'Previous week';
	@override String get nextWeek => 'Next week';
	@override String get addEvent => 'Add event';
	@override String get nothingThisDay => 'Nothing on this day.';
	@override String get allDay => 'all day';
	@override String until({required Object time}) => 'until ${time}';
	@override String get home => 'Home';
	@override String calendarOf({required Object name}) => '${name}\'s calendar';
	@override String get taskBadge => 'task';
	@override late final _Translations$calendar$event$en event = _Translations$calendar$event$en._(_root);
	@override late final _Translations$calendar$tasks$en tasks = _Translations$calendar$tasks$en._(_root);
	@override late final _Translations$calendar$today$en today = _Translations$calendar$today$en._(_root);
	@override late final _Translations$calendar$medicine$en medicine = _Translations$calendar$medicine$en._(_root);
	@override late final _Translations$calendar$google$en google = _Translations$calendar$google$en._(_root);
}

// Path: camera
class _Translations$camera$en extends Translations$camera$pl {
	_Translations$camera$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Photo';
	@override String get reading => 'Reading the photo…';
	@override String get question => 'What\'s in the photo?';
	@override String get again => 'Take the photo again';
	@override late final _Translations$camera$kinds$en kinds = _Translations$camera$kinds$en._(_root);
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
	@override String deleted({required Object name}) => 'Deleted “${name}”';
	@override late final _Translations$common$tabs$en tabs = _Translations$common$tabs$en._(_root);
	@override String get camera => 'Camera';
	@override String get back => 'Back';
	@override late final _Translations$common$validation$en validation = _Translations$common$validation$en._(_root);
	@override String get loadError => 'Couldn\'t load the data.';
	@override late final _Translations$common$dates$en dates = _Translations$common$dates$en._(_root);
	@override late final _Translations$common$deadlineTypes$en deadlineTypes = _Translations$common$deadlineTypes$en._(_root);
	@override String inDays({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'today',
		one: 'tomorrow',
		other: 'in ${n} days',
	);
	@override String daysAgo({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} day ago',
		other: '${n} days ago',
	);
	@override late final _Translations$common$attachments$en attachments = _Translations$common$attachments$en._(_root);
	@override String get shared => 'shared';
	@override String money({required Object amount}) => 'PLN ${amount}';
	@override late final _Translations$common$expenseCategories$en expenseCategories = _Translations$common$expenseCategories$en._(_root);
	@override String get copy => 'Copy';
}

// Path: deadlines
class _Translations$deadlines$en extends Translations$deadlines$pl {
	_Translations$deadlines$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Deadline safe';
	@override String subtitle({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'None active · shown in the Home calendar',
		one: '${n} active · shown in the Home calendar',
		other: '${n} active · shown in the Home calendar',
	);
	@override String get add => 'Add deadline';
	@override String get empty => 'The safe is empty. Add insurance, car inspection, IDs and warranties, and they\'ll show up in the calendar.';
	@override late final _Translations$deadlines$groups$en groups = _Translations$deadlines$groups$en._(_root);
	@override String get overdue => 'overdue';
	@override String get done => 'Done';
	@override String doneNext({required Object day}) => 'Done, next one: ${day}';
	@override late final _Translations$deadlines$repeat$en repeat = _Translations$deadlines$repeat$en._(_root);
	@override late final _Translations$deadlines$templates$en templates = _Translations$deadlines$templates$en._(_root);
	@override late final _Translations$deadlines$sheet$en sheet = _Translations$deadlines$sheet$en._(_root);
	@override late final _Translations$deadlines$reminders$en reminders = _Translations$deadlines$reminders$en._(_root);
	@override late final _Translations$deadlines$deletedInGoogle$en deletedInGoogle = _Translations$deadlines$deletedInGoogle$en._(_root);
}

// Path: expenses
class _Translations$expenses$en extends Translations$expenses$pl {
	_Translations$expenses$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Expenses';
	@override String monthTotal({required Object month, required Object amount}) => '${month} · total ${amount}';
	@override String get add => 'Add expense';
	@override String get empty => 'Nothing this month yet. Add a receipt or a quick entry.';
	@override late final _Translations$expenses$personal$en personal = _Translations$expenses$personal$en._(_root);
	@override late final _Translations$expenses$balance$en balance = _Translations$expenses$balance$en._(_root);
	@override late final _Translations$expenses$due$en due = _Translations$expenses$due$en._(_root);
	@override late final _Translations$expenses$row$en row = _Translations$expenses$row$en._(_root);
	@override late final _Translations$expenses$edit$en edit = _Translations$expenses$edit$en._(_root);
	@override late final _Translations$expenses$charges$en charges = _Translations$expenses$charges$en._(_root);
	@override late final _Translations$expenses$ratios$en ratios = _Translations$expenses$ratios$en._(_root);
	@override late final _Translations$expenses$lines$en lines = _Translations$expenses$lines$en._(_root);
	@override late final _Translations$expenses$scan$en scan = _Translations$expenses$scan$en._(_root);
	@override late final _Translations$expenses$currency$en currency = _Translations$expenses$currency$en._(_root);
	@override late final _Translations$expenses$inbox$en inbox = _Translations$expenses$inbox$en._(_root);
}

// Path: inbox
class _Translations$inbox$en extends Translations$inbox$pl {
	_Translations$inbox$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'To review';
	@override String subtitle({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'Nothing waiting',
		one: '${n} message from the Domownik e-mail',
		other: '${n} messages from the Domownik e-mail',
	);
	@override String get empty => 'Empty. Invoices and e-receipts sent to the Domownik address show up here for approval.';
	@override String get addressTitle => 'Domownik e-mail';
	@override String get addressHint => 'Forward invoices, e-receipts and policies here. Mail from the two of you and from trusted senders in the settings gets in.';
	@override String get addressMissing => 'The address shows up when you are online and the server has a mailbox configured.';
	@override String get copied => 'Address copied';
	@override String from({required Object sender, required Object day}) => 'From ${sender} · ${day}';
	@override String due({required Object day}) => 'due ${day}';
	@override late final _Translations$inbox$kinds$en kinds = _Translations$inbox$kinds$en._(_root);
	@override String get saveExpense => 'As expense';
	@override String get saveDeadline => 'To the safe';
	@override String get dismiss => 'Dismiss';
	@override String get dismissed => 'Message dismissed';
	@override late final _Translations$inbox$trusted$en trusted = _Translations$inbox$trusted$en._(_root);
}

// Path: medicine
class _Translations$medicine$en extends Translations$medicine$pl {
	_Translations$medicine$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Medicine cabinet';
	@override String subtitleDiabetes({required Object name}) => '${name} · diabetes care';
	@override String get subtitleShared => 'Diabetes and other medicines';
	@override late final _Translations$medicine$tabs$en tabs = _Translations$medicine$tabs$en._(_root);
	@override String get add => 'Add';
	@override late final _Translations$medicine$next$en next = _Translations$medicine$next$en._(_root);
	@override late final _Translations$medicine$prescription$en prescription = _Translations$medicine$prescription$en._(_root);
	@override late final _Translations$medicine$supplies$en supplies = _Translations$medicine$supplies$en._(_root);
	@override late final _Translations$medicine$medicines$en medicines = _Translations$medicine$medicines$en._(_root);
	@override late final _Translations$medicine$sheet$en sheet = _Translations$medicine$sheet$en._(_root);
	@override late final _Translations$medicine$purchase$en purchase = _Translations$medicine$purchase$en._(_root);
	@override late final _Translations$medicine$history$en history = _Translations$medicine$history$en._(_root);
	@override late final _Translations$medicine$review$en review = _Translations$medicine$review$en._(_root);
}

// Path: more
class _Translations$more$en extends Translations$more$pl {
	_Translations$more$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'More';
	@override late final _Translations$more$modules$en modules = _Translations$more$modules$en._(_root);
	@override String inboxBadge({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} to review',
		other: '${n} to review',
	);
}

// Path: onboarding
class _Translations$onboarding$en extends Translations$onboarding$pl {
	_Translations$onboarding$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Onboarding';
	@override String step({required Object current, required Object count}) => 'Step ${current} of ${count}';
	@override String get next => 'Next';
	@override String get done => 'Done';
	@override String get myNameLabel => 'What\'s your name?';
	@override String get myNameHint => 'Sam';
	@override String get error => 'That didn\'t work. This step needs the internet, try again.';
	@override late final _Translations$onboarding$household$en household = _Translations$onboarding$household$en._(_root);
	@override late final _Translations$onboarding$join$en join = _Translations$onboarding$join$en._(_root);
	@override late final _Translations$onboarding$invite$en invite = _Translations$onboarding$invite$en._(_root);
	@override late final _Translations$onboarding$calendars$en calendars = _Translations$onboarding$calendars$en._(_root);
	@override late final _Translations$onboarding$cookidoo$en cookidoo = _Translations$onboarding$cookidoo$en._(_root);
	@override late final _Translations$onboarding$ratio$en ratio = _Translations$onboarding$ratio$en._(_root);
}

// Path: recipes
class _Translations$recipes$en extends Translations$recipes$pl {
	_Translations$recipes$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Recipes';
	@override String get searchHint => 'Search by name, ingredient or tag';
	@override String get favorites => 'Favourites';
	@override String get add => 'Add recipe';
	@override String get empty => 'No recipes yet. Add the first one and send its ingredients to the list in one tap.';
	@override String get noResults => 'Nothing matches your search.';
	@override String minutes({required Object n}) => '${n} min';
	@override String servings({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} serving',
		other: '${n} servings',
	);
	@override String cooked({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'cooked once',
		other: 'cooked ${n} times',
	);
	@override String lastCooked({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'last today',
		one: 'last yesterday',
		other: 'last ${n} days ago',
	);
	@override String get neverCooked => 'not cooked yet';
	@override String get ingredients => 'Ingredients';
	@override String get steps => 'Steps';
	@override String get notes => 'Note';
	@override String get ratings => 'Ratings';
	@override String rating({required Object name, required Object rating}) => '${name} ${rating}/5';
	@override String get onList => 'on the list';
	@override String get missing => 'missing';
	@override String get markMissingHint => 'Tap an ingredient you don\'t have at home.';
	@override String addMissing({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Add ${n} missing item to the list',
		other: 'Add ${n} missing items to the list',
	);
	@override String addedToList({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Added ${n} ingredient to the list',
		other: 'Added ${n} ingredients to the list',
	);
	@override String get cook => 'Cook';
	@override String get favorite => 'Add to favourites';
	@override String get unfavorite => 'Remove from favourites';
	@override String get lessServings => 'Fewer servings';
	@override String get moreServings => 'More servings';
	@override String get notFound => 'This recipe no longer exists.';
	@override late final _Translations$recipes$edit$en edit = _Translations$recipes$edit$en._(_root);
	@override late final _Translations$recipes$cooking$en cooking = _Translations$recipes$cooking$en._(_root);
}

// Path: reminders
class _Translations$reminders$en extends Translations$reminders$pl {
	_Translations$reminders$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get channel => 'Reminders';
	@override String get channelDescription => 'Deadlines, prescriptions, purchases, medicines and settling the month';
	@override String deadline({required Object when, required Object day}) => 'Due ${when}, ${day}';
	@override String expiry({required Object day}) => 'Expires on ${day}. Check the cabinet.';
	@override String prescriptionTitle({required Object name}) => '${name}: prescription ending';
	@override String prescription({required Object day}) => 'Book a visit for a new one before ${day}.';
	@override String purchaseTitle({required Object name, required Object when}) => '${name}: purchase ${when}';
	@override String get purchase => 'Record the purchase in the cabinet and the app works out the next one.';
	@override String changeTitle({required Object name}) => '${name}: change today';
	@override String get change => 'After putting on a new one, tap “Opened a new one”.';
	@override String settlementTitle({required Object month}) => 'Time to settle: ${month}';
	@override String get settlement => 'The balance and the transfer are waiting in expenses.';
	@override String get reviewTitle => 'Medicine cabinet review';
	@override String get review => 'Check the expiry dates. Expired medicines go to the collection box at a pharmacy.';
	@override String get sundayTitle => 'Shops are closed on Sunday';
	@override String sunday({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'There is ${n} item on the shopping list.',
		other: 'There are ${n} items on the shopping list.',
	);
	@override late final _Translations$reminders$actions$en actions = _Translations$reminders$actions$en._(_root);
	@override String get tasksChannel => 'Tasks';
	@override String get tasksChannelDescription => 'Tasks and requests from the other person';
	@override String taskForYou({required Object name}) => '${name}: a new task for you';
	@override late final _Translations$reminders$suggestion$en suggestion = _Translations$reminders$suggestion$en._(_root);
}

// Path: reports
class _Translations$reports$en extends Translations$reports$pl {
	_Translations$reports$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Monthly report';
	@override String subtitle({required Object month}) => '${month}';
	@override String get total => 'Spent in total';
	@override String vsPrevious({required Object change}) => '${change} compared with the month before';
	@override String get sameAsPrevious => 'The same as the month before';
	@override String get noPrevious => 'No data from the month before';
	@override late final _Translations$reports$split$en split = _Translations$reports$split$en._(_root);
	@override String get categories => 'Categories';
	@override String get stores => 'Stores';
	@override String storeCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} expense',
		other: '${n} expenses',
	);
	@override late final _Translations$reports$changes$en changes = _Translations$reports$changes$en._(_root);
	@override late final _Translations$reports$settlement$en settlement = _Translations$reports$settlement$en._(_root);
	@override late final _Translations$reports$home$en home = _Translations$reports$home$en._(_root);
}

// Path: search
class _Translations$search$en extends Translations$search$pl {
	_Translations$search$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Search';
	@override String get button => 'Search Domownik';
	@override String get hint => 'Recipe, medicine, deadline, task, expense…';
	@override String get start => 'Type at least two letters';
	@override String get empty => 'Nothing found';
	@override String ingredient({required Object name}) => 'ingredient: ${name}';
	@override String get done => 'done';
	@override late final _Translations$search$kinds$en kinds = _Translations$search$kinds$en._(_root);
}

// Path: settings
class _Translations$settings$en extends Translations$settings$pl {
	_Translations$settings$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Settings';
	@override late final _Translations$settings$appearance$en appearance = _Translations$settings$appearance$en._(_root);
	@override late final _Translations$settings$language$en language = _Translations$settings$language$en._(_root);
	@override late final _Translations$settings$household$en household = _Translations$settings$household$en._(_root);
	@override String get connections => 'Connections';
	@override late final _Translations$settings$board$en board = _Translations$settings$board$en._(_root);
	@override late final _Translations$settings$export$en export = _Translations$settings$export$en._(_root);
	@override String get signOut => 'Sign out';
}

// Path: settlement
class _Translations$settlement$en extends Translations$settlement$pl {
	_Translations$settlement$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Settlement';
	@override String subtitle({required Object month, required Object ratio}) => '${month} · ratio ${ratio}';
	@override String transfer({required Object from, required Object to}) => 'Transfer: ${from} → ${to}';
	@override String get settled => 'You are settled';
	@override String closed({required Object day}) => 'Closed ${day}';
	@override String transferred({required Object day}) => 'Transferred ${day}';
	@override String get notTransferred => 'Not transferred yet';
	@override String changedAfterClosing({required Object amount, required Object month}) => 'After closing, the expenses changed the balance by ${amount}. The difference goes to the ${month} settlement as a correction.';
	@override String review({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'To review: ${n} possible duplicate',
		other: 'To review: ${n} possible duplicates',
	);
	@override late final _Translations$settlement$steps$en steps = _Translations$settlement$steps$en._(_root);
	@override late final _Translations$settlement$categories$en categories = _Translations$settlement$categories$en._(_root);
	@override String get empty => 'No shared expenses to settle this month.';
	@override String get close => 'Close the month';
	@override String closedMessage({required Object month}) => 'Settlement closed: ${month}';
	@override String get markTransferred => 'Transfer done';
	@override String get unmarkTransferred => 'Undo transfer done';
	@override String get reopen => 'Reopen';
	@override String reopenedMessage({required Object month}) => 'Reopened: ${month}';
	@override String expensesOf({required Object label, required Object name}) => '${label}: ${name}';
	@override late final _Translations$settlement$export$en export = _Translations$settlement$export$en._(_root);
	@override late final _Translations$settlement$qr$en qr = _Translations$settlement$qr$en._(_root);
	@override late final _Translations$settlement$request$en request = _Translations$settlement$request$en._(_root);
	@override String get approve => 'Approve the balance';
	@override String get withdraw => 'Withdraw approval';
	@override late final _Translations$settlement$approval$en approval = _Translations$settlement$approval$en._(_root);
	@override String get openReport => 'Monthly report';
}

// Path: shopping
class _Translations$shopping$en extends Translations$shopping$pl {
	_Translations$shopping$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Shopping list';
	@override String summary({required Object toBuy, required Object checked}) => '${toBuy} to buy · ${checked} checked';
	@override String get quickAddHint => 'Add an item, e.g. 2 l milk';
	@override String get quickAddLabel => 'Add an item';
	@override String get storeOrderHint => 'Sections in the order of your route';
	@override String get noStore => 'Add a store';
	@override String get noStoreHint => 'Set the sections in the order of your route';
	@override String get checkedSection => 'Checked';
	@override String checkedBy({required Object name}) => 'checked by ${name}';
	@override String get addReceipt => 'Add receipt';
	@override String get clearChecked => 'Clear checked';
	@override String cleared({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Removed ${n} item',
		other: 'Removed ${n} items',
	);
	@override String get empty => 'The list is empty. Add something above or add ingredients from a recipe.';
	@override String recipes({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} recipe',
		other: '${n} recipes',
	);
	@override String itemCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} item',
		other: '${n} items',
	);
	@override late final _Translations$shopping$sources$en sources = _Translations$shopping$sources$en._(_root);
	@override late final _Translations$shopping$sections$en sections = _Translations$shopping$sections$en._(_root);
	@override late final _Translations$shopping$stores$en stores = _Translations$shopping$stores$en._(_root);
	@override late final _Translations$shopping$item$en item = _Translations$shopping$item$en._(_root);
	@override late final _Translations$shopping$cookidoo$en cookidoo = _Translations$shopping$cookidoo$en._(_root);
}

// Path: shortcuts
class _Translations$shortcuts$en extends Translations$shortcuts$pl {
	_Translations$shortcuts$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override late final _Translations$shortcuts$actions$en actions = _Translations$shortcuts$actions$en._(_root);
	@override late final _Translations$shortcuts$widgets$en widgets = _Translations$shortcuts$widgets$en._(_root);
	@override late final _Translations$shortcuts$share$en share = _Translations$shortcuts$share$en._(_root);
	@override late final _Translations$shortcuts$voice$en voice = _Translations$shortcuts$voice$en._(_root);
}

// Path: today
class _Translations$today$en extends Translations$today$pl {
	_Translations$today$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Today';
	@override late final _Translations$today$modules$en modules = _Translations$today$modules$en._(_root);
	@override String date({required Object weekday, required Object day}) => '${weekday}, ${day}';
	@override late final _Translations$today$balance$en balance = _Translations$today$balance$en._(_root);
	@override late final _Translations$today$sync$en sync = _Translations$today$sync$en._(_root);
	@override late final _Translations$today$report$en report = _Translations$today$report$en._(_root);
	@override late final _Translations$today$board$en board = _Translations$today$board$en._(_root);
}

// Path: calendar.event
class _Translations$calendar$event$en extends Translations$calendar$event$pl {
	_Translations$calendar$event$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get newTitle => 'New event';
	@override String get editTitle => 'Event';
	@override String get titleLabel => 'What';
	@override String get titleHint => 'e.g. Furniture delivery';
	@override String get dayLabel => 'Day';
	@override String get allDayLabel => 'All day';
	@override String get startLabel => 'From';
	@override String get endLabel => 'To';
	@override String get placeLabel => 'Where';
	@override String get notesLabel => 'Note';
	@override String get whoLabel => 'Whose';
	@override String get endBeforeStart => 'The end must be after the start';
	@override String get busy => 'Busy';
	@override String get scopeOne => 'Only this day';
	@override String get scopeSeries => 'Whole series';
	@override String get repeatLabel => 'Repeats';
	@override late final _Translations$calendar$event$repeat$en repeat = _Translations$calendar$event$repeat$en._(_root);
	@override String get conflictOk => 'Got it';
	@override String get skipOccurrence => 'Delete only this day';
}

// Path: calendar.tasks
class _Translations$calendar$tasks$en extends Translations$calendar$tasks$pl {
	_Translations$calendar$tasks$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Tasks';
	@override String get mine => 'Mine';
	@override String partner({required Object name}) => '${name}';
	@override String get shared => 'Shared';
	@override String get addHint => 'Add a task';
	@override String get empty => 'Empty. Add something above.';
	@override String get take => 'I\'ll do it';
	@override String due({required Object day}) => 'by ${day}';
	@override String overdue({required Object day}) => 'overdue: ${day}';
	@override late final _Translations$calendar$tasks$repeat$en repeat = _Translations$calendar$tasks$repeat$en._(_root);
	@override late final _Translations$calendar$tasks$pending$en pending = _Translations$calendar$tasks$pending$en._(_root);
	@override late final _Translations$calendar$tasks$request$en request = _Translations$calendar$tasks$request$en._(_root);
	@override String get accept => 'Accept';
	@override String get reject => 'Reject';
	@override String requestSent({required Object name}) => 'Request sent to ${name}';
	@override String get done => 'Done';
	@override String doneBy({required Object name}) => 'done by ${name}';
	@override late final _Translations$calendar$tasks$sheet$en sheet = _Translations$calendar$tasks$sheet$en._(_root);
	@override String get dueToday => 'today';
	@override String get dueTomorrow => 'tomorrow';
	@override String dueWeekday({required Object weekday}) => 'by ${weekday}';
	@override List<String> get weekdaysUntil => [
		'Monday',
		'Tuesday',
		'Wednesday',
		'Thursday',
		'Friday',
		'Saturday',
		'Sunday',
	];
}

// Path: calendar.today
class _Translations$calendar$today$en extends Translations$calendar$today$pl {
	_Translations$calendar$today$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'On the calendar';
	@override String get week => 'Week';
	@override String get tasksTitle => 'Today\'s tasks';
	@override String tasksCount({required Object done, required Object all}) => '${done} of ${all}';
}

// Path: calendar.medicine
class _Translations$calendar$medicine$en extends Translations$calendar$medicine$pl {
	_Translations$calendar$medicine$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String purchase({required Object name}) => '${name}: purchase';
	@override String prescriptionEnds({required Object name}) => '${name}: prescription ends';
	@override String get detail => 'Medicine cabinet · Home';
}

// Path: calendar.google
class _Translations$calendar$google$en extends Translations$calendar$google$pl {
	_Translations$calendar$google$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String overwritten({required Object parts}) => 'Google overwrote your change: ${parts}';
	@override late final _Translations$calendar$google$parts$en parts = _Translations$calendar$google$parts$en._(_root);
	@override String get title => 'Google Calendar';
	@override String get hint => 'Your events and the shared "Dom" calendar in both directions. "Dom" is created on the account of the person who set up the household and shared with the other person once they connect theirs. Deadlines from the safe go to "Dom" as all-day events. Each of you connects your own account on your own phone.';
	@override String get unavailable => 'Google sign-in isn\'t configured in this build of the app.';
	@override String get connect => 'Connect Google';
	@override String connected({required Object email}) => 'Connected: ${email}';
	@override String get connectedNoEmail => 'Connected to Google';
	@override String get syncing => 'Syncing…';
	@override String lastSync({required Object time}) => 'Last at ${time}';
	@override String get syncNow => 'Sync now';
	@override String get reconnect => 'Sign in again';
	@override String get disconnect => 'Disconnect';
	@override late final _Translations$calendar$google$errors$en errors = _Translations$calendar$google$errors$en._(_root);
}

// Path: camera.kinds
class _Translations$camera$kinds$en extends Translations$camera$kinds$pl {
	_Translations$camera$kinds$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get receipt => 'Receipt';
	@override String get medicine => 'Medicine box';
	@override String get document => 'Document with a deadline (policy, inspection, ID)';
	@override String get recipe => 'Recipe';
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

// Path: common.validation
class _Translations$common$validation$en extends Translations$common$validation$pl {
	_Translations$common$validation$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get required => 'Fill in this field';
	@override String get email => 'This doesn\'t look like an e-mail address';
	@override String get number => 'Enter a number';
	@override String get time => 'Enter a time, e.g. 18:30';
	@override String get amount => 'Enter an amount, e.g. 12.50';
	@override String get dayOfMonth => 'Enter a day from 1 to 31';
}

// Path: common.dates
class _Translations$common$dates$en extends Translations$common$dates$pl {
	_Translations$common$dates$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override List<String> get months => [
		'January',
		'February',
		'March',
		'April',
		'May',
		'June',
		'July',
		'August',
		'September',
		'October',
		'November',
		'December',
	];
	@override List<String> get monthsOf => [
		'January',
		'February',
		'March',
		'April',
		'May',
		'June',
		'July',
		'August',
		'September',
		'October',
		'November',
		'December',
	];
	@override List<String> get weekdaysShort => [
		'Mon',
		'Tue',
		'Wed',
		'Thu',
		'Fri',
		'Sat',
		'Sun',
	];
	@override List<String> get weekdaysLong => [
		'Monday',
		'Tuesday',
		'Wednesday',
		'Thursday',
		'Friday',
		'Saturday',
		'Sunday',
	];
	@override String monthYear({required Object month, required Object year}) => '${month} ${year}';
	@override String dayMonth({required Object month, required Object day}) => '${month} ${day}';
	@override String dayMonthYear({required Object month, required Object day, required Object year}) => '${month} ${day}, ${year}';
	@override String week({required Object n}) => 'week ${n}';
	@override String get today => 'today';
	@override String get tomorrow => 'tomorrow';
	@override String get yesterday => 'yesterday';
	@override String get pickDate => 'Pick a date';
	@override String get previousMonth => 'Previous month';
	@override String get nextMonth => 'Next month';
	@override String get noDate => 'No date';
	@override String get clear => 'Clear';
	@override List<String> get onWeekday => [
		'on Mondays',
		'on Tuesdays',
		'on Wednesdays',
		'on Thursdays',
		'on Fridays',
		'on Saturdays',
		'on Sundays',
	];
}

// Path: common.deadlineTypes
class _Translations$common$deadlineTypes$en extends Translations$common$deadlineTypes$pl {
	_Translations$common$deadlineTypes$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get carInsurance => 'Car insurance';
	@override String get carInspection => 'Car inspection';
	@override String get idCard => 'ID card';
	@override String get passport => 'Passport';
	@override String get drivingLicence => 'Driving licence';
	@override String get warranty => 'Warranty';
	@override String get lease => 'Lease';
	@override String get internetPhone => 'Internet & phone';
	@override String get medicalCheck => 'Medical check';
	@override String get subscription => 'Subscription';
	@override String get invoice => 'Invoice';
	@override String get other => 'Other';
}

// Path: common.attachments
class _Translations$common$attachments$en extends Translations$common$attachments$pl {
	_Translations$common$attachments$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Attachments';
	@override String get addPhoto => 'Photo';
	@override String get addFile => 'PDF file';
	@override String get remove => 'Remove attachment';
	@override String get tooBig => 'That file is too big. The limit is 15 MB.';
}

// Path: common.expenseCategories
class _Translations$common$expenseCategories$en extends Translations$common$expenseCategories$pl {
	_Translations$common$expenseCategories$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get groceries => 'Groceries';
	@override String get home => 'Home';
	@override String get bills => 'Bills';
	@override String get transport => 'Transport';
	@override String get health => 'Health';
	@override String get cosmetics => 'Drugstore';
	@override String get eatingOut => 'Eating out';
	@override String get entertainment => 'Entertainment';
	@override String get clothes => 'Clothes';
	@override String get gifts => 'Gifts';
	@override String get travel => 'Travel';
	@override String get other => 'Other';
}

// Path: deadlines.groups
class _Translations$deadlines$groups$en extends Translations$deadlines$groups$pl {
	_Translations$deadlines$groups$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get week => 'Within 7 days';
	@override String get soon => 'In the next 2 months';
	@override String get later => 'Later';
}

// Path: deadlines.repeat
class _Translations$deadlines$repeat$en extends Translations$deadlines$repeat$pl {
	_Translations$deadlines$repeat$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get once => 'one-off';
	@override String get yearly => 'yearly';
	@override String get everyTwoYears => 'every 2 years';
}

// Path: deadlines.templates
class _Translations$deadlines$templates$en extends Translations$deadlines$templates$pl {
	_Translations$deadlines$templates$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Seasonal templates';
	@override String get hint => 'Add in one tap';
	@override String get badge => 'seasonal template';
	@override String get tyresSpring => 'Summer tyres';
	@override String get tyresAutumn => 'Winter tyres';
	@override String pit({required Object year}) => 'Tax return for ${year}';
	@override String get radiators => 'Bleed the radiators';
	@override String get medicineCheck => 'Check the medicine cabinet';
}

// Path: deadlines.sheet
class _Translations$deadlines$sheet$en extends Translations$deadlines$sheet$pl {
	_Translations$deadlines$sheet$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get newTitle => 'New deadline';
	@override String get editTitle => 'Deadline';
	@override String get typeLabel => 'Type';
	@override String get titleLabel => 'Name';
	@override String get titleHint => 'e.g. Car insurance';
	@override String get dueLabel => 'Date';
	@override String get whoLabel => 'Whose';
	@override String get repeatLabel => 'Repeat';
	@override String get notesLabel => 'Note';
	@override String get notesHint => 'e.g. the blue car, policy in the drawer';
}

// Path: deadlines.reminders
class _Translations$deadlines$reminders$en extends Translations$deadlines$reminders$pl {
	_Translations$deadlines$reminders$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Reminders';
	@override String get button => 'Deadline reminders';
	@override String get hint => 'When to remind about deadlines of each type. The setting is shared by both of you.';
	@override String get onTheDay => 'on the day';
	@override String daysBefore({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} day before',
		other: '${n} days before',
	);
}

// Path: deadlines.deletedInGoogle
class _Translations$deadlines$deletedInGoogle$en extends Translations$deadlines$deletedInGoogle$pl {
	_Translations$deadlines$deletedInGoogle$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String message({required Object title}) => '"${title}" was deleted in Google Calendar. Delete it from the safe too?';
	@override String get keep => 'Keep and restore in Google';
	@override String get delete => 'Delete from the safe';
}

// Path: expenses.personal
class _Translations$expenses$personal$en extends Translations$expenses$personal$pl {
	_Translations$expenses$personal$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String title({required Object name}) => 'Personal: ${name}';
	@override String get detail => 'Only the month\'s sum is visible';
	@override String get hidden => 'This is the other person\'s personal expense. Only the month\'s sum is visible.';
}

// Path: expenses.balance
class _Translations$expenses$balance$en extends Translations$expenses$balance$pl {
	_Translations$expenses$balance$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Month balance';
	@override String get settled => 'You are settled';
	@override String transfer({required Object from, required Object to}) => 'Transfer: ${from} → ${to}';
	@override String joint({required Object amount}) => '${amount} from the joint account, outside the balance';
	@override String get open => 'Settlement';
}

// Path: expenses.due
class _Translations$expenses$due$en extends Translations$expenses$due$pl {
	_Translations$expenses$due$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Recurring charges to add';
	@override String get variable => 'variable amount, enter the real one';
	@override String get add => 'Add';
	@override String booked({required Object title}) => 'Added: ${title}';
	@override String amountTitle({required Object title}) => '${title}: actual amount';
}

// Path: expenses.row
class _Translations$expenses$row$en extends Translations$expenses$row$pl {
	_Translations$expenses$row$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get joint => 'joint account';
	@override String paidBy({required Object name}) => 'paid by ${name}';
	@override String shared({required Object ratio}) => 'shared ${ratio}';
	@override String only({required Object name}) => 'only ${name}';
	@override String custom({required Object ratio}) => 'split ${ratio}';
	@override String foreign({required Object amount, required Object currency}) => '${amount} ${currency}';
	@override String get items => 'per line';
}

// Path: expenses.edit
class _Translations$expenses$edit$en extends Translations$expenses$edit$pl {
	_Translations$expenses$edit$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get newTitle => 'New expense';
	@override String get editTitle => 'Expense';
	@override String get amountLabel => 'Amount in PLN';
	@override String get amountHint => 'e.g. 86.47';
	@override String get titleLabel => 'What';
	@override String get titleHint => 'e.g. weekend groceries';
	@override String get storeLabel => 'Store';
	@override String get storeHint => 'e.g. Biedronka';
	@override String get dateLabel => 'Date';
	@override String get payerLabel => 'Who paid';
	@override String get joint => 'Joint account';
	@override String get splitLabel => 'How we split';
	@override String splitShared({required Object ratio}) => 'Shared ${ratio}';
	@override String splitOnly({required Object name}) => 'Only ${name}';
	@override String get splitCustom => 'Other';
	@override String customShare({required Object name, required Object percent}) => '${name}: ${percent}%';
	@override String less({required Object name}) => 'Less for ${name}';
	@override String more({required Object name}) => 'More for ${name}';
	@override String get categoryLabel => 'Category';
	@override String get suggested => 'suggested from the store';
	@override String get notesLabel => 'Note';
	@override String share({required Object name, required Object amount}) => '${name}: ${amount}';
	@override String debt({required Object from, required Object to, required Object amount}) => 'To pay back: ${from} → ${to}, ${amount}';
	@override String get noDebt => 'Nobody owes anything';
	@override String get jointNote => 'From the joint account: counts in reports, not in the balance';
	@override String duplicate({required Object store, required Object day, required Object amount}) => 'This receipt is already there (${store}, ${day}, ${amount}). Check you didn\'t both add it.';
	@override String get save => 'Save expense';
	@override String get notFound => 'This expense is gone.';
	@override String get splitItems => 'Per line';
}

// Path: expenses.charges
class _Translations$expenses$charges$en extends Translations$expenses$charges$pl {
	_Translations$expenses$charges$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Recurring charges';
	@override String get subtitle => 'Rent, utilities, subscriptions: added with one tap every month';
	@override String get open => 'Recurring charges';
	@override String get empty => 'Add rent, utilities or subscriptions. Every month they show up in expenses, ready to add.';
	@override String get add => 'Add charge';
	@override String every({required Object day}) => 'monthly, day ${day}';
	@override String get variable => 'variable amount';
	@override String get paused => 'paused';
	@override late final _Translations$expenses$charges$sheet$en sheet = _Translations$expenses$charges$sheet$en._(_root);
}

// Path: expenses.ratios
class _Translations$expenses$ratios$en extends Translations$expenses$ratios$pl {
	_Translations$expenses$ratios$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get open => 'Ratios';
	@override String get title => 'Ratios';
	@override String get subtitle => 'How you split shared expenses';
	@override String get householdTitle => 'Household ratio';
	@override String get newOnly => 'Applies to new expenses. Saved ones keep their split.';
	@override String get categoriesTitle => 'Category exceptions';
	@override String get categoriesHint => 'E.g. rent half and half, food by the household ratio.';
	@override String get exception => 'exception';
	@override String get likeHouseholdShort => 'household ratio';
	@override String likeHousehold({required Object ratio}) => 'Household ratio (${ratio})';
	@override String get ownRatio => 'Other ratio';
	@override String categorySaved({required Object category}) => 'Saved: ${category}';
	@override String get schemesTitle => 'Schemes';
	@override String get schemesEmpty => 'Save a scheme from an expense, e.g. Rossmann: only Ola, cosmetics. It fills in by itself at that store.';
	@override String get schemeNameLabel => 'Scheme name';
	@override String get schemeNameHint => 'e.g. Rossmann: cosmetics separately';
	@override String get saveScheme => 'Save as a scheme';
	@override String schemeSaved({required Object name}) => 'Saved scheme ${name}';
	@override String schemeApplied({required Object name}) => 'scheme: ${name}';
	@override String get byHousehold => 'shared by the ratio';
}

// Path: expenses.lines
class _Translations$expenses$lines$en extends Translations$expenses$lines$pl {
	_Translations$expenses$lines$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get newTitle => 'New line';
	@override String get hint => 'Add only what you split differently. The rest of the receipt is shared.';
	@override String get nameLabel => 'Line';
	@override String get nameHint => 'e.g. face cream';
	@override String get priceLabel => 'Price';
	@override String get discountLabel => 'Discount';
	@override String discount({required Object amount}) => '−${amount}';
	@override String get shared => 'Shared';
	@override String rest({required Object amount, required Object ratio}) => 'Rest of the receipt ${amount}, shared ${ratio}';
	@override String tooMuch({required Object amount}) => 'The lines are ${amount} over the receipt total';
	@override String get add => 'Add a line';
}

// Path: expenses.scan
class _Translations$expenses$scan$en extends Translations$expenses$scan$pl {
	_Translations$expenses$scan$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get button => 'Scan a receipt';
	@override String get check => 'Receipt read. Check the amount, store and date before saving.';
	@override String get nothing => 'Couldn\'t read the receipt. Enter it by hand.';
}

// Path: expenses.currency
class _Translations$expenses$currency$en extends Translations$expenses$currency$pl {
	_Translations$expenses$currency$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Currency';
	@override String converted({required Object amount, required Object rate, required Object day}) => '= ${amount} at the NBP rate ${rate} of ${day}';
	@override String get loading => 'Getting the NBP rate…';
	@override String get offline => 'No NBP rate. Go online to save.';
}

// Path: expenses.inbox
class _Translations$expenses$inbox$en extends Translations$expenses$inbox$pl {
	_Translations$expenses$inbox$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String paymentTitle({required Object name}) => 'Payment: ${name}';
}

// Path: inbox.kinds
class _Translations$inbox$kinds$en extends Translations$inbox$kinds$pl {
	_Translations$inbox$kinds$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get invoice => 'Invoice';
	@override String get receipt => 'Receipt';
	@override String get document => 'Document';
	@override String get unknown => 'Message';
}

// Path: inbox.trusted
class _Translations$inbox$trusted$en extends Translations$inbox$trusted$pl {
	_Translations$inbox$trusted$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Trusted senders';
	@override String get hint => 'Besides the two of you. Enter an address (bills@supplier.com) or a whole domain (@supplier.com).';
	@override String get add => 'Add';
	@override String get placeholder => 'address or @domain';
	@override String remove({required Object sender}) => 'Remove ${sender}';
	@override String get invalid => 'That doesn\'t look like an address or a domain.';
	@override String get failed => 'Could not save. This needs the internet.';
	@override String get none => 'Only your own addresses so far.';
}

// Path: medicine.tabs
class _Translations$medicine$tabs$en extends Translations$medicine$tabs$pl {
	_Translations$medicine$tabs$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get diabetes => 'Diabetes';
	@override String medicines({required Object n}) => 'Other medicines · ${n}';
}

// Path: medicine.next
class _Translations$medicine$next$en extends Translations$medicine$next$pl {
	_Translations$medicine$next$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Next purchase';
	@override String detail({required Object name, required Object day}) => '${name}, ${day}.';
	@override String detailEarliest({required Object name, required Object day, required Object earliest}) => '${name}, ${day}. You can go to the pharmacy from ${earliest}.';
	@override String get record => 'Record purchase';
	@override String get history => 'History for the doctor';
	@override String get noneTitle => 'No purchase planned';
	@override String get noneHint => 'Record a purchase and the app works out when the next one is due.';
}

// Path: medicine.prescription
class _Translations$medicine$prescription$en extends Translations$medicine$prescription$pl {
	_Translations$medicine$prescription$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String ending({required Object name, required Object when}) => '${name}: prescription ends ${when}';
	@override String ended({required Object name}) => '${name}: prescription has ended';
	@override String hint({required Object day}) => 'Book a visit for a new one before ${day}';
	@override String get hintEnded => 'Book a visit for a new one';
}

// Path: medicine.supplies
class _Translations$medicine$supplies$en extends Translations$medicine$supplies$pl {
	_Translations$medicine$supplies$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Supplies';
	@override String get empty => 'Add insulin, sensors, strips or needles. The app keeps an eye on prescriptions, purchases and batch dates.';
	@override String batch({required Object date}) => 'batch until ${date}';
	@override String nextPurchase({required Object when}) => 'purchase ${when}';
	@override late final _Translations$medicine$supplies$presets$en presets = _Translations$medicine$supplies$presets$en._(_root);
	@override String stock({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} in stock',
		other: '${n} in stock',
	);
	@override String change({required Object when}) => 'change ${when}';
	@override String get changeOverdue => 'change overdue';
	@override String short({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Runs out ${n} day before the next purchase',
		other: 'Runs out ${n} days before the next purchase',
	);
	@override String get tooFew => 'too few';
	@override String get used => 'Opened a new one';
	@override String usedSaved({required Object name}) => '${name}: new piece recorded';
}

// Path: medicine.medicines
class _Translations$medicine$medicines$en extends Translations$medicine$medicines$pl {
	_Translations$medicine$medicines$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get searchHint => 'Search by name, substance, note';
	@override String get empty => 'The cabinet is empty. Add medicines with their expiry dates and the app reminds you before they expire.';
	@override String get noResults => 'Nothing matches the search.';
	@override String get expiredTitle => 'Expired';
	@override String get expiredHint => 'Expired medicines go to the collection bin at a pharmacy.';
	@override String get validTitle => 'Medicines';
	@override String expiresOn({required Object date}) => 'valid until ${date}';
	@override String get expired => 'expired';
	@override String get runningOut => 'Running out';
	@override String addedToList({required Object name}) => '${name} is on the shopping list';
}

// Path: medicine.sheet
class _Translations$medicine$sheet$en extends Translations$medicine$sheet$pl {
	_Translations$medicine$sheet$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get newMedicine => 'New medicine';
	@override String get newSupply => 'New diabetes supply';
	@override String get editTitle => 'Edit';
	@override String get kindLabel => 'Section';
	@override String get nameLabel => 'Name';
	@override String get nameHint => 'as on the box';
	@override String get substanceLabel => 'Active substance';
	@override String get substanceHint => 'e.g. paracetamol';
	@override String get strengthLabel => 'Form and strength';
	@override String get strengthHint => 'e.g. 500 mg tablets';
	@override String get quantityLabel => 'Quantity';
	@override String get quantityHint => 'e.g. 2 boxes';
	@override String get locationLabel => 'Where';
	@override String get locationHint => 'e.g. fridge, bathroom cabinet';
	@override String get whoLabel => 'For';
	@override String get notesLabel => 'What for, note';
	@override String get notesHint => 'e.g. for fever';
	@override String get expiresLabel => 'Valid until';
	@override String get batchLabel => 'Batch valid until';
	@override String get prescriptionLabel => 'Prescription or order valid until';
	@override String get earliestLabel => 'Next purchase allowed from';
	@override String get noDosage => 'The app never suggests a dosage. Always follow your doctor and the leaflet.';
	@override String get stockLabel => 'In stock';
	@override String get stockHint => 'e.g. 4';
	@override String get wearDaysLabel => 'Days per piece';
	@override String get wearDaysHint => 'e.g. 14 for a sensor';
	@override String get countError => 'Enter a number of pieces or days';
	@override String get scan => 'Scan the box';
	@override String get scanCheck => 'Box read. Check the name and expiry date.';
	@override String get scanNothing => 'Couldn\'t read the box. Enter it by hand.';
}

// Path: medicine.purchase
class _Translations$medicine$purchase$en extends Translations$medicine$purchase$pl {
	_Translations$medicine$purchase$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Record purchase';
	@override String get itemLabel => 'What';
	@override String get dateLabel => 'When';
	@override String get coverageLabel => 'How long it lasts';
	@override String months({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} month',
		other: '${n} months',
	);
	@override String get quantityLabel => 'How much';
	@override String get quantityHint => 'e.g. 3 boxes';
	@override String saved({required Object day}) => 'Purchase recorded, next one ${day}';
	@override String get noSupplies => 'Add a diabetes supply first.';
	@override String get unitsLabel => 'Pieces added to stock';
	@override String get unitsHint => 'e.g. 6 sensors';
}

// Path: medicine.history
class _Translations$medicine$history$en extends Translations$medicine$history$pl {
	_Translations$medicine$history$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Purchases and use';
	@override String get empty => 'No purchases or use yet.';
	@override String coverage({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'for ${n} day',
		other: 'for ${n} days',
	);
	@override String get used => 'opened a new one';
}

// Path: medicine.review
class _Translations$medicine$review$en extends Translations$medicine$review$pl {
	_Translations$medicine$review$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get button => 'Review the cabinet';
	@override String get title => 'Medicine cabinet review';
	@override String get hint => 'Go through every medicine. Expired ones go to the collection box at a pharmacy.';
	@override String progress({required Object done, required Object all}) => 'Reviewed: ${done} of ${all}';
	@override String get keep => 'Keep';
	@override String get discard => 'Thrown away';
}

// Path: more.modules
class _Translations$more$modules$en extends Translations$more$modules$pl {
	_Translations$more$modules$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get recipes => 'Recipes';
	@override String get medicine => 'Medicine cabinet';
	@override String get deadlines => 'Deadline safe';
	@override String get charges => 'Recurring charges';
	@override String get report => 'Monthly report';
	@override String get inbox => 'To review';
	@override String get settings => 'Settings';
}

// Path: onboarding.household
class _Translations$onboarding$household$en extends Translations$onboarding$household$pl {
	_Translations$onboarding$household$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Your shared home in one app';
	@override String get subtitle => 'Recipes, shopping, medicine, deadlines and settlements. Works offline too.';
	@override String get nameLabel => 'What do you call your household?';
	@override String get nameHint => 'Home';
	@override String get create => 'Create household';
	@override String get haveCode => 'I have an invitation code';
}

// Path: onboarding.join
class _Translations$onboarding$join$en extends Translations$onboarding$join$pl {
	_Translations$onboarding$join$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Join a household';
	@override String get subtitle => 'Enter the code you got from the other person.';
	@override String get codeLabel => 'Invitation code';
	@override String get codeHint => 'K7Q2PX';
	@override String get join => 'Join';
	@override String get back => 'Create a new household';
}

// Path: onboarding.invite
class _Translations$onboarding$invite$en extends Translations$onboarding$invite$pl {
	_Translations$onboarding$invite$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Invite the other person';
	@override String get subtitle => 'Send them this code. After signing in they choose “I have an invitation code”.';
	@override String get codeLabel => 'Invitation code';
	@override String get copy => 'Copy code';
	@override String get retry => 'Try again';
	@override String get validity => 'The code works for 7 days. You can make a new one in settings.';
}

// Path: onboarding.calendars
class _Translations$onboarding$calendars$en extends Translations$onboarding$calendars$pl {
	_Translations$onboarding$calendars$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Calendars';
	@override String get subtitle => 'Your Google calendars and the shared “Home” calendar.';
	@override String get later => 'You\'ll connect Google in settings. Until then events and deadlines are saved in Domownik.';
}

// Path: onboarding.cookidoo
class _Translations$onboarding$cookidoo$en extends Translations$onboarding$cookidoo$pl {
	_Translations$onboarding$cookidoo$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Cookidoo';
	@override String get subtitle => 'Ingredients from Cookidoo land on the shopping list.';
	@override String get later => 'You\'ll add the Cookidoo account in settings, one per household. The shopping list works without it.';
}

// Path: onboarding.ratio
class _Translations$onboarding$ratio$en extends Translations$onboarding$ratio$pl {
	_Translations$onboarding$ratio$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'How do you split shared expenses?';
	@override String get subtitle => 'The first number is your share. You can change it later from a chosen month.';
	@override String get hint => 'Category and single-expense exceptions are set with the expenses.';
}

// Path: recipes.edit
class _Translations$recipes$edit$en extends Translations$recipes$edit$pl {
	_Translations$recipes$edit$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get newTitle => 'New recipe';
	@override String get editTitle => 'Edit recipe';
	@override String get titleLabel => 'Name';
	@override String get titleHint => 'e.g. Sour rye soup';
	@override String get servingsLabel => 'Servings';
	@override String get minutesLabel => 'Time (min)';
	@override String get sourceLabel => 'Source';
	@override String get sourceHint => 'e.g. from mum, a website';
	@override String get sourceUrlLabel => 'Link';
	@override String get tagsLabel => 'Tags';
	@override String get tagsHint => 'dinner, quick, Thermomix';
	@override String get ingredientsLabel => 'Ingredients, one per line';
	@override String get ingredientsHint => '300 g white sausage\n2 onions\nSauce:\n1 tbsp honey';
	@override String get stepsLabel => 'Steps, one per line';
	@override String get stepsHint => 'Fry the onion in butter.\nAdd water and simmer for 20 minutes.';
	@override String get notesLabel => 'Note';
	@override String get notesHint => 'e.g. use less salt';
	@override String get deleteRecipe => 'Delete recipe';
	@override late final _Translations$recipes$edit$import$en import = _Translations$recipes$edit$import$en._(_root);
	@override String get photo => 'Recipe from a photo';
}

// Path: recipes.cooking
class _Translations$recipes$cooking$en extends Translations$recipes$cooking$pl {
	_Translations$recipes$cooking$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String stepOf({required Object current, required Object total}) => 'Step ${current} of ${total}';
	@override String get next => 'Next';
	@override String get previous => 'Back';
	@override String get startTimer => 'Start timer';
	@override String get stopTimer => 'Stop';
	@override String get timerDone => 'Time\'s up';
	@override String get finish => 'Done, rate the dish';
	@override String get rateTitle => 'How was it?';
	@override String rateStar({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} star',
		other: '${n} stars',
	);
	@override String get saveCooked => 'Save that we cooked it';
}

// Path: reminders.actions
class _Translations$reminders$actions$en extends Translations$reminders$actions$pl {
	_Translations$reminders$actions$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get done => 'Done';
	@override String get snooze => 'Remind me tomorrow';
}

// Path: reminders.suggestion
class _Translations$reminders$suggestion$en extends Translations$reminders$suggestion$pl {
	_Translations$reminders$suggestion$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String complete({required Object name}) => '${name} asks to tick off a task';
	@override String delete({required Object name}) => '${name} asks to delete a task';
	@override String moveToShared({required Object name}) => '${name} asks to move a task to the shared list';
}

// Path: reports.split
class _Translations$reports$split$en extends Translations$reports$split$pl {
	_Translations$reports$split$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Shared and personal';
	@override String get shared => 'Shared';
	@override String get joint => 'From the joint account';
	@override String personal({required Object name}) => 'Personal: ${name}';
}

// Path: reports.changes
class _Translations$reports$changes$en extends Translations$reports$changes$pl {
	_Translations$reports$changes$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'What changed';
	@override String up({required Object category, required Object amount}) => 'More: ${category} (+${amount})';
	@override String down({required Object category, required Object amount}) => 'Less: ${category} (−${amount})';
	@override String get none => 'No big changes.';
}

// Path: reports.settlement
class _Translations$reports$settlement$en extends Translations$reports$settlement$pl {
	_Translations$reports$settlement$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Settlement';
	@override String get settled => 'You are settled';
	@override String transfer({required Object from, required Object to, required Object amount}) => '${from} → ${to}: ${amount}';
	@override String get open => 'The month is still open';
	@override String get closed => 'Closed';
	@override String get transferred => 'Transfer done';
	@override String get notTransferred => 'No transfer yet';
	@override String get openButton => 'Open the settlement';
}

// Path: reports.home
class _Translations$reports$home$en extends Translations$reports$home$pl {
	_Translations$reports$home$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Around the home';
	@override String deadlines({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'No deadline was dealt with',
		one: '${n} deadline dealt with',
		other: '${n} deadlines dealt with',
	);
	@override String medicines({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		zero: 'No medicine is about to expire',
		one: '${n} medicine is about to expire',
		other: '${n} medicines are about to expire',
	);
	@override String recipe({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Cooked most: ${name} (${n} time)',
		other: 'Cooked most: ${name} (${n} times)',
	);
}

// Path: search.kinds
class _Translations$search$kinds$en extends Translations$search$kinds$pl {
	_Translations$search$kinds$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get recipes => 'Recipes';
	@override String get medicines => 'Medicine cabinet';
	@override String get deadlines => 'Deadlines';
	@override String get tasks => 'Tasks';
	@override String get expenses => 'Expenses';
}

// Path: settings.appearance
class _Translations$settings$appearance$en extends Translations$settings$appearance$pl {
	_Translations$settings$appearance$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Appearance';
	@override String get themeSystem => 'System';
	@override String get themeLight => 'Light';
	@override String get themeDark => 'Dark';
}

// Path: settings.language
class _Translations$settings$language$en extends Translations$settings$language$pl {
	_Translations$settings$language$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Language';
	@override String get device => 'Like the phone';
	@override String get pl => 'Polski';
	@override String get en => 'English';
}

// Path: settings.household
class _Translations$settings$household$en extends Translations$settings$household$pl {
	_Translations$settings$household$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Household';
	@override String get newInvite => 'New invitation code';
	@override String get inviteError => 'Getting a code needs the internet.';
	@override String get waitingForPartner => 'The other person hasn\'t joined yet.';
	@override String get ratio => 'Split of shared expenses';
	@override String get changeRatio => 'Change';
}

// Path: settings.board
class _Translations$settings$board$en extends Translations$settings$board$pl {
	_Translations$settings$board$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Board mode';
	@override String get hint => 'The Today screen full screen, e.g. on a tablet in the hallway. The screen stays on.';
	@override String get open => 'Start board mode';
}

// Path: settings.export
class _Translations$settings$export$en extends Translations$settings$export$pl {
	_Translations$settings$export$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Data export';
	@override String get hint => 'Everything in one ZIP file: data as JSON plus photos and PDFs. The other person\'s personal expenses stay out of it.';
	@override String get button => 'Export everything';
	@override String working({required Object done, required Object total}) => 'Packing files: ${done} of ${total}';
	@override String get failed => 'Could not prepare the export.';
	@override String fileName({required Object date}) => 'domownik-${date}.zip';
	@override String get readme => 'Domownik export.\n\ndata/*.json - every table as a list of JSON records (amounts in grosze, dates in UTC).\nfiles/ - photos and PDFs, at the paths in the storagePath field of data/attachments.json.\nmanifest.json - export time, record and file counts, files that could not be downloaded.\n';
}

// Path: settlement.steps
class _Translations$settlement$steps$en extends Translations$settlement$steps$pl {
	_Translations$settlement$steps$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Step by step';
	@override String get paid => 'Paid, shared';
	@override String share({required Object ratio}) => 'Share ${ratio}';
	@override String get shareMixed => 'Share';
	@override String get difference => 'Difference';
	@override String get forOther => 'For the other person';
	@override String get balance => 'Balance';
	@override String hint({required Object amount}) => 'Shared total ${amount}. Tap a number to see the expenses behind it.';
	@override String get correction => 'Corrections from earlier months';
}

// Path: settlement.categories
class _Translations$settlement$categories$en extends Translations$settlement$categories$pl {
	_Translations$settlement$categories$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Shared by category';
	@override String get mixed => 'mixed';
	@override String get joint => 'Joint account, outside the balance';
}

// Path: settlement.export
class _Translations$settlement$export$en extends Translations$settlement$export$pl {
	_Translations$settlement$export$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String title({required Object month}) => 'Settlement: ${month}';
	@override String get date => 'Date';
	@override String get what => 'What';
	@override String get store => 'Store';
	@override String get category => 'Category';
	@override String get payer => 'Paid by';
	@override String get split => 'Split';
	@override String get amount => 'Amount';
	@override String share({required Object name}) => 'Share: ${name}';
	@override String get joint => 'Joint account';
	@override String get splitShared => 'shared';
	@override String splitOnly({required Object name}) => 'only ${name}';
	@override String get splitCustom => 'custom';
	@override String get splitItems => 'per line';
	@override String get paid => 'Shared paid (P)';
	@override String get shareOfShared => 'Share of shared (U)';
	@override String get forOther => 'For the other one (Z)';
	@override String get balance => 'Balance';
	@override String get button => 'Export to a spreadsheet';
	@override String fileName({required Object month}) => 'domownik-settlement-${month}.xlsx';
	@override String get range => 'Export several months';
	@override String get rangeTitle => 'Export to a spreadsheet';
	@override String get from => 'From';
	@override String get to => 'To';
	@override String get month => 'Month';
	@override String monthsTitle({required Object from, required Object to}) => 'Months ${from} – ${to}';
	@override String get correction => 'Corrections';
	@override String get status => 'Status';
	@override String get statusClosed => 'closed';
	@override String get statusOpen => 'open';
	@override String rangeFileName({required Object from, required Object to}) => 'domownik-settlement-${from}-${to}.xlsx';
	@override String get create => 'Export';
}

// Path: settlement.qr
class _Translations$settlement$qr$en extends Translations$settlement$qr$pl {
	_Translations$settlement$qr$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get button => 'Transfer QR';
	@override String get account => 'Account number';
	@override String get accountHint => '26 digits';
	@override String get name => 'Recipient';
	@override String get blik => 'BLIK phone';
	@override String get blikHint => 'optional';
	@override String get missing => 'Enter the 26-digit account number and the recipient\'s name to show a code the bank app can scan.';
	@override String get save => 'Remember on this phone';
	@override String get saved => 'Transfer details saved';
	@override String get copyBlik => 'Copy BLIK number';
}

// Path: settlement.request
class _Translations$settlement$request$en extends Translations$settlement$request$pl {
	_Translations$settlement$request$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get button => 'Send a transfer request';
	@override String message({required Object month, required Object from, required Object to, required Object amount}) => '${month}: transfer ${from} → ${to}, ${amount}. The settlement is in Domownik.';
}

// Path: settlement.approval
class _Translations$settlement$approval$en extends Translations$settlement$approval$pl {
	_Translations$settlement$approval$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String waiting({required Object name}) => 'Waiting for approval: ${name}';
	@override String approved({required Object name}) => '${name}: approved';
	@override String stale({required Object name, required Object amount}) => '${name} approved ${amount}, but the balance has changed';
	@override String get both => 'You have both approved the balance. Close the month.';
}

// Path: shopping.sources
class _Translations$shopping$sources$en extends Translations$shopping$sources$pl {
	_Translations$shopping$sources$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get manual => 'by hand';
	@override String get recipe => 'recipe';
	@override String get cookidoo => 'Cookidoo';
	@override String get medicine => 'medicine';
}

// Path: shopping.sections
class _Translations$shopping$sections$en extends Translations$shopping$sections$pl {
	_Translations$shopping$sections$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get vegetables => 'Fruit & vegetables';
	@override String get bakery => 'Bakery';
	@override String get dairy => 'Dairy';
	@override String get meat => 'Meat & fish';
	@override String get dry => 'Dry goods';
	@override String get frozen => 'Frozen';
	@override String get drinks => 'Drinks';
	@override String get sweets => 'Sweets & snacks';
	@override String get household => 'Household';
	@override String get cosmetics => 'Toiletries';
	@override String get pharmacy => 'Pharmacy';
	@override String get other => 'Other';
}

// Path: shopping.stores
class _Translations$shopping$stores$en extends Translations$shopping$stores$pl {
	_Translations$shopping$stores$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Stores';
	@override String get newStore => 'New store';
	@override String get nameLabel => 'Store name';
	@override String get nameHint => 'e.g. Tesco, High Street';
	@override String get orderTitle => 'Section order';
	@override String get orderHint => 'Drag the sections into the order you pass them.';
	@override String get deleteStore => 'Delete store';
}

// Path: shopping.item
class _Translations$shopping$item$en extends Translations$shopping$item$pl {
	_Translations$shopping$item$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Item';
	@override String get nameLabel => 'Name';
	@override String get quantityLabel => 'Quantity';
	@override String get unitLabel => 'Unit';
	@override String get sectionLabel => 'Section';
	@override String addedBy({required Object name}) => 'Added by ${name}';
}

// Path: shopping.cookidoo
class _Translations$shopping$cookidoo$en extends Translations$shopping$cookidoo$pl {
	_Translations$shopping$cookidoo$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Cookidoo';
	@override String get hint => 'Recipes on your Cookidoo shopping list come to your list, and check-offs go back to Cookidoo. One account per household. The password goes only to Vorwerk; we don\'t store it. This is an unofficial connection: if Vorwerk changes something, the list keeps working without Cookidoo.';
	@override String get email => 'Cookidoo e-mail';
	@override String get password => 'Password';
	@override String get connect => 'Connect';
	@override String connected({required Object email}) => 'Connected as ${email}';
	@override String get pushAdditional => 'Also send items added by hand to "additional items"';
	@override String get syncNow => 'Sync now';
	@override String get disconnect => 'Disconnect';
	@override String get offline => 'Cookidoo: no connection';
	@override String get needsInternet => 'Connecting to Cookidoo needs the internet.';
	@override late final _Translations$shopping$cookidoo$errors$en errors = _Translations$shopping$cookidoo$errors$en._(_root);
}

// Path: shortcuts.actions
class _Translations$shortcuts$actions$en extends Translations$shortcuts$actions$pl {
	_Translations$shortcuts$actions$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get receipt => 'Add a receipt';
	@override String get shopping => 'Shopping list';
	@override String get expense => 'New expense';
}

// Path: shortcuts.widgets
class _Translations$shortcuts$widgets$en extends Translations$shortcuts$widgets$pl {
	_Translations$shortcuts$widgets$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get shopping => 'Shopping list';
	@override String get shoppingEmpty => 'All bought';
	@override String more({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'and ${n} more item',
		other: 'and ${n} more items',
	);
	@override String get tasks => 'Today\'s tasks';
	@override String get tasksEmpty => 'Nothing for today';
	@override String get overdue => 'overdue';
	@override String get supplies => 'Diabetes supplies';
	@override String get suppliesEmpty => 'No purchases planned';
	@override String purchase({required Object when}) => 'buy ${when}';
	@override String balance({required Object month}) => 'Balance: ${month}';
	@override String get deadlines => 'Next deadlines';
	@override String get deadlinesEmpty => 'Nothing in the safe';
	@override String get newExpense => 'New expense';
}

// Path: shortcuts.share
class _Translations$shortcuts$share$en extends Translations$shortcuts$share$pl {
	_Translations$shortcuts$share$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get sender => 'Shared from the phone';
	@override String get saved => 'Added to “To review”';
	@override String get failed => 'Could not keep the shared file';
}

// Path: shortcuts.voice
class _Translations$shortcuts$voice$en extends Translations$shortcuts$voice$pl {
	_Translations$shortcuts$voice$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String added({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: 'Added ${n} item to the list',
		other: 'Added ${n} items to the list',
	);
}

// Path: today.modules
class _Translations$today$modules$en extends Translations$today$modules$pl {
	_Translations$today$modules$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get recipes => 'Recipes';
	@override String get recipesStatus => 'Your recipe base';
	@override String get deadlines => 'Deadlines';
	@override String get deadlinesEmpty => 'Nothing in the safe';
	@override String get medicine => 'Medicine cabinet';
	@override String get medicineEmpty => 'Medicines and diabetes supplies';
	@override String medicineExpired({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} expired',
		other: '${n} expired',
	);
	@override String medicinePurchase({required Object when}) => 'purchase ${when}';
	@override String get shopping => 'Shopping list';
	@override String get shoppingEmpty => 'The list is empty';
	@override String shoppingCount({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${n} item',
		other: '${n} items',
	);
}

// Path: today.balance
class _Translations$today$balance$en extends Translations$today$balance$pl {
	_Translations$today$balance$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get settled => 'You are settled';
	@override String owesYou({required Object name}) => '${name} owes you';
	@override String youOwe({required Object name}) => 'You owe ${name}';
	@override String monthSoFar({required num n, required Object month}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n,
		one: '${month} so far · ${n} expense',
		other: '${month} so far · ${n} expenses',
	);
	@override String get open => 'Breakdown';
}

// Path: today.sync
class _Translations$today$sync$en extends Translations$today$sync$pl {
	_Translations$today$sync$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get synced => 'synced';
	@override String get pending => 'syncing';
	@override String get offline => 'offline';
}

// Path: today.report
class _Translations$today$report$en extends Translations$today$report$pl {
	_Translations$today$report$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String title({required Object month}) => 'Report for ${month}';
	@override String get hint => 'Expenses, categories and the settlement';
}

// Path: today.board
class _Translations$today$board$en extends Translations$today$board$pl {
	_Translations$today$board$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get exit => 'Leave board mode';
}

// Path: calendar.event.repeat
class _Translations$calendar$event$repeat$en extends Translations$calendar$event$repeat$pl {
	_Translations$calendar$event$repeat$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get none => 'No';
	@override String get daily => 'Daily';
	@override String get weekly => 'Weekly';
	@override String get monthly => 'Monthly';
	@override String get yearly => 'Yearly';
}

// Path: calendar.tasks.repeat
class _Translations$calendar$tasks$repeat$en extends Translations$calendar$tasks$repeat$pl {
	_Translations$calendar$tasks$repeat$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get none => 'Doesn\'t repeat';
	@override String get daily => 'daily';
	@override String get weekly => 'weekly';
	@override String weeklyOn({required Object weekday}) => 'weekly, ${weekday}';
	@override String get monthly => 'monthly';
}

// Path: calendar.tasks.pending
class _Translations$calendar$tasks$pending$en extends Translations$calendar$tasks$pending$pl {
	_Translations$calendar$tasks$pending$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String complete({required Object name}) => 'Waiting for ${name} to check it off';
	@override String delete({required Object name}) => 'Waiting for ${name} to delete it';
	@override String moveToShared({required Object name}) => 'Waiting for ${name} to move it to shared';
}

// Path: calendar.tasks.request
class _Translations$calendar$tasks$request$en extends Translations$calendar$tasks$request$pl {
	_Translations$calendar$tasks$request$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String complete({required Object name, required Object task}) => '${name} asks to check off: ${task}';
	@override String delete({required Object name, required Object task}) => '${name} asks to delete: ${task}';
	@override String moveToShared({required Object name, required Object task}) => '${name} asks to move to shared: ${task}';
}

// Path: calendar.tasks.sheet
class _Translations$calendar$tasks$sheet$en extends Translations$calendar$tasks$sheet$pl {
	_Translations$calendar$tasks$sheet$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Task';
	@override String get titleLabel => 'What';
	@override String get notesLabel => 'Note';
	@override String get dueLabel => 'Due';
	@override String get repeatLabel => 'Repeat';
	@override String get listLabel => 'List';
	@override String get moveToShared => 'Move to shared';
	@override String get reopen => 'Reopen';
}

// Path: calendar.google.parts
class _Translations$calendar$google$parts$en extends Translations$calendar$google$parts$pl {
	_Translations$calendar$google$parts$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'title';
	@override String get time => 'time';
	@override String get place => 'place';
	@override String get notes => 'note';
}

// Path: calendar.google.errors
class _Translations$calendar$google$errors$en extends Translations$calendar$google$errors$pl {
	_Translations$calendar$google$errors$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get authorization => 'Google asks you to sign in again.';
	@override String get offline => 'No connection to Google. Changes will wait.';
	@override String get failed => 'Sync failed. We\'ll try again.';
	@override String get connect => 'Could not connect to Google.';
}

// Path: expenses.charges.sheet
class _Translations$expenses$charges$sheet$en extends Translations$expenses$charges$sheet$pl {
	_Translations$expenses$charges$sheet$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get newTitle => 'New recurring charge';
	@override String get editTitle => 'Recurring charge';
	@override String get titleLabel => 'Name';
	@override String get titleHint => 'e.g. Rent';
	@override String get amountLabel => 'Amount';
	@override String get amountVariableLabel => 'Approximate amount';
	@override String get dayLabel => 'Day of the month';
	@override String get variable => 'Variable amount (e.g. electricity)';
	@override String get active => 'Active';
}

// Path: medicine.supplies.presets
class _Translations$medicine$supplies$presets$en extends Translations$medicine$supplies$presets$pl {
	_Translations$medicine$supplies$presets$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get insulin => 'Insulin';
	@override String get sensors => 'Sensors';
	@override String get strips => 'Glucose test strips';
	@override String get lancets => 'Lancets';
	@override String get needles => 'Pen needles';
	@override String get infusionSets => 'Infusion sets';
	@override String get patches => 'Patches';
}

// Path: recipes.edit.import
class _Translations$recipes$edit$import$en extends Translations$recipes$edit$import$pl {
	_Translations$recipes$edit$import$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get title => 'Recipe from the web';
	@override String get hint => 'Paste a link to a recipe';
	@override String get button => 'Fill in from the link';
	@override String get invalidUrl => 'That doesn\'t look like a link to a page.';
	@override String get notFound => 'There\'s no recipe on this page that I can read.';
	@override String get unreachable => 'Couldn\'t open this page.';
	@override String get offline => 'Getting a recipe needs the internet.';
}

// Path: shopping.cookidoo.errors
class _Translations$shopping$cookidoo$errors$en extends Translations$shopping$cookidoo$errors$pl {
	_Translations$shopping$cookidoo$errors$en._(TranslationsEn root) : this._root = root, super.internal(root);

	final TranslationsEn _root; // ignore: unused_field

	// Translations
	@override String get signInFailed => 'Cookidoo didn\'t accept the sign-in. Check the e-mail and password, or connect again.';
	@override String get unreachable => 'Cookidoo isn\'t answering right now. The list keeps working; we\'ll try later.';
	@override String get notConnected => 'No Cookidoo account is connected.';
	@override String get notMember => 'You don\'t have access to this household.';
}

/// The flat map containing all translations for locale <en>.
/// Only for edge cases! For simple maps, use the map function of this library.
///
/// The Dart AOT compiler has issues with very large switch statements,
/// so the map is split into smaller functions (512 entries each).
extension on TranslationsEn {
	dynamic _flatMapFunction(String path) {
		return switch (path) {
			'auth.title' => 'Domownik',
			'auth.subtitle' => 'Sign in to start',
			'auth.emailLabel' => 'Your e-mail',
			'auth.emailHint' => 'ola@example.com',
			'auth.sendCode' => 'Send code',
			'auth.codeLabel' => 'Code from the e-mail',
			'auth.codeSent' => ({required Object email}) => 'We sent a code to ${email}',
			'auth.signIn' => 'Sign in',
			'auth.newAccount' => 'You don\'t have an account yet. We\'ll create one for this address.',
			'auth.createAccount' => 'Create account',
			'auth.changeEmail' => 'Change address',
			'auth.error' => 'That didn\'t work. Check your connection and try again.',
			'auth.google' => 'Continue with Google',
			'calendar.title' => 'Calendar & tasks',
			'calendar.subtitle' => ({required Object monthYear, required Object week}) => '${monthYear} · ${week}',
			'calendar.previousWeek' => 'Previous week',
			'calendar.nextWeek' => 'Next week',
			'calendar.addEvent' => 'Add event',
			'calendar.nothingThisDay' => 'Nothing on this day.',
			'calendar.allDay' => 'all day',
			'calendar.until' => ({required Object time}) => 'until ${time}',
			'calendar.home' => 'Home',
			'calendar.calendarOf' => ({required Object name}) => '${name}\'s calendar',
			'calendar.taskBadge' => 'task',
			'calendar.event.newTitle' => 'New event',
			'calendar.event.editTitle' => 'Event',
			'calendar.event.titleLabel' => 'What',
			'calendar.event.titleHint' => 'e.g. Furniture delivery',
			'calendar.event.dayLabel' => 'Day',
			'calendar.event.allDayLabel' => 'All day',
			'calendar.event.startLabel' => 'From',
			'calendar.event.endLabel' => 'To',
			'calendar.event.placeLabel' => 'Where',
			'calendar.event.notesLabel' => 'Note',
			'calendar.event.whoLabel' => 'Whose',
			'calendar.event.endBeforeStart' => 'The end must be after the start',
			'calendar.event.busy' => 'Busy',
			'calendar.event.scopeOne' => 'Only this day',
			'calendar.event.scopeSeries' => 'Whole series',
			'calendar.event.repeatLabel' => 'Repeats',
			'calendar.event.repeat.none' => 'No',
			'calendar.event.repeat.daily' => 'Daily',
			'calendar.event.repeat.weekly' => 'Weekly',
			'calendar.event.repeat.monthly' => 'Monthly',
			'calendar.event.repeat.yearly' => 'Yearly',
			'calendar.event.conflictOk' => 'Got it',
			'calendar.event.skipOccurrence' => 'Delete only this day',
			'calendar.tasks.title' => 'Tasks',
			'calendar.tasks.mine' => 'Mine',
			'calendar.tasks.partner' => ({required Object name}) => '${name}',
			'calendar.tasks.shared' => 'Shared',
			'calendar.tasks.addHint' => 'Add a task',
			'calendar.tasks.empty' => 'Empty. Add something above.',
			'calendar.tasks.take' => 'I\'ll do it',
			'calendar.tasks.due' => ({required Object day}) => 'by ${day}',
			'calendar.tasks.overdue' => ({required Object day}) => 'overdue: ${day}',
			'calendar.tasks.repeat.none' => 'Doesn\'t repeat',
			'calendar.tasks.repeat.daily' => 'daily',
			'calendar.tasks.repeat.weekly' => 'weekly',
			'calendar.tasks.repeat.weeklyOn' => ({required Object weekday}) => 'weekly, ${weekday}',
			'calendar.tasks.repeat.monthly' => 'monthly',
			'calendar.tasks.pending.complete' => ({required Object name}) => 'Waiting for ${name} to check it off',
			'calendar.tasks.pending.delete' => ({required Object name}) => 'Waiting for ${name} to delete it',
			'calendar.tasks.pending.moveToShared' => ({required Object name}) => 'Waiting for ${name} to move it to shared',
			'calendar.tasks.request.complete' => ({required Object name, required Object task}) => '${name} asks to check off: ${task}',
			'calendar.tasks.request.delete' => ({required Object name, required Object task}) => '${name} asks to delete: ${task}',
			'calendar.tasks.request.moveToShared' => ({required Object name, required Object task}) => '${name} asks to move to shared: ${task}',
			'calendar.tasks.accept' => 'Accept',
			'calendar.tasks.reject' => 'Reject',
			'calendar.tasks.requestSent' => ({required Object name}) => 'Request sent to ${name}',
			'calendar.tasks.done' => 'Done',
			'calendar.tasks.doneBy' => ({required Object name}) => 'done by ${name}',
			'calendar.tasks.sheet.title' => 'Task',
			'calendar.tasks.sheet.titleLabel' => 'What',
			'calendar.tasks.sheet.notesLabel' => 'Note',
			'calendar.tasks.sheet.dueLabel' => 'Due',
			'calendar.tasks.sheet.repeatLabel' => 'Repeat',
			'calendar.tasks.sheet.listLabel' => 'List',
			'calendar.tasks.sheet.moveToShared' => 'Move to shared',
			'calendar.tasks.sheet.reopen' => 'Reopen',
			'calendar.tasks.dueToday' => 'today',
			'calendar.tasks.dueTomorrow' => 'tomorrow',
			'calendar.tasks.dueWeekday' => ({required Object weekday}) => 'by ${weekday}',
			'calendar.tasks.weekdaysUntil.0' => 'Monday',
			'calendar.tasks.weekdaysUntil.1' => 'Tuesday',
			'calendar.tasks.weekdaysUntil.2' => 'Wednesday',
			'calendar.tasks.weekdaysUntil.3' => 'Thursday',
			'calendar.tasks.weekdaysUntil.4' => 'Friday',
			'calendar.tasks.weekdaysUntil.5' => 'Saturday',
			'calendar.tasks.weekdaysUntil.6' => 'Sunday',
			'calendar.today.title' => 'On the calendar',
			'calendar.today.week' => 'Week',
			'calendar.today.tasksTitle' => 'Today\'s tasks',
			'calendar.today.tasksCount' => ({required Object done, required Object all}) => '${done} of ${all}',
			'calendar.medicine.purchase' => ({required Object name}) => '${name}: purchase',
			'calendar.medicine.prescriptionEnds' => ({required Object name}) => '${name}: prescription ends',
			'calendar.medicine.detail' => 'Medicine cabinet · Home',
			'calendar.google.overwritten' => ({required Object parts}) => 'Google overwrote your change: ${parts}',
			'calendar.google.parts.title' => 'title',
			'calendar.google.parts.time' => 'time',
			'calendar.google.parts.place' => 'place',
			'calendar.google.parts.notes' => 'note',
			'calendar.google.title' => 'Google Calendar',
			'calendar.google.hint' => 'Your events and the shared "Dom" calendar in both directions. "Dom" is created on the account of the person who set up the household and shared with the other person once they connect theirs. Deadlines from the safe go to "Dom" as all-day events. Each of you connects your own account on your own phone.',
			'calendar.google.unavailable' => 'Google sign-in isn\'t configured in this build of the app.',
			'calendar.google.connect' => 'Connect Google',
			'calendar.google.connected' => ({required Object email}) => 'Connected: ${email}',
			'calendar.google.connectedNoEmail' => 'Connected to Google',
			'calendar.google.syncing' => 'Syncing…',
			'calendar.google.lastSync' => ({required Object time}) => 'Last at ${time}',
			'calendar.google.syncNow' => 'Sync now',
			'calendar.google.reconnect' => 'Sign in again',
			'calendar.google.disconnect' => 'Disconnect',
			'calendar.google.errors.authorization' => 'Google asks you to sign in again.',
			'calendar.google.errors.offline' => 'No connection to Google. Changes will wait.',
			'calendar.google.errors.failed' => 'Sync failed. We\'ll try again.',
			'calendar.google.errors.connect' => 'Could not connect to Google.',
			'camera.title' => 'Photo',
			'camera.reading' => 'Reading the photo…',
			'camera.question' => 'What\'s in the photo?',
			'camera.again' => 'Take the photo again',
			'camera.kinds.receipt' => 'Receipt',
			'camera.kinds.medicine' => 'Medicine box',
			'camera.kinds.document' => 'Document with a deadline (policy, inspection, ID)',
			'camera.kinds.recipe' => 'Recipe',
			'common.appName' => 'Domownik',
			'common.notFound' => 'This page doesn\'t exist',
			'common.undo' => 'Undo',
			'common.close' => 'Close',
			'common.save' => 'Save',
			'common.cancel' => 'Cancel',
			'common.add' => 'Add',
			'common.delete' => 'Delete',
			'common.edit' => 'Edit',
			'common.deleted' => ({required Object name}) => 'Deleted “${name}”',
			'common.tabs.today' => 'Today',
			'common.tabs.shopping' => 'Shopping',
			'common.tabs.calendar' => 'Calendar',
			'common.tabs.expenses' => 'Expenses',
			'common.tabs.more' => 'More',
			'common.camera' => 'Camera',
			'common.back' => 'Back',
			'common.validation.required' => 'Fill in this field',
			'common.validation.email' => 'This doesn\'t look like an e-mail address',
			'common.validation.number' => 'Enter a number',
			'common.validation.time' => 'Enter a time, e.g. 18:30',
			'common.validation.amount' => 'Enter an amount, e.g. 12.50',
			'common.validation.dayOfMonth' => 'Enter a day from 1 to 31',
			'common.loadError' => 'Couldn\'t load the data.',
			'common.dates.months.0' => 'January',
			'common.dates.months.1' => 'February',
			'common.dates.months.2' => 'March',
			'common.dates.months.3' => 'April',
			'common.dates.months.4' => 'May',
			'common.dates.months.5' => 'June',
			'common.dates.months.6' => 'July',
			'common.dates.months.7' => 'August',
			'common.dates.months.8' => 'September',
			'common.dates.months.9' => 'October',
			'common.dates.months.10' => 'November',
			'common.dates.months.11' => 'December',
			'common.dates.monthsOf.0' => 'January',
			'common.dates.monthsOf.1' => 'February',
			'common.dates.monthsOf.2' => 'March',
			'common.dates.monthsOf.3' => 'April',
			'common.dates.monthsOf.4' => 'May',
			'common.dates.monthsOf.5' => 'June',
			'common.dates.monthsOf.6' => 'July',
			'common.dates.monthsOf.7' => 'August',
			'common.dates.monthsOf.8' => 'September',
			'common.dates.monthsOf.9' => 'October',
			'common.dates.monthsOf.10' => 'November',
			'common.dates.monthsOf.11' => 'December',
			'common.dates.weekdaysShort.0' => 'Mon',
			'common.dates.weekdaysShort.1' => 'Tue',
			'common.dates.weekdaysShort.2' => 'Wed',
			'common.dates.weekdaysShort.3' => 'Thu',
			'common.dates.weekdaysShort.4' => 'Fri',
			'common.dates.weekdaysShort.5' => 'Sat',
			'common.dates.weekdaysShort.6' => 'Sun',
			'common.dates.weekdaysLong.0' => 'Monday',
			'common.dates.weekdaysLong.1' => 'Tuesday',
			'common.dates.weekdaysLong.2' => 'Wednesday',
			'common.dates.weekdaysLong.3' => 'Thursday',
			'common.dates.weekdaysLong.4' => 'Friday',
			'common.dates.weekdaysLong.5' => 'Saturday',
			'common.dates.weekdaysLong.6' => 'Sunday',
			'common.dates.monthYear' => ({required Object month, required Object year}) => '${month} ${year}',
			'common.dates.dayMonth' => ({required Object month, required Object day}) => '${month} ${day}',
			'common.dates.dayMonthYear' => ({required Object month, required Object day, required Object year}) => '${month} ${day}, ${year}',
			'common.dates.week' => ({required Object n}) => 'week ${n}',
			'common.dates.today' => 'today',
			'common.dates.tomorrow' => 'tomorrow',
			'common.dates.yesterday' => 'yesterday',
			'common.dates.pickDate' => 'Pick a date',
			'common.dates.previousMonth' => 'Previous month',
			'common.dates.nextMonth' => 'Next month',
			'common.dates.noDate' => 'No date',
			'common.dates.clear' => 'Clear',
			'common.dates.onWeekday.0' => 'on Mondays',
			'common.dates.onWeekday.1' => 'on Tuesdays',
			'common.dates.onWeekday.2' => 'on Wednesdays',
			'common.dates.onWeekday.3' => 'on Thursdays',
			'common.dates.onWeekday.4' => 'on Fridays',
			'common.dates.onWeekday.5' => 'on Saturdays',
			'common.dates.onWeekday.6' => 'on Sundays',
			'common.deadlineTypes.carInsurance' => 'Car insurance',
			'common.deadlineTypes.carInspection' => 'Car inspection',
			'common.deadlineTypes.idCard' => 'ID card',
			'common.deadlineTypes.passport' => 'Passport',
			'common.deadlineTypes.drivingLicence' => 'Driving licence',
			'common.deadlineTypes.warranty' => 'Warranty',
			'common.deadlineTypes.lease' => 'Lease',
			'common.deadlineTypes.internetPhone' => 'Internet & phone',
			'common.deadlineTypes.medicalCheck' => 'Medical check',
			'common.deadlineTypes.subscription' => 'Subscription',
			'common.deadlineTypes.invoice' => 'Invoice',
			'common.deadlineTypes.other' => 'Other',
			'common.inDays' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'today', one: 'tomorrow', other: 'in ${n} days', ), 
			'common.daysAgo' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} day ago', other: '${n} days ago', ), 
			'common.attachments.title' => 'Attachments',
			'common.attachments.addPhoto' => 'Photo',
			'common.attachments.addFile' => 'PDF file',
			'common.attachments.remove' => 'Remove attachment',
			'common.attachments.tooBig' => 'That file is too big. The limit is 15 MB.',
			'common.shared' => 'shared',
			'common.money' => ({required Object amount}) => 'PLN ${amount}',
			'common.expenseCategories.groceries' => 'Groceries',
			'common.expenseCategories.home' => 'Home',
			'common.expenseCategories.bills' => 'Bills',
			'common.expenseCategories.transport' => 'Transport',
			'common.expenseCategories.health' => 'Health',
			'common.expenseCategories.cosmetics' => 'Drugstore',
			'common.expenseCategories.eatingOut' => 'Eating out',
			'common.expenseCategories.entertainment' => 'Entertainment',
			'common.expenseCategories.clothes' => 'Clothes',
			'common.expenseCategories.gifts' => 'Gifts',
			'common.expenseCategories.travel' => 'Travel',
			'common.expenseCategories.other' => 'Other',
			'common.copy' => 'Copy',
			'deadlines.title' => 'Deadline safe',
			'deadlines.subtitle' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'None active · shown in the Home calendar', one: '${n} active · shown in the Home calendar', other: '${n} active · shown in the Home calendar', ), 
			'deadlines.add' => 'Add deadline',
			'deadlines.empty' => 'The safe is empty. Add insurance, car inspection, IDs and warranties, and they\'ll show up in the calendar.',
			'deadlines.groups.week' => 'Within 7 days',
			'deadlines.groups.soon' => 'In the next 2 months',
			'deadlines.groups.later' => 'Later',
			'deadlines.overdue' => 'overdue',
			'deadlines.done' => 'Done',
			'deadlines.doneNext' => ({required Object day}) => 'Done, next one: ${day}',
			'deadlines.repeat.once' => 'one-off',
			'deadlines.repeat.yearly' => 'yearly',
			'deadlines.repeat.everyTwoYears' => 'every 2 years',
			'deadlines.templates.title' => 'Seasonal templates',
			'deadlines.templates.hint' => 'Add in one tap',
			'deadlines.templates.badge' => 'seasonal template',
			'deadlines.templates.tyresSpring' => 'Summer tyres',
			'deadlines.templates.tyresAutumn' => 'Winter tyres',
			'deadlines.templates.pit' => ({required Object year}) => 'Tax return for ${year}',
			'deadlines.templates.radiators' => 'Bleed the radiators',
			'deadlines.templates.medicineCheck' => 'Check the medicine cabinet',
			'deadlines.sheet.newTitle' => 'New deadline',
			'deadlines.sheet.editTitle' => 'Deadline',
			'deadlines.sheet.typeLabel' => 'Type',
			'deadlines.sheet.titleLabel' => 'Name',
			'deadlines.sheet.titleHint' => 'e.g. Car insurance',
			'deadlines.sheet.dueLabel' => 'Date',
			'deadlines.sheet.whoLabel' => 'Whose',
			'deadlines.sheet.repeatLabel' => 'Repeat',
			'deadlines.sheet.notesLabel' => 'Note',
			'deadlines.sheet.notesHint' => 'e.g. the blue car, policy in the drawer',
			'deadlines.reminders.title' => 'Reminders',
			'deadlines.reminders.button' => 'Deadline reminders',
			'deadlines.reminders.hint' => 'When to remind about deadlines of each type. The setting is shared by both of you.',
			'deadlines.reminders.onTheDay' => 'on the day',
			'deadlines.reminders.daysBefore' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} day before', other: '${n} days before', ), 
			'deadlines.deletedInGoogle.message' => ({required Object title}) => '"${title}" was deleted in Google Calendar. Delete it from the safe too?',
			'deadlines.deletedInGoogle.keep' => 'Keep and restore in Google',
			'deadlines.deletedInGoogle.delete' => 'Delete from the safe',
			'expenses.title' => 'Expenses',
			'expenses.monthTotal' => ({required Object month, required Object amount}) => '${month} · total ${amount}',
			'expenses.add' => 'Add expense',
			'expenses.empty' => 'Nothing this month yet. Add a receipt or a quick entry.',
			'expenses.personal.title' => ({required Object name}) => 'Personal: ${name}',
			'expenses.personal.detail' => 'Only the month\'s sum is visible',
			'expenses.personal.hidden' => 'This is the other person\'s personal expense. Only the month\'s sum is visible.',
			'expenses.balance.title' => 'Month balance',
			'expenses.balance.settled' => 'You are settled',
			'expenses.balance.transfer' => ({required Object from, required Object to}) => 'Transfer: ${from} → ${to}',
			'expenses.balance.joint' => ({required Object amount}) => '${amount} from the joint account, outside the balance',
			'expenses.balance.open' => 'Settlement',
			'expenses.due.title' => 'Recurring charges to add',
			'expenses.due.variable' => 'variable amount, enter the real one',
			'expenses.due.add' => 'Add',
			'expenses.due.booked' => ({required Object title}) => 'Added: ${title}',
			'expenses.due.amountTitle' => ({required Object title}) => '${title}: actual amount',
			'expenses.row.joint' => 'joint account',
			'expenses.row.paidBy' => ({required Object name}) => 'paid by ${name}',
			'expenses.row.shared' => ({required Object ratio}) => 'shared ${ratio}',
			'expenses.row.only' => ({required Object name}) => 'only ${name}',
			'expenses.row.custom' => ({required Object ratio}) => 'split ${ratio}',
			'expenses.row.foreign' => ({required Object amount, required Object currency}) => '${amount} ${currency}',
			'expenses.row.items' => 'per line',
			'expenses.edit.newTitle' => 'New expense',
			'expenses.edit.editTitle' => 'Expense',
			'expenses.edit.amountLabel' => 'Amount in PLN',
			'expenses.edit.amountHint' => 'e.g. 86.47',
			'expenses.edit.titleLabel' => 'What',
			'expenses.edit.titleHint' => 'e.g. weekend groceries',
			'expenses.edit.storeLabel' => 'Store',
			'expenses.edit.storeHint' => 'e.g. Biedronka',
			'expenses.edit.dateLabel' => 'Date',
			'expenses.edit.payerLabel' => 'Who paid',
			'expenses.edit.joint' => 'Joint account',
			'expenses.edit.splitLabel' => 'How we split',
			'expenses.edit.splitShared' => ({required Object ratio}) => 'Shared ${ratio}',
			'expenses.edit.splitOnly' => ({required Object name}) => 'Only ${name}',
			'expenses.edit.splitCustom' => 'Other',
			'expenses.edit.customShare' => ({required Object name, required Object percent}) => '${name}: ${percent}%',
			'expenses.edit.less' => ({required Object name}) => 'Less for ${name}',
			'expenses.edit.more' => ({required Object name}) => 'More for ${name}',
			'expenses.edit.categoryLabel' => 'Category',
			'expenses.edit.suggested' => 'suggested from the store',
			'expenses.edit.notesLabel' => 'Note',
			'expenses.edit.share' => ({required Object name, required Object amount}) => '${name}: ${amount}',
			'expenses.edit.debt' => ({required Object from, required Object to, required Object amount}) => 'To pay back: ${from} → ${to}, ${amount}',
			'expenses.edit.noDebt' => 'Nobody owes anything',
			'expenses.edit.jointNote' => 'From the joint account: counts in reports, not in the balance',
			'expenses.edit.duplicate' => ({required Object store, required Object day, required Object amount}) => 'This receipt is already there (${store}, ${day}, ${amount}). Check you didn\'t both add it.',
			'expenses.edit.save' => 'Save expense',
			'expenses.edit.notFound' => 'This expense is gone.',
			'expenses.edit.splitItems' => 'Per line',
			'expenses.charges.title' => 'Recurring charges',
			'expenses.charges.subtitle' => 'Rent, utilities, subscriptions: added with one tap every month',
			'expenses.charges.open' => 'Recurring charges',
			'expenses.charges.empty' => 'Add rent, utilities or subscriptions. Every month they show up in expenses, ready to add.',
			'expenses.charges.add' => 'Add charge',
			'expenses.charges.every' => ({required Object day}) => 'monthly, day ${day}',
			'expenses.charges.variable' => 'variable amount',
			'expenses.charges.paused' => 'paused',
			'expenses.charges.sheet.newTitle' => 'New recurring charge',
			'expenses.charges.sheet.editTitle' => 'Recurring charge',
			'expenses.charges.sheet.titleLabel' => 'Name',
			'expenses.charges.sheet.titleHint' => 'e.g. Rent',
			'expenses.charges.sheet.amountLabel' => 'Amount',
			'expenses.charges.sheet.amountVariableLabel' => 'Approximate amount',
			'expenses.charges.sheet.dayLabel' => 'Day of the month',
			'expenses.charges.sheet.variable' => 'Variable amount (e.g. electricity)',
			'expenses.charges.sheet.active' => 'Active',
			'expenses.ratios.open' => 'Ratios',
			'expenses.ratios.title' => 'Ratios',
			'expenses.ratios.subtitle' => 'How you split shared expenses',
			'expenses.ratios.householdTitle' => 'Household ratio',
			'expenses.ratios.newOnly' => 'Applies to new expenses. Saved ones keep their split.',
			'expenses.ratios.categoriesTitle' => 'Category exceptions',
			'expenses.ratios.categoriesHint' => 'E.g. rent half and half, food by the household ratio.',
			'expenses.ratios.exception' => 'exception',
			'expenses.ratios.likeHouseholdShort' => 'household ratio',
			'expenses.ratios.likeHousehold' => ({required Object ratio}) => 'Household ratio (${ratio})',
			'expenses.ratios.ownRatio' => 'Other ratio',
			'expenses.ratios.categorySaved' => ({required Object category}) => 'Saved: ${category}',
			'expenses.ratios.schemesTitle' => 'Schemes',
			'expenses.ratios.schemesEmpty' => 'Save a scheme from an expense, e.g. Rossmann: only Ola, cosmetics. It fills in by itself at that store.',
			'expenses.ratios.schemeNameLabel' => 'Scheme name',
			'expenses.ratios.schemeNameHint' => 'e.g. Rossmann: cosmetics separately',
			'expenses.ratios.saveScheme' => 'Save as a scheme',
			'expenses.ratios.schemeSaved' => ({required Object name}) => 'Saved scheme ${name}',
			'expenses.ratios.schemeApplied' => ({required Object name}) => 'scheme: ${name}',
			'expenses.ratios.byHousehold' => 'shared by the ratio',
			'expenses.lines.newTitle' => 'New line',
			'expenses.lines.hint' => 'Add only what you split differently. The rest of the receipt is shared.',
			'expenses.lines.nameLabel' => 'Line',
			'expenses.lines.nameHint' => 'e.g. face cream',
			'expenses.lines.priceLabel' => 'Price',
			'expenses.lines.discountLabel' => 'Discount',
			'expenses.lines.discount' => ({required Object amount}) => '−${amount}',
			'expenses.lines.shared' => 'Shared',
			'expenses.lines.rest' => ({required Object amount, required Object ratio}) => 'Rest of the receipt ${amount}, shared ${ratio}',
			'expenses.lines.tooMuch' => ({required Object amount}) => 'The lines are ${amount} over the receipt total',
			'expenses.lines.add' => 'Add a line',
			'expenses.scan.button' => 'Scan a receipt',
			'expenses.scan.check' => 'Receipt read. Check the amount, store and date before saving.',
			'expenses.scan.nothing' => 'Couldn\'t read the receipt. Enter it by hand.',
			'expenses.currency.title' => 'Currency',
			'expenses.currency.converted' => ({required Object amount, required Object rate, required Object day}) => '= ${amount} at the NBP rate ${rate} of ${day}',
			'expenses.currency.loading' => 'Getting the NBP rate…',
			'expenses.currency.offline' => 'No NBP rate. Go online to save.',
			'expenses.inbox.paymentTitle' => ({required Object name}) => 'Payment: ${name}',
			'inbox.title' => 'To review',
			'inbox.subtitle' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'Nothing waiting', one: '${n} message from the Domownik e-mail', other: '${n} messages from the Domownik e-mail', ), 
			'inbox.empty' => 'Empty. Invoices and e-receipts sent to the Domownik address show up here for approval.',
			'inbox.addressTitle' => 'Domownik e-mail',
			'inbox.addressHint' => 'Forward invoices, e-receipts and policies here. Mail from the two of you and from trusted senders in the settings gets in.',
			'inbox.addressMissing' => 'The address shows up when you are online and the server has a mailbox configured.',
			'inbox.copied' => 'Address copied',
			'inbox.from' => ({required Object sender, required Object day}) => 'From ${sender} · ${day}',
			'inbox.due' => ({required Object day}) => 'due ${day}',
			'inbox.kinds.invoice' => 'Invoice',
			'inbox.kinds.receipt' => 'Receipt',
			'inbox.kinds.document' => 'Document',
			'inbox.kinds.unknown' => 'Message',
			'inbox.saveExpense' => 'As expense',
			'inbox.saveDeadline' => 'To the safe',
			'inbox.dismiss' => 'Dismiss',
			'inbox.dismissed' => 'Message dismissed',
			'inbox.trusted.title' => 'Trusted senders',
			'inbox.trusted.hint' => 'Besides the two of you. Enter an address (bills@supplier.com) or a whole domain (@supplier.com).',
			'inbox.trusted.add' => 'Add',
			'inbox.trusted.placeholder' => 'address or @domain',
			'inbox.trusted.remove' => ({required Object sender}) => 'Remove ${sender}',
			'inbox.trusted.invalid' => 'That doesn\'t look like an address or a domain.',
			'inbox.trusted.failed' => 'Could not save. This needs the internet.',
			'inbox.trusted.none' => 'Only your own addresses so far.',
			'medicine.title' => 'Medicine cabinet',
			'medicine.subtitleDiabetes' => ({required Object name}) => '${name} · diabetes care',
			'medicine.subtitleShared' => 'Diabetes and other medicines',
			'medicine.tabs.diabetes' => 'Diabetes',
			'medicine.tabs.medicines' => ({required Object n}) => 'Other medicines · ${n}',
			'medicine.add' => 'Add',
			'medicine.next.title' => 'Next purchase',
			'medicine.next.detail' => ({required Object name, required Object day}) => '${name}, ${day}.',
			'medicine.next.detailEarliest' => ({required Object name, required Object day, required Object earliest}) => '${name}, ${day}. You can go to the pharmacy from ${earliest}.',
			'medicine.next.record' => 'Record purchase',
			'medicine.next.history' => 'History for the doctor',
			'medicine.next.noneTitle' => 'No purchase planned',
			'medicine.next.noneHint' => 'Record a purchase and the app works out when the next one is due.',
			'medicine.prescription.ending' => ({required Object name, required Object when}) => '${name}: prescription ends ${when}',
			'medicine.prescription.ended' => ({required Object name}) => '${name}: prescription has ended',
			'medicine.prescription.hint' => ({required Object day}) => 'Book a visit for a new one before ${day}',
			'medicine.prescription.hintEnded' => 'Book a visit for a new one',
			'medicine.supplies.title' => 'Supplies',
			'medicine.supplies.empty' => 'Add insulin, sensors, strips or needles. The app keeps an eye on prescriptions, purchases and batch dates.',
			'medicine.supplies.batch' => ({required Object date}) => 'batch until ${date}',
			'medicine.supplies.nextPurchase' => ({required Object when}) => 'purchase ${when}',
			'medicine.supplies.presets.insulin' => 'Insulin',
			'medicine.supplies.presets.sensors' => 'Sensors',
			'medicine.supplies.presets.strips' => 'Glucose test strips',
			'medicine.supplies.presets.lancets' => 'Lancets',
			'medicine.supplies.presets.needles' => 'Pen needles',
			'medicine.supplies.presets.infusionSets' => 'Infusion sets',
			'medicine.supplies.presets.patches' => 'Patches',
			'medicine.supplies.stock' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} in stock', other: '${n} in stock', ), 
			'medicine.supplies.change' => ({required Object when}) => 'change ${when}',
			'medicine.supplies.changeOverdue' => 'change overdue',
			'medicine.supplies.short' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Runs out ${n} day before the next purchase', other: 'Runs out ${n} days before the next purchase', ), 
			'medicine.supplies.tooFew' => 'too few',
			'medicine.supplies.used' => 'Opened a new one',
			'medicine.supplies.usedSaved' => ({required Object name}) => '${name}: new piece recorded',
			'medicine.medicines.searchHint' => 'Search by name, substance, note',
			'medicine.medicines.empty' => 'The cabinet is empty. Add medicines with their expiry dates and the app reminds you before they expire.',
			'medicine.medicines.noResults' => 'Nothing matches the search.',
			'medicine.medicines.expiredTitle' => 'Expired',
			'medicine.medicines.expiredHint' => 'Expired medicines go to the collection bin at a pharmacy.',
			'medicine.medicines.validTitle' => 'Medicines',
			'medicine.medicines.expiresOn' => ({required Object date}) => 'valid until ${date}',
			'medicine.medicines.expired' => 'expired',
			'medicine.medicines.runningOut' => 'Running out',
			'medicine.medicines.addedToList' => ({required Object name}) => '${name} is on the shopping list',
			'medicine.sheet.newMedicine' => 'New medicine',
			'medicine.sheet.newSupply' => 'New diabetes supply',
			'medicine.sheet.editTitle' => 'Edit',
			'medicine.sheet.kindLabel' => 'Section',
			'medicine.sheet.nameLabel' => 'Name',
			'medicine.sheet.nameHint' => 'as on the box',
			'medicine.sheet.substanceLabel' => 'Active substance',
			'medicine.sheet.substanceHint' => 'e.g. paracetamol',
			'medicine.sheet.strengthLabel' => 'Form and strength',
			'medicine.sheet.strengthHint' => 'e.g. 500 mg tablets',
			'medicine.sheet.quantityLabel' => 'Quantity',
			'medicine.sheet.quantityHint' => 'e.g. 2 boxes',
			'medicine.sheet.locationLabel' => 'Where',
			'medicine.sheet.locationHint' => 'e.g. fridge, bathroom cabinet',
			'medicine.sheet.whoLabel' => 'For',
			'medicine.sheet.notesLabel' => 'What for, note',
			'medicine.sheet.notesHint' => 'e.g. for fever',
			'medicine.sheet.expiresLabel' => 'Valid until',
			'medicine.sheet.batchLabel' => 'Batch valid until',
			'medicine.sheet.prescriptionLabel' => 'Prescription or order valid until',
			'medicine.sheet.earliestLabel' => 'Next purchase allowed from',
			'medicine.sheet.noDosage' => 'The app never suggests a dosage. Always follow your doctor and the leaflet.',
			'medicine.sheet.stockLabel' => 'In stock',
			'medicine.sheet.stockHint' => 'e.g. 4',
			'medicine.sheet.wearDaysLabel' => 'Days per piece',
			'medicine.sheet.wearDaysHint' => 'e.g. 14 for a sensor',
			'medicine.sheet.countError' => 'Enter a number of pieces or days',
			'medicine.sheet.scan' => 'Scan the box',
			'medicine.sheet.scanCheck' => 'Box read. Check the name and expiry date.',
			'medicine.sheet.scanNothing' => 'Couldn\'t read the box. Enter it by hand.',
			'medicine.purchase.title' => 'Record purchase',
			'medicine.purchase.itemLabel' => 'What',
			'medicine.purchase.dateLabel' => 'When',
			'medicine.purchase.coverageLabel' => 'How long it lasts',
			'medicine.purchase.months' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} month', other: '${n} months', ), 
			'medicine.purchase.quantityLabel' => 'How much',
			'medicine.purchase.quantityHint' => 'e.g. 3 boxes',
			'medicine.purchase.saved' => ({required Object day}) => 'Purchase recorded, next one ${day}',
			'medicine.purchase.noSupplies' => 'Add a diabetes supply first.',
			'medicine.purchase.unitsLabel' => 'Pieces added to stock',
			'medicine.purchase.unitsHint' => 'e.g. 6 sensors',
			'medicine.history.title' => 'Purchases and use',
			'medicine.history.empty' => 'No purchases or use yet.',
			'medicine.history.coverage' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'for ${n} day', other: 'for ${n} days', ), 
			'medicine.history.used' => 'opened a new one',
			'medicine.review.button' => 'Review the cabinet',
			'medicine.review.title' => 'Medicine cabinet review',
			'medicine.review.hint' => 'Go through every medicine. Expired ones go to the collection box at a pharmacy.',
			'medicine.review.progress' => ({required Object done, required Object all}) => 'Reviewed: ${done} of ${all}',
			'medicine.review.keep' => 'Keep',
			'medicine.review.discard' => 'Thrown away',
			'more.title' => 'More',
			'more.modules.recipes' => 'Recipes',
			'more.modules.medicine' => 'Medicine cabinet',
			_ => null,
		} ?? switch (path) {
			'more.modules.deadlines' => 'Deadline safe',
			'more.modules.charges' => 'Recurring charges',
			'more.modules.report' => 'Monthly report',
			'more.modules.inbox' => 'To review',
			'more.modules.settings' => 'Settings',
			'more.inboxBadge' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} to review', other: '${n} to review', ), 
			'onboarding.title' => 'Onboarding',
			'onboarding.step' => ({required Object current, required Object count}) => 'Step ${current} of ${count}',
			'onboarding.next' => 'Next',
			'onboarding.done' => 'Done',
			'onboarding.myNameLabel' => 'What\'s your name?',
			'onboarding.myNameHint' => 'Sam',
			'onboarding.error' => 'That didn\'t work. This step needs the internet, try again.',
			'onboarding.household.title' => 'Your shared home in one app',
			'onboarding.household.subtitle' => 'Recipes, shopping, medicine, deadlines and settlements. Works offline too.',
			'onboarding.household.nameLabel' => 'What do you call your household?',
			'onboarding.household.nameHint' => 'Home',
			'onboarding.household.create' => 'Create household',
			'onboarding.household.haveCode' => 'I have an invitation code',
			'onboarding.join.title' => 'Join a household',
			'onboarding.join.subtitle' => 'Enter the code you got from the other person.',
			'onboarding.join.codeLabel' => 'Invitation code',
			'onboarding.join.codeHint' => 'K7Q2PX',
			'onboarding.join.join' => 'Join',
			'onboarding.join.back' => 'Create a new household',
			'onboarding.invite.title' => 'Invite the other person',
			'onboarding.invite.subtitle' => 'Send them this code. After signing in they choose “I have an invitation code”.',
			'onboarding.invite.codeLabel' => 'Invitation code',
			'onboarding.invite.copy' => 'Copy code',
			'onboarding.invite.retry' => 'Try again',
			'onboarding.invite.validity' => 'The code works for 7 days. You can make a new one in settings.',
			'onboarding.calendars.title' => 'Calendars',
			'onboarding.calendars.subtitle' => 'Your Google calendars and the shared “Home” calendar.',
			'onboarding.calendars.later' => 'You\'ll connect Google in settings. Until then events and deadlines are saved in Domownik.',
			'onboarding.cookidoo.title' => 'Cookidoo',
			'onboarding.cookidoo.subtitle' => 'Ingredients from Cookidoo land on the shopping list.',
			'onboarding.cookidoo.later' => 'You\'ll add the Cookidoo account in settings, one per household. The shopping list works without it.',
			'onboarding.ratio.title' => 'How do you split shared expenses?',
			'onboarding.ratio.subtitle' => 'The first number is your share. You can change it later from a chosen month.',
			'onboarding.ratio.hint' => 'Category and single-expense exceptions are set with the expenses.',
			'recipes.title' => 'Recipes',
			'recipes.searchHint' => 'Search by name, ingredient or tag',
			'recipes.favorites' => 'Favourites',
			'recipes.add' => 'Add recipe',
			'recipes.empty' => 'No recipes yet. Add the first one and send its ingredients to the list in one tap.',
			'recipes.noResults' => 'Nothing matches your search.',
			'recipes.minutes' => ({required Object n}) => '${n} min',
			'recipes.servings' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} serving', other: '${n} servings', ), 
			'recipes.cooked' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'cooked once', other: 'cooked ${n} times', ), 
			'recipes.lastCooked' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'last today', one: 'last yesterday', other: 'last ${n} days ago', ), 
			'recipes.neverCooked' => 'not cooked yet',
			'recipes.ingredients' => 'Ingredients',
			'recipes.steps' => 'Steps',
			'recipes.notes' => 'Note',
			'recipes.ratings' => 'Ratings',
			'recipes.rating' => ({required Object name, required Object rating}) => '${name} ${rating}/5',
			'recipes.onList' => 'on the list',
			'recipes.missing' => 'missing',
			'recipes.markMissingHint' => 'Tap an ingredient you don\'t have at home.',
			'recipes.addMissing' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Add ${n} missing item to the list', other: 'Add ${n} missing items to the list', ), 
			'recipes.addedToList' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Added ${n} ingredient to the list', other: 'Added ${n} ingredients to the list', ), 
			'recipes.cook' => 'Cook',
			'recipes.favorite' => 'Add to favourites',
			'recipes.unfavorite' => 'Remove from favourites',
			'recipes.lessServings' => 'Fewer servings',
			'recipes.moreServings' => 'More servings',
			'recipes.notFound' => 'This recipe no longer exists.',
			'recipes.edit.newTitle' => 'New recipe',
			'recipes.edit.editTitle' => 'Edit recipe',
			'recipes.edit.titleLabel' => 'Name',
			'recipes.edit.titleHint' => 'e.g. Sour rye soup',
			'recipes.edit.servingsLabel' => 'Servings',
			'recipes.edit.minutesLabel' => 'Time (min)',
			'recipes.edit.sourceLabel' => 'Source',
			'recipes.edit.sourceHint' => 'e.g. from mum, a website',
			'recipes.edit.sourceUrlLabel' => 'Link',
			'recipes.edit.tagsLabel' => 'Tags',
			'recipes.edit.tagsHint' => 'dinner, quick, Thermomix',
			'recipes.edit.ingredientsLabel' => 'Ingredients, one per line',
			'recipes.edit.ingredientsHint' => '300 g white sausage\n2 onions\nSauce:\n1 tbsp honey',
			'recipes.edit.stepsLabel' => 'Steps, one per line',
			'recipes.edit.stepsHint' => 'Fry the onion in butter.\nAdd water and simmer for 20 minutes.',
			'recipes.edit.notesLabel' => 'Note',
			'recipes.edit.notesHint' => 'e.g. use less salt',
			'recipes.edit.deleteRecipe' => 'Delete recipe',
			'recipes.edit.import.title' => 'Recipe from the web',
			'recipes.edit.import.hint' => 'Paste a link to a recipe',
			'recipes.edit.import.button' => 'Fill in from the link',
			'recipes.edit.import.invalidUrl' => 'That doesn\'t look like a link to a page.',
			'recipes.edit.import.notFound' => 'There\'s no recipe on this page that I can read.',
			'recipes.edit.import.unreachable' => 'Couldn\'t open this page.',
			'recipes.edit.import.offline' => 'Getting a recipe needs the internet.',
			'recipes.edit.photo' => 'Recipe from a photo',
			'recipes.cooking.stepOf' => ({required Object current, required Object total}) => 'Step ${current} of ${total}',
			'recipes.cooking.next' => 'Next',
			'recipes.cooking.previous' => 'Back',
			'recipes.cooking.startTimer' => 'Start timer',
			'recipes.cooking.stopTimer' => 'Stop',
			'recipes.cooking.timerDone' => 'Time\'s up',
			'recipes.cooking.finish' => 'Done, rate the dish',
			'recipes.cooking.rateTitle' => 'How was it?',
			'recipes.cooking.rateStar' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} star', other: '${n} stars', ), 
			'recipes.cooking.saveCooked' => 'Save that we cooked it',
			'reminders.channel' => 'Reminders',
			'reminders.channelDescription' => 'Deadlines, prescriptions, purchases, medicines and settling the month',
			'reminders.deadline' => ({required Object when, required Object day}) => 'Due ${when}, ${day}',
			'reminders.expiry' => ({required Object day}) => 'Expires on ${day}. Check the cabinet.',
			'reminders.prescriptionTitle' => ({required Object name}) => '${name}: prescription ending',
			'reminders.prescription' => ({required Object day}) => 'Book a visit for a new one before ${day}.',
			'reminders.purchaseTitle' => ({required Object name, required Object when}) => '${name}: purchase ${when}',
			'reminders.purchase' => 'Record the purchase in the cabinet and the app works out the next one.',
			'reminders.changeTitle' => ({required Object name}) => '${name}: change today',
			'reminders.change' => 'After putting on a new one, tap “Opened a new one”.',
			'reminders.settlementTitle' => ({required Object month}) => 'Time to settle: ${month}',
			'reminders.settlement' => 'The balance and the transfer are waiting in expenses.',
			'reminders.reviewTitle' => 'Medicine cabinet review',
			'reminders.review' => 'Check the expiry dates. Expired medicines go to the collection box at a pharmacy.',
			'reminders.sundayTitle' => 'Shops are closed on Sunday',
			'reminders.sunday' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'There is ${n} item on the shopping list.', other: 'There are ${n} items on the shopping list.', ), 
			'reminders.actions.done' => 'Done',
			'reminders.actions.snooze' => 'Remind me tomorrow',
			'reminders.tasksChannel' => 'Tasks',
			'reminders.tasksChannelDescription' => 'Tasks and requests from the other person',
			'reminders.taskForYou' => ({required Object name}) => '${name}: a new task for you',
			'reminders.suggestion.complete' => ({required Object name}) => '${name} asks to tick off a task',
			'reminders.suggestion.delete' => ({required Object name}) => '${name} asks to delete a task',
			'reminders.suggestion.moveToShared' => ({required Object name}) => '${name} asks to move a task to the shared list',
			'reports.title' => 'Monthly report',
			'reports.subtitle' => ({required Object month}) => '${month}',
			'reports.total' => 'Spent in total',
			'reports.vsPrevious' => ({required Object change}) => '${change} compared with the month before',
			'reports.sameAsPrevious' => 'The same as the month before',
			'reports.noPrevious' => 'No data from the month before',
			'reports.split.title' => 'Shared and personal',
			'reports.split.shared' => 'Shared',
			'reports.split.joint' => 'From the joint account',
			'reports.split.personal' => ({required Object name}) => 'Personal: ${name}',
			'reports.categories' => 'Categories',
			'reports.stores' => 'Stores',
			'reports.storeCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} expense', other: '${n} expenses', ), 
			'reports.changes.title' => 'What changed',
			'reports.changes.up' => ({required Object category, required Object amount}) => 'More: ${category} (+${amount})',
			'reports.changes.down' => ({required Object category, required Object amount}) => 'Less: ${category} (−${amount})',
			'reports.changes.none' => 'No big changes.',
			'reports.settlement.title' => 'Settlement',
			'reports.settlement.settled' => 'You are settled',
			'reports.settlement.transfer' => ({required Object from, required Object to, required Object amount}) => '${from} → ${to}: ${amount}',
			'reports.settlement.open' => 'The month is still open',
			'reports.settlement.closed' => 'Closed',
			'reports.settlement.transferred' => 'Transfer done',
			'reports.settlement.notTransferred' => 'No transfer yet',
			'reports.settlement.openButton' => 'Open the settlement',
			'reports.home.title' => 'Around the home',
			'reports.home.deadlines' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'No deadline was dealt with', one: '${n} deadline dealt with', other: '${n} deadlines dealt with', ), 
			'reports.home.medicines' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, zero: 'No medicine is about to expire', one: '${n} medicine is about to expire', other: '${n} medicines are about to expire', ), 
			'reports.home.recipe' => ({required num n, required Object name}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Cooked most: ${name} (${n} time)', other: 'Cooked most: ${name} (${n} times)', ), 
			'search.title' => 'Search',
			'search.button' => 'Search Domownik',
			'search.hint' => 'Recipe, medicine, deadline, task, expense…',
			'search.start' => 'Type at least two letters',
			'search.empty' => 'Nothing found',
			'search.ingredient' => ({required Object name}) => 'ingredient: ${name}',
			'search.done' => 'done',
			'search.kinds.recipes' => 'Recipes',
			'search.kinds.medicines' => 'Medicine cabinet',
			'search.kinds.deadlines' => 'Deadlines',
			'search.kinds.tasks' => 'Tasks',
			'search.kinds.expenses' => 'Expenses',
			'settings.title' => 'Settings',
			'settings.appearance.title' => 'Appearance',
			'settings.appearance.themeSystem' => 'System',
			'settings.appearance.themeLight' => 'Light',
			'settings.appearance.themeDark' => 'Dark',
			'settings.language.title' => 'Language',
			'settings.language.device' => 'Like the phone',
			'settings.language.pl' => 'Polski',
			'settings.language.en' => 'English',
			'settings.household.title' => 'Household',
			'settings.household.newInvite' => 'New invitation code',
			'settings.household.inviteError' => 'Getting a code needs the internet.',
			'settings.household.waitingForPartner' => 'The other person hasn\'t joined yet.',
			'settings.household.ratio' => 'Split of shared expenses',
			'settings.household.changeRatio' => 'Change',
			'settings.connections' => 'Connections',
			'settings.board.title' => 'Board mode',
			'settings.board.hint' => 'The Today screen full screen, e.g. on a tablet in the hallway. The screen stays on.',
			'settings.board.open' => 'Start board mode',
			'settings.export.title' => 'Data export',
			'settings.export.hint' => 'Everything in one ZIP file: data as JSON plus photos and PDFs. The other person\'s personal expenses stay out of it.',
			'settings.export.button' => 'Export everything',
			'settings.export.working' => ({required Object done, required Object total}) => 'Packing files: ${done} of ${total}',
			'settings.export.failed' => 'Could not prepare the export.',
			'settings.export.fileName' => ({required Object date}) => 'domownik-${date}.zip',
			'settings.export.readme' => 'Domownik export.\n\ndata/*.json - every table as a list of JSON records (amounts in grosze, dates in UTC).\nfiles/ - photos and PDFs, at the paths in the storagePath field of data/attachments.json.\nmanifest.json - export time, record and file counts, files that could not be downloaded.\n',
			'settings.signOut' => 'Sign out',
			'settlement.title' => 'Settlement',
			'settlement.subtitle' => ({required Object month, required Object ratio}) => '${month} · ratio ${ratio}',
			'settlement.transfer' => ({required Object from, required Object to}) => 'Transfer: ${from} → ${to}',
			'settlement.settled' => 'You are settled',
			'settlement.closed' => ({required Object day}) => 'Closed ${day}',
			'settlement.transferred' => ({required Object day}) => 'Transferred ${day}',
			'settlement.notTransferred' => 'Not transferred yet',
			'settlement.changedAfterClosing' => ({required Object amount, required Object month}) => 'After closing, the expenses changed the balance by ${amount}. The difference goes to the ${month} settlement as a correction.',
			'settlement.review' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'To review: ${n} possible duplicate', other: 'To review: ${n} possible duplicates', ), 
			'settlement.steps.title' => 'Step by step',
			'settlement.steps.paid' => 'Paid, shared',
			'settlement.steps.share' => ({required Object ratio}) => 'Share ${ratio}',
			'settlement.steps.shareMixed' => 'Share',
			'settlement.steps.difference' => 'Difference',
			'settlement.steps.forOther' => 'For the other person',
			'settlement.steps.balance' => 'Balance',
			'settlement.steps.hint' => ({required Object amount}) => 'Shared total ${amount}. Tap a number to see the expenses behind it.',
			'settlement.steps.correction' => 'Corrections from earlier months',
			'settlement.categories.title' => 'Shared by category',
			'settlement.categories.mixed' => 'mixed',
			'settlement.categories.joint' => 'Joint account, outside the balance',
			'settlement.empty' => 'No shared expenses to settle this month.',
			'settlement.close' => 'Close the month',
			'settlement.closedMessage' => ({required Object month}) => 'Settlement closed: ${month}',
			'settlement.markTransferred' => 'Transfer done',
			'settlement.unmarkTransferred' => 'Undo transfer done',
			'settlement.reopen' => 'Reopen',
			'settlement.reopenedMessage' => ({required Object month}) => 'Reopened: ${month}',
			'settlement.expensesOf' => ({required Object label, required Object name}) => '${label}: ${name}',
			'settlement.export.title' => ({required Object month}) => 'Settlement: ${month}',
			'settlement.export.date' => 'Date',
			'settlement.export.what' => 'What',
			'settlement.export.store' => 'Store',
			'settlement.export.category' => 'Category',
			'settlement.export.payer' => 'Paid by',
			'settlement.export.split' => 'Split',
			'settlement.export.amount' => 'Amount',
			'settlement.export.share' => ({required Object name}) => 'Share: ${name}',
			'settlement.export.joint' => 'Joint account',
			'settlement.export.splitShared' => 'shared',
			'settlement.export.splitOnly' => ({required Object name}) => 'only ${name}',
			'settlement.export.splitCustom' => 'custom',
			'settlement.export.splitItems' => 'per line',
			'settlement.export.paid' => 'Shared paid (P)',
			'settlement.export.shareOfShared' => 'Share of shared (U)',
			'settlement.export.forOther' => 'For the other one (Z)',
			'settlement.export.balance' => 'Balance',
			'settlement.export.button' => 'Export to a spreadsheet',
			'settlement.export.fileName' => ({required Object month}) => 'domownik-settlement-${month}.xlsx',
			'settlement.export.range' => 'Export several months',
			'settlement.export.rangeTitle' => 'Export to a spreadsheet',
			'settlement.export.from' => 'From',
			'settlement.export.to' => 'To',
			'settlement.export.month' => 'Month',
			'settlement.export.monthsTitle' => ({required Object from, required Object to}) => 'Months ${from} – ${to}',
			'settlement.export.correction' => 'Corrections',
			'settlement.export.status' => 'Status',
			'settlement.export.statusClosed' => 'closed',
			'settlement.export.statusOpen' => 'open',
			'settlement.export.rangeFileName' => ({required Object from, required Object to}) => 'domownik-settlement-${from}-${to}.xlsx',
			'settlement.export.create' => 'Export',
			'settlement.qr.button' => 'Transfer QR',
			'settlement.qr.account' => 'Account number',
			'settlement.qr.accountHint' => '26 digits',
			'settlement.qr.name' => 'Recipient',
			'settlement.qr.blik' => 'BLIK phone',
			'settlement.qr.blikHint' => 'optional',
			'settlement.qr.missing' => 'Enter the 26-digit account number and the recipient\'s name to show a code the bank app can scan.',
			'settlement.qr.save' => 'Remember on this phone',
			'settlement.qr.saved' => 'Transfer details saved',
			'settlement.qr.copyBlik' => 'Copy BLIK number',
			'settlement.request.button' => 'Send a transfer request',
			'settlement.request.message' => ({required Object month, required Object from, required Object to, required Object amount}) => '${month}: transfer ${from} → ${to}, ${amount}. The settlement is in Domownik.',
			'settlement.approve' => 'Approve the balance',
			'settlement.withdraw' => 'Withdraw approval',
			'settlement.approval.waiting' => ({required Object name}) => 'Waiting for approval: ${name}',
			'settlement.approval.approved' => ({required Object name}) => '${name}: approved',
			'settlement.approval.stale' => ({required Object name, required Object amount}) => '${name} approved ${amount}, but the balance has changed',
			'settlement.approval.both' => 'You have both approved the balance. Close the month.',
			'settlement.openReport' => 'Monthly report',
			'shopping.title' => 'Shopping list',
			'shopping.summary' => ({required Object toBuy, required Object checked}) => '${toBuy} to buy · ${checked} checked',
			'shopping.quickAddHint' => 'Add an item, e.g. 2 l milk',
			'shopping.quickAddLabel' => 'Add an item',
			'shopping.storeOrderHint' => 'Sections in the order of your route',
			'shopping.noStore' => 'Add a store',
			'shopping.noStoreHint' => 'Set the sections in the order of your route',
			'shopping.checkedSection' => 'Checked',
			'shopping.checkedBy' => ({required Object name}) => 'checked by ${name}',
			'shopping.addReceipt' => 'Add receipt',
			'shopping.clearChecked' => 'Clear checked',
			'shopping.cleared' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Removed ${n} item', other: 'Removed ${n} items', ), 
			'shopping.empty' => 'The list is empty. Add something above or add ingredients from a recipe.',
			'shopping.recipes' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} recipe', other: '${n} recipes', ), 
			'shopping.itemCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} item', other: '${n} items', ), 
			'shopping.sources.manual' => 'by hand',
			'shopping.sources.recipe' => 'recipe',
			'shopping.sources.cookidoo' => 'Cookidoo',
			'shopping.sources.medicine' => 'medicine',
			'shopping.sections.vegetables' => 'Fruit & vegetables',
			'shopping.sections.bakery' => 'Bakery',
			'shopping.sections.dairy' => 'Dairy',
			'shopping.sections.meat' => 'Meat & fish',
			'shopping.sections.dry' => 'Dry goods',
			'shopping.sections.frozen' => 'Frozen',
			'shopping.sections.drinks' => 'Drinks',
			'shopping.sections.sweets' => 'Sweets & snacks',
			'shopping.sections.household' => 'Household',
			'shopping.sections.cosmetics' => 'Toiletries',
			'shopping.sections.pharmacy' => 'Pharmacy',
			'shopping.sections.other' => 'Other',
			'shopping.stores.title' => 'Stores',
			'shopping.stores.newStore' => 'New store',
			'shopping.stores.nameLabel' => 'Store name',
			'shopping.stores.nameHint' => 'e.g. Tesco, High Street',
			'shopping.stores.orderTitle' => 'Section order',
			'shopping.stores.orderHint' => 'Drag the sections into the order you pass them.',
			'shopping.stores.deleteStore' => 'Delete store',
			'shopping.item.title' => 'Item',
			'shopping.item.nameLabel' => 'Name',
			'shopping.item.quantityLabel' => 'Quantity',
			'shopping.item.unitLabel' => 'Unit',
			'shopping.item.sectionLabel' => 'Section',
			'shopping.item.addedBy' => ({required Object name}) => 'Added by ${name}',
			'shopping.cookidoo.title' => 'Cookidoo',
			'shopping.cookidoo.hint' => 'Recipes on your Cookidoo shopping list come to your list, and check-offs go back to Cookidoo. One account per household. The password goes only to Vorwerk; we don\'t store it. This is an unofficial connection: if Vorwerk changes something, the list keeps working without Cookidoo.',
			'shopping.cookidoo.email' => 'Cookidoo e-mail',
			'shopping.cookidoo.password' => 'Password',
			'shopping.cookidoo.connect' => 'Connect',
			'shopping.cookidoo.connected' => ({required Object email}) => 'Connected as ${email}',
			'shopping.cookidoo.pushAdditional' => 'Also send items added by hand to "additional items"',
			'shopping.cookidoo.syncNow' => 'Sync now',
			'shopping.cookidoo.disconnect' => 'Disconnect',
			'shopping.cookidoo.offline' => 'Cookidoo: no connection',
			'shopping.cookidoo.needsInternet' => 'Connecting to Cookidoo needs the internet.',
			'shopping.cookidoo.errors.signInFailed' => 'Cookidoo didn\'t accept the sign-in. Check the e-mail and password, or connect again.',
			'shopping.cookidoo.errors.unreachable' => 'Cookidoo isn\'t answering right now. The list keeps working; we\'ll try later.',
			'shopping.cookidoo.errors.notConnected' => 'No Cookidoo account is connected.',
			'shopping.cookidoo.errors.notMember' => 'You don\'t have access to this household.',
			'shortcuts.actions.receipt' => 'Add a receipt',
			'shortcuts.actions.shopping' => 'Shopping list',
			'shortcuts.actions.expense' => 'New expense',
			'shortcuts.widgets.shopping' => 'Shopping list',
			'shortcuts.widgets.shoppingEmpty' => 'All bought',
			'shortcuts.widgets.more' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'and ${n} more item', other: 'and ${n} more items', ), 
			'shortcuts.widgets.tasks' => 'Today\'s tasks',
			'shortcuts.widgets.tasksEmpty' => 'Nothing for today',
			'shortcuts.widgets.overdue' => 'overdue',
			'shortcuts.widgets.supplies' => 'Diabetes supplies',
			'shortcuts.widgets.suppliesEmpty' => 'No purchases planned',
			'shortcuts.widgets.purchase' => ({required Object when}) => 'buy ${when}',
			'shortcuts.widgets.balance' => ({required Object month}) => 'Balance: ${month}',
			'shortcuts.widgets.deadlines' => 'Next deadlines',
			'shortcuts.widgets.deadlinesEmpty' => 'Nothing in the safe',
			'shortcuts.widgets.newExpense' => 'New expense',
			'shortcuts.share.sender' => 'Shared from the phone',
			'shortcuts.share.saved' => 'Added to “To review”',
			'shortcuts.share.failed' => 'Could not keep the shared file',
			'shortcuts.voice.added' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: 'Added ${n} item to the list', other: 'Added ${n} items to the list', ), 
			'today.title' => 'Today',
			'today.modules.recipes' => 'Recipes',
			'today.modules.recipesStatus' => 'Your recipe base',
			'today.modules.deadlines' => 'Deadlines',
			'today.modules.deadlinesEmpty' => 'Nothing in the safe',
			'today.modules.medicine' => 'Medicine cabinet',
			'today.modules.medicineEmpty' => 'Medicines and diabetes supplies',
			'today.modules.medicineExpired' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} expired', other: '${n} expired', ), 
			'today.modules.medicinePurchase' => ({required Object when}) => 'purchase ${when}',
			'today.modules.shopping' => 'Shopping list',
			'today.modules.shoppingEmpty' => 'The list is empty',
			'today.modules.shoppingCount' => ({required num n}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${n} item', other: '${n} items', ), 
			'today.date' => ({required Object weekday, required Object day}) => '${weekday}, ${day}',
			'today.balance.settled' => 'You are settled',
			'today.balance.owesYou' => ({required Object name}) => '${name} owes you',
			'today.balance.youOwe' => ({required Object name}) => 'You owe ${name}',
			'today.balance.monthSoFar' => ({required num n, required Object month}) => (_root.$meta.cardinalResolver ?? PluralResolvers.cardinal('en'))(n, one: '${month} so far · ${n} expense', other: '${month} so far · ${n} expenses', ), 
			'today.balance.open' => 'Breakdown',
			'today.sync.synced' => 'synced',
			'today.sync.pending' => 'syncing',
			'today.sync.offline' => 'offline',
			'today.report.title' => ({required Object month}) => 'Report for ${month}',
			'today.report.hint' => 'Expenses, categories and the settlement',
			'today.board.exit' => 'Leave board mode',
			_ => null,
		};
	}
}
