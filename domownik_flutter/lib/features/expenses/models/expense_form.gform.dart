// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'expense_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactiveExpenseFormFormConsumer extends StatelessWidget {
  const ReactiveExpenseFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, ExpenseFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveExpenseFormForm.of(context);

    if (formModel is! ExpenseFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class ExpenseFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const ExpenseFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final ExpenseFormForm form;
}

class ReactiveExpenseFormForm extends StatelessWidget {
  const ReactiveExpenseFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final ExpenseFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static ExpenseFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<ExpenseFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<ExpenseFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as ExpenseFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return ExpenseFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactiveExpenseFormFormExt on BuildContext {
  ExpenseFormForm? expenseFormFormWatch() => ReactiveExpenseFormForm.of(this);

  ExpenseFormForm? expenseFormFormRead() => ReactiveExpenseFormForm.of(this, listen: false);
}

class ExpenseFormFormBuilder extends StatefulWidget {
  const ExpenseFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final ExpenseForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, ExpenseFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, ExpenseFormForm formModel)? initState;

  @override
  _ExpenseFormFormBuilderState createState() => _ExpenseFormFormBuilderState();
}

class _ExpenseFormFormBuilderState extends State<ExpenseFormFormBuilder> {
  late ExpenseFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = ExpenseFormForm(ExpenseFormForm.formElements(widget.model), null, null, initialModel: widget.model);

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logExpenseFormForm.onRecord.listen((LogRecord e) {
      // use `dumpErrorToConsole` for severe messages to ensure that severe
      // exceptions are formatted consistently with other Flutter examples and
      // avoids printing duplicate exceptions
      if (e.level >= Level.SEVERE) {
        final Object? error = e.error;
        FlutterError.dumpErrorToConsole(
          FlutterErrorDetails(
            exception: error is Exception ? error : Exception(error),
            stack: e.stackTrace,
            library: e.loggerName,
            context: ErrorDescription(e.message),
          ),
        );
      } else {
        log(
          e.message,
          time: e.time,
          sequenceNumber: e.sequenceNumber,
          level: e.level.value,
          name: e.loggerName,
          zone: e.zone,
          error: e.error,
          stackTrace: e.stackTrace,
        );
      }
    });

    super.initState();
  }

  @override
  void didUpdateWidget(covariant ExpenseFormFormBuilder oldWidget) {
    if (widget.model != oldWidget.model) {
      _formModel
        ..updateValue(widget.model)
        ..commitInitial(widget.model);
    }

    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _formModel.form.dispose();
    _logSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ReactiveExpenseFormForm(
      key: ObjectKey(_formModel),
      form: _formModel,
      // canPop: widget.canPop,
      // onPopInvoked: widget.onPopInvoked,
      child: ReactiveFormBuilder(
        form: () => _formModel.form,
        canPop: widget.canPop,
        onPopInvokedWithResult: widget.onPopInvokedWithResult,
        builder: (context, formGroup, child) => widget.builder(context, _formModel, widget.child),
        child: widget.child,
      ),
    );
  }
}

final _logExpenseFormForm = Logger.detached('ExpenseFormForm');

class ExpenseFormForm implements FormModel<ExpenseForm, ExpenseForm> {
  ExpenseFormForm(this.form, this.path, this._formModel, {ExpenseForm? initialModel}) : _ownInitialModel = initialModel;

  static const String amountControlName = "amount";

  static const String titleControlName = "title";

  static const String storeControlName = "store";

  static const String notesControlName = "notes";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  ExpenseForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = ExpenseFormForm.formElements(_ownInitialModel).rawValue;

  String amountControlPath() => pathBuilder(amountControlName);

  String titleControlPath() => pathBuilder(titleControlName);

  String storeControlPath() => pathBuilder(storeControlName);

  String notesControlPath() => pathBuilder(notesControlName);

  String get _amountValue => amountControl.value ?? "";

  String get _titleValue => titleControl.value ?? "";

  String get _storeValue => storeControl.value ?? "";

  String get _notesValue => notesControl.value ?? "";

  String get _amountRawValue => amountControl.value ?? "";

  String get _titleRawValue => titleControl.value ?? "";

  String get _storeRawValue => storeControl.value ?? "";

  String get _notesRawValue => notesControl.value ?? "";

  bool get containsAmount {
    try {
      form.control(amountControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsTitle {
    try {
      form.control(titleControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsStore {
    try {
      form.control(storeControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsNotes {
    try {
      form.control(notesControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> get amountErrors => amountControl.errors;

  Map<String, dynamic> get titleErrors => titleControl.errors;

  Map<String, dynamic> get storeErrors => storeControl.errors;

  Map<String, dynamic> get notesErrors => notesControl.errors;

  void get amountFocus => form.focus(amountControlPath());

  void get titleFocus => form.focus(titleControlPath());

  void get storeFocus => form.focus(storeControlPath());

  void get notesFocus => form.focus(notesControlPath());

  void amountValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    amountControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void titleValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    titleControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void storeValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    storeControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void notesValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    notesControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void amountValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    amountControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void titleValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    titleControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void storeValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    storeControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void notesValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    notesControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void amountValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => amountControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void titleValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => titleControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void storeValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => storeControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void notesValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => notesControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  FormControl<String> get amountControl => form.control(amountControlPath()) as FormControl<String>;

  FormControl<String> get titleControl => form.control(titleControlPath()) as FormControl<String>;

  FormControl<String> get storeControl => form.control(storeControlPath()) as FormControl<String>;

  FormControl<String> get notesControl => form.control(notesControlPath()) as FormControl<String>;

  void amountSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      amountControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      amountControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void titleSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      titleControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      titleControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void storeSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      storeControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      storeControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void notesSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      notesControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      notesControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  @override
  ExpenseForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logExpenseFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return ExpenseForm(amount: _amountValue, title: _titleValue, store: _storeValue, notes: _notesValue);
  }

  @override
  ExpenseForm get rawModel {
    return ExpenseForm(amount: _amountRawValue, title: _titleRawValue, store: _storeRawValue, notes: _notesRawValue);
  }

  @override
  void toggleDisabled({bool updateParent = true, bool emitEvent = true}) {
    if (_disabled.isEmpty) {
      currentForm.controls.forEach((key, control) {
        _disabled[key] = control.disabled;
      });

      currentForm.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      currentForm.controls.forEach((key, control) {
        if (_disabled[key] == false) {
          currentForm.controls[key]?.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
        }

        _disabled.remove(key);
      });
    }
  }

  @override
  bool equalsTo(ExpenseForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(currentForm.rawValue, ExpenseFormForm.formElements(other).rawValue);
  }

  @override
  void submit({required void Function(ExpenseForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logExpenseFormForm.info('Errors');
      _logExpenseFormForm.info('┗━━ ${form.errors}');
      onNotValid?.call();
    }
  }

  @override
  bool get hasChanged {
    return !const DeepCollectionEquality().equals(currentForm.rawValue, FormModel.sliceByPath(initialRawValue, path));
  }

  @override
  Map<String, Object?> get initialRawValue {
    return _formModel != null ? _formModel!.initialRawValue : _ownInitialRawValue;
  }

  ExpenseForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([ExpenseForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = ExpenseFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(ExpenseForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm.updateValue(
    ExpenseFormForm.formElements(value).rawValue,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  @override
  void upsertValue(ExpenseForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = ExpenseFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({ExpenseForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(ExpenseForm? expenseForm) => FormGroup(
    {
      amountControlName: FormControl<String>(
        value: expenseForm?.amount,
        validators: [RequiredValidator(), AmountValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      titleControlName: FormControl<String>(
        value: expenseForm?.title,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      storeControlName: FormControl<String>(
        value: expenseForm?.store,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      notesControlName: FormControl<String>(
        value: expenseForm?.notes,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
    },
    validators: [],
    asyncValidators: [],
    asyncValidatorsDebounceTime: 250,
    disabled: false,
  );
}

class ReactiveExpenseFormFormArrayBuilder<ReactiveExpenseFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveExpenseFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveExpenseFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveExpenseFormFormArrayBuilderT>? Function(ExpenseFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, ExpenseFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactiveExpenseFormFormArrayBuilderT> control,
    ReactiveExpenseFormFormArrayBuilderT? item,
    ExpenseFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveExpenseFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveExpenseFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveExpenseFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveExpenseFormFormArrayBuilder2<ReactiveExpenseFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveExpenseFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveExpenseFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveExpenseFormFormArrayBuilderT>? Function(ExpenseFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, ExpenseFormForm formModel}) params)? builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactiveExpenseFormFormArrayBuilderT> control,
      ReactiveExpenseFormFormArrayBuilderT? item,
      ExpenseFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveExpenseFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveExpenseFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveExpenseFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null
          ? (context, itemList) => builder((context: context, itemList: itemList, formModel: formModel))
          : null,
      itemBuilder: (context, i, control, item) =>
          itemBuilder((context: context, i: i, control: control, item: item, formModel: formModel)),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveExpenseFormFormFormGroupArrayBuilder<ReactiveExpenseFormFormFormGroupArrayBuilderT>
    extends StatelessWidget {
  const ReactiveExpenseFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveExpenseFormFormFormGroupArrayBuilderT>>? extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveExpenseFormFormFormGroupArrayBuilderT>> Function(
    ExpenseFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, ExpenseFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactiveExpenseFormFormFormGroupArrayBuilderT? item,
    ExpenseFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveExpenseFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactiveExpenseFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
