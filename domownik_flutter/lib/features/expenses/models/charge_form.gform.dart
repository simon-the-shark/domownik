// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'charge_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactiveChargeFormFormConsumer extends StatelessWidget {
  const ReactiveChargeFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, ChargeFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveChargeFormForm.of(context);

    if (formModel is! ChargeFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class ChargeFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const ChargeFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final ChargeFormForm form;
}

class ReactiveChargeFormForm extends StatelessWidget {
  const ReactiveChargeFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final ChargeFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static ChargeFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<ChargeFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<ChargeFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as ChargeFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return ChargeFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactiveChargeFormFormExt on BuildContext {
  ChargeFormForm? chargeFormFormWatch() => ReactiveChargeFormForm.of(this);

  ChargeFormForm? chargeFormFormRead() => ReactiveChargeFormForm.of(this, listen: false);
}

class ChargeFormFormBuilder extends StatefulWidget {
  const ChargeFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final ChargeForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, ChargeFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, ChargeFormForm formModel)? initState;

  @override
  _ChargeFormFormBuilderState createState() => _ChargeFormFormBuilderState();
}

class _ChargeFormFormBuilderState extends State<ChargeFormFormBuilder> {
  late ChargeFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = ChargeFormForm(ChargeFormForm.formElements(widget.model), null, null, initialModel: widget.model);

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logChargeFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant ChargeFormFormBuilder oldWidget) {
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
    return ReactiveChargeFormForm(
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

final _logChargeFormForm = Logger.detached('ChargeFormForm');

class ChargeFormForm implements FormModel<ChargeForm, ChargeForm> {
  ChargeFormForm(this.form, this.path, this._formModel, {ChargeForm? initialModel}) : _ownInitialModel = initialModel;

  static const String titleControlName = "title";

  static const String amountControlName = "amount";

  static const String dayControlName = "day";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  ChargeForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = ChargeFormForm.formElements(_ownInitialModel).rawValue;

  String titleControlPath() => pathBuilder(titleControlName);

  String amountControlPath() => pathBuilder(amountControlName);

  String dayControlPath() => pathBuilder(dayControlName);

  String get _titleValue => titleControl.value ?? "";

  String get _amountValue => amountControl.value ?? "";

  String get _dayValue => dayControl.value ?? "1";

  String get _titleRawValue => titleControl.value ?? "";

  String get _amountRawValue => amountControl.value ?? "";

  String get _dayRawValue => dayControl.value ?? "1";

  bool get containsTitle {
    try {
      form.control(titleControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsAmount {
    try {
      form.control(amountControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsDay {
    try {
      form.control(dayControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> get titleErrors => titleControl.errors;

  Map<String, dynamic> get amountErrors => amountControl.errors;

  Map<String, dynamic> get dayErrors => dayControl.errors;

  void get titleFocus => form.focus(titleControlPath());

  void get amountFocus => form.focus(amountControlPath());

  void get dayFocus => form.focus(dayControlPath());

  void titleValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    titleControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void amountValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    amountControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void dayValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    dayControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void titleValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    titleControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void amountValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    amountControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void dayValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    dayControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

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

  void dayValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => dayControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  FormControl<String> get titleControl => form.control(titleControlPath()) as FormControl<String>;

  FormControl<String> get amountControl => form.control(amountControlPath()) as FormControl<String>;

  FormControl<String> get dayControl => form.control(dayControlPath()) as FormControl<String>;

  void titleSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      titleControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      titleControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void amountSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      amountControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      amountControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void daySetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      dayControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      dayControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  @override
  ChargeForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logChargeFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return ChargeForm(title: _titleValue, amount: _amountValue, day: _dayValue);
  }

  @override
  ChargeForm get rawModel {
    return ChargeForm(title: _titleRawValue, amount: _amountRawValue, day: _dayRawValue);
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
  bool equalsTo(ChargeForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(currentForm.rawValue, ChargeFormForm.formElements(other).rawValue);
  }

  @override
  void submit({required void Function(ChargeForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logChargeFormForm.info('Errors');
      _logChargeFormForm.info('┗━━ ${form.errors}');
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

  ChargeForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([ChargeForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = ChargeFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(ChargeForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm.updateValue(
    ChargeFormForm.formElements(value).rawValue,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  @override
  void upsertValue(ChargeForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = ChargeFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({ChargeForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(ChargeForm? chargeForm) => FormGroup(
    {
      titleControlName: FormControl<String>(
        value: chargeForm?.title,
        validators: [RequiredValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      amountControlName: FormControl<String>(
        value: chargeForm?.amount,
        validators: [RequiredValidator(), AmountValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      dayControlName: FormControl<String>(
        value: chargeForm?.day,
        validators: [RequiredValidator(), DayOfMonthValidator()],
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

class ReactiveChargeFormFormArrayBuilder<ReactiveChargeFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveChargeFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveChargeFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveChargeFormFormArrayBuilderT>? Function(ChargeFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, ChargeFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactiveChargeFormFormArrayBuilderT> control,
    ReactiveChargeFormFormArrayBuilderT? item,
    ChargeFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveChargeFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveChargeFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveChargeFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveChargeFormFormArrayBuilder2<ReactiveChargeFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveChargeFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveChargeFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveChargeFormFormArrayBuilderT>? Function(ChargeFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, ChargeFormForm formModel}) params)? builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactiveChargeFormFormArrayBuilderT> control,
      ReactiveChargeFormFormArrayBuilderT? item,
      ChargeFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveChargeFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveChargeFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveChargeFormFormArrayBuilderT>(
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

class ReactiveChargeFormFormFormGroupArrayBuilder<ReactiveChargeFormFormFormGroupArrayBuilderT>
    extends StatelessWidget {
  const ReactiveChargeFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveChargeFormFormFormGroupArrayBuilderT>>? extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveChargeFormFormFormGroupArrayBuilderT>> Function(
    ChargeFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, ChargeFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactiveChargeFormFormFormGroupArrayBuilderT? item,
    ChargeFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveChargeFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactiveChargeFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
