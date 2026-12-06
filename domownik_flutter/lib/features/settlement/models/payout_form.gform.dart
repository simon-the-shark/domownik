// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payout_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactivePayoutFormFormConsumer extends StatelessWidget {
  const ReactivePayoutFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, PayoutFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactivePayoutFormForm.of(context);

    if (formModel is! PayoutFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class PayoutFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const PayoutFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final PayoutFormForm form;
}

class ReactivePayoutFormForm extends StatelessWidget {
  const ReactivePayoutFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final PayoutFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static PayoutFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<PayoutFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<PayoutFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as PayoutFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return PayoutFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactivePayoutFormFormExt on BuildContext {
  PayoutFormForm? payoutFormFormWatch() => ReactivePayoutFormForm.of(this);

  PayoutFormForm? payoutFormFormRead() => ReactivePayoutFormForm.of(this, listen: false);
}

class PayoutFormFormBuilder extends StatefulWidget {
  const PayoutFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final PayoutForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, PayoutFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, PayoutFormForm formModel)? initState;

  @override
  _PayoutFormFormBuilderState createState() => _PayoutFormFormBuilderState();
}

class _PayoutFormFormBuilderState extends State<PayoutFormFormBuilder> {
  late PayoutFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = PayoutFormForm(PayoutFormForm.formElements(widget.model), null, null, initialModel: widget.model);

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logPayoutFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant PayoutFormFormBuilder oldWidget) {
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
    return ReactivePayoutFormForm(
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

final _logPayoutFormForm = Logger.detached('PayoutFormForm');

class PayoutFormForm implements FormModel<PayoutForm, PayoutForm> {
  PayoutFormForm(this.form, this.path, this._formModel, {PayoutForm? initialModel}) : _ownInitialModel = initialModel;

  static const String accountControlName = "account";

  static const String nameControlName = "name";

  static const String blikControlName = "blik";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  PayoutForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = PayoutFormForm.formElements(_ownInitialModel).rawValue;

  String accountControlPath() => pathBuilder(accountControlName);

  String nameControlPath() => pathBuilder(nameControlName);

  String blikControlPath() => pathBuilder(blikControlName);

  String get _accountValue => accountControl.value ?? "";

  String get _nameValue => nameControl.value ?? "";

  String get _blikValue => blikControl.value ?? "";

  String get _accountRawValue => accountControl.value ?? "";

  String get _nameRawValue => nameControl.value ?? "";

  String get _blikRawValue => blikControl.value ?? "";

  bool get containsAccount {
    try {
      form.control(accountControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsName {
    try {
      form.control(nameControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsBlik {
    try {
      form.control(blikControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> get accountErrors => accountControl.errors;

  Map<String, dynamic> get nameErrors => nameControl.errors;

  Map<String, dynamic> get blikErrors => blikControl.errors;

  void get accountFocus => form.focus(accountControlPath());

  void get nameFocus => form.focus(nameControlPath());

  void get blikFocus => form.focus(blikControlPath());

  void accountValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    accountControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void nameValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    nameControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void blikValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    blikControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void accountValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    accountControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void nameValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    nameControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void blikValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    blikControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void accountValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => accountControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void nameValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => nameControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void blikValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => blikControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  FormControl<String> get accountControl => form.control(accountControlPath()) as FormControl<String>;

  FormControl<String> get nameControl => form.control(nameControlPath()) as FormControl<String>;

  FormControl<String> get blikControl => form.control(blikControlPath()) as FormControl<String>;

  void accountSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      accountControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      accountControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void nameSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      nameControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      nameControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void blikSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      blikControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      blikControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  @override
  PayoutForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logPayoutFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return PayoutForm(account: _accountValue, name: _nameValue, blik: _blikValue);
  }

  @override
  PayoutForm get rawModel {
    return PayoutForm(account: _accountRawValue, name: _nameRawValue, blik: _blikRawValue);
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
  bool equalsTo(PayoutForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(currentForm.rawValue, PayoutFormForm.formElements(other).rawValue);
  }

  @override
  void submit({required void Function(PayoutForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logPayoutFormForm.info('Errors');
      _logPayoutFormForm.info('┗━━ ${form.errors}');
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

  PayoutForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([PayoutForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = PayoutFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(PayoutForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm.updateValue(
    PayoutFormForm.formElements(value).rawValue,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  @override
  void upsertValue(PayoutForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = PayoutFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({PayoutForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(PayoutForm? payoutForm) => FormGroup(
    {
      accountControlName: FormControl<String>(
        value: payoutForm?.account,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      nameControlName: FormControl<String>(
        value: payoutForm?.name,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      blikControlName: FormControl<String>(
        value: payoutForm?.blik,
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

class ReactivePayoutFormFormArrayBuilder<ReactivePayoutFormFormArrayBuilderT> extends StatelessWidget {
  const ReactivePayoutFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactivePayoutFormFormArrayBuilderT>? formControl;

  final FormArray<ReactivePayoutFormFormArrayBuilderT>? Function(PayoutFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, PayoutFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactivePayoutFormFormArrayBuilderT> control,
    ReactivePayoutFormFormArrayBuilderT? item,
    PayoutFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactivePayoutFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactivePayoutFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactivePayoutFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactivePayoutFormFormArrayBuilder2<ReactivePayoutFormFormArrayBuilderT> extends StatelessWidget {
  const ReactivePayoutFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactivePayoutFormFormArrayBuilderT>? formControl;

  final FormArray<ReactivePayoutFormFormArrayBuilderT>? Function(PayoutFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, PayoutFormForm formModel}) params)? builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactivePayoutFormFormArrayBuilderT> control,
      ReactivePayoutFormFormArrayBuilderT? item,
      PayoutFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactivePayoutFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactivePayoutFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactivePayoutFormFormArrayBuilderT>(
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

class ReactivePayoutFormFormFormGroupArrayBuilder<ReactivePayoutFormFormFormGroupArrayBuilderT>
    extends StatelessWidget {
  const ReactivePayoutFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactivePayoutFormFormFormGroupArrayBuilderT>>? extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactivePayoutFormFormFormGroupArrayBuilderT>> Function(
    PayoutFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, PayoutFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactivePayoutFormFormFormGroupArrayBuilderT? item,
    PayoutFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactivePayoutFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactivePayoutFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
