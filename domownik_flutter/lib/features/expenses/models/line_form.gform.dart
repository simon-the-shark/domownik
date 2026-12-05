// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'line_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactiveLineFormFormConsumer extends StatelessWidget {
  const ReactiveLineFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, LineFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveLineFormForm.of(context);

    if (formModel is! LineFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class LineFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const LineFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final LineFormForm form;
}

class ReactiveLineFormForm extends StatelessWidget {
  const ReactiveLineFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final LineFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static LineFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<LineFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<LineFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as LineFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return LineFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactiveLineFormFormExt on BuildContext {
  LineFormForm? lineFormFormWatch() => ReactiveLineFormForm.of(this);

  LineFormForm? lineFormFormRead() => ReactiveLineFormForm.of(this, listen: false);
}

class LineFormFormBuilder extends StatefulWidget {
  const LineFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final LineForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, LineFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, LineFormForm formModel)? initState;

  @override
  _LineFormFormBuilderState createState() => _LineFormFormBuilderState();
}

class _LineFormFormBuilderState extends State<LineFormFormBuilder> {
  late LineFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = LineFormForm(LineFormForm.formElements(widget.model), null, null, initialModel: widget.model);

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logLineFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant LineFormFormBuilder oldWidget) {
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
    return ReactiveLineFormForm(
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

final _logLineFormForm = Logger.detached('LineFormForm');

class LineFormForm implements FormModel<LineForm, LineForm> {
  LineFormForm(this.form, this.path, this._formModel, {LineForm? initialModel}) : _ownInitialModel = initialModel;

  static const String nameControlName = "name";

  static const String priceControlName = "price";

  static const String discountControlName = "discount";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  LineForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = LineFormForm.formElements(_ownInitialModel).rawValue;

  String nameControlPath() => pathBuilder(nameControlName);

  String priceControlPath() => pathBuilder(priceControlName);

  String discountControlPath() => pathBuilder(discountControlName);

  String get _nameValue => nameControl.value ?? "";

  String get _priceValue => priceControl.value ?? "";

  String get _discountValue => discountControl.value ?? "";

  String get _nameRawValue => nameControl.value ?? "";

  String get _priceRawValue => priceControl.value ?? "";

  String get _discountRawValue => discountControl.value ?? "";

  bool get containsName {
    try {
      form.control(nameControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsPrice {
    try {
      form.control(priceControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsDiscount {
    try {
      form.control(discountControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> get nameErrors => nameControl.errors;

  Map<String, dynamic> get priceErrors => priceControl.errors;

  Map<String, dynamic> get discountErrors => discountControl.errors;

  void get nameFocus => form.focus(nameControlPath());

  void get priceFocus => form.focus(priceControlPath());

  void get discountFocus => form.focus(discountControlPath());

  void nameValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    nameControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void priceValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    priceControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void discountValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    discountControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void nameValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    nameControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void priceValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    priceControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void discountValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    discountControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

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

  void priceValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => priceControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void discountValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => discountControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  FormControl<String> get nameControl => form.control(nameControlPath()) as FormControl<String>;

  FormControl<String> get priceControl => form.control(priceControlPath()) as FormControl<String>;

  FormControl<String> get discountControl => form.control(discountControlPath()) as FormControl<String>;

  void nameSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      nameControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      nameControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void priceSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      priceControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      priceControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void discountSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      discountControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      discountControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  @override
  LineForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logLineFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return LineForm(name: _nameValue, price: _priceValue, discount: _discountValue);
  }

  @override
  LineForm get rawModel {
    return LineForm(name: _nameRawValue, price: _priceRawValue, discount: _discountRawValue);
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
  bool equalsTo(LineForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(currentForm.rawValue, LineFormForm.formElements(other).rawValue);
  }

  @override
  void submit({required void Function(LineForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logLineFormForm.info('Errors');
      _logLineFormForm.info('┗━━ ${form.errors}');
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

  LineForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([LineForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = LineFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(LineForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm.updateValue(
    LineFormForm.formElements(value).rawValue,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  @override
  void upsertValue(LineForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = LineFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({LineForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(LineForm? lineForm) => FormGroup(
    {
      nameControlName: FormControl<String>(
        value: lineForm?.name,
        validators: [RequiredValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      priceControlName: FormControl<String>(
        value: lineForm?.price,
        validators: [RequiredValidator(), AmountValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      discountControlName: FormControl<String>(
        value: lineForm?.discount,
        validators: [AmountValidator()],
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

class ReactiveLineFormFormArrayBuilder<ReactiveLineFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveLineFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveLineFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveLineFormFormArrayBuilderT>? Function(LineFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, LineFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactiveLineFormFormArrayBuilderT> control,
    ReactiveLineFormFormArrayBuilderT? item,
    LineFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveLineFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveLineFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveLineFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveLineFormFormArrayBuilder2<ReactiveLineFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveLineFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveLineFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveLineFormFormArrayBuilderT>? Function(LineFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, LineFormForm formModel}) params)? builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactiveLineFormFormArrayBuilderT> control,
      ReactiveLineFormFormArrayBuilderT? item,
      LineFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveLineFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveLineFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveLineFormFormArrayBuilderT>(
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

class ReactiveLineFormFormFormGroupArrayBuilder<ReactiveLineFormFormFormGroupArrayBuilderT> extends StatelessWidget {
  const ReactiveLineFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveLineFormFormFormGroupArrayBuilderT>>? extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveLineFormFormFormGroupArrayBuilderT>> Function(
    LineFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, LineFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactiveLineFormFormFormGroupArrayBuilderT? item,
    LineFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveLineFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactiveLineFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
