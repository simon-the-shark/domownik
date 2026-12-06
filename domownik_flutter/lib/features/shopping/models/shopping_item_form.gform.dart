// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shopping_item_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactiveShoppingItemFormFormConsumer extends StatelessWidget {
  const ReactiveShoppingItemFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, ShoppingItemFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveShoppingItemFormForm.of(context);

    if (formModel is! ShoppingItemFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class ShoppingItemFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const ShoppingItemFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final ShoppingItemFormForm form;
}

class ReactiveShoppingItemFormForm extends StatelessWidget {
  const ReactiveShoppingItemFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final ShoppingItemFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static ShoppingItemFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<ShoppingItemFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<ShoppingItemFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as ShoppingItemFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return ShoppingItemFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactiveShoppingItemFormFormExt on BuildContext {
  ShoppingItemFormForm? shoppingItemFormFormWatch() => ReactiveShoppingItemFormForm.of(this);

  ShoppingItemFormForm? shoppingItemFormFormRead() => ReactiveShoppingItemFormForm.of(this, listen: false);
}

class ShoppingItemFormFormBuilder extends StatefulWidget {
  const ShoppingItemFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final ShoppingItemForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, ShoppingItemFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, ShoppingItemFormForm formModel)? initState;

  @override
  _ShoppingItemFormFormBuilderState createState() => _ShoppingItemFormFormBuilderState();
}

class _ShoppingItemFormFormBuilderState extends State<ShoppingItemFormFormBuilder> {
  late ShoppingItemFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = ShoppingItemFormForm(
      ShoppingItemFormForm.formElements(widget.model),
      null,
      null,
      initialModel: widget.model,
    );

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logShoppingItemFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant ShoppingItemFormFormBuilder oldWidget) {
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
    return ReactiveShoppingItemFormForm(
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

final _logShoppingItemFormForm = Logger.detached('ShoppingItemFormForm');

class ShoppingItemFormForm implements FormModel<ShoppingItemForm, ShoppingItemForm> {
  ShoppingItemFormForm(this.form, this.path, this._formModel, {ShoppingItemForm? initialModel})
    : _ownInitialModel = initialModel;

  static const String nameControlName = "name";

  static const String quantityControlName = "quantity";

  static const String unitControlName = "unit";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  ShoppingItemForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = ShoppingItemFormForm.formElements(_ownInitialModel).rawValue;

  String nameControlPath() => pathBuilder(nameControlName);

  String quantityControlPath() => pathBuilder(quantityControlName);

  String unitControlPath() => pathBuilder(unitControlName);

  String get _nameValue => nameControl.value ?? "";

  String get _quantityValue => quantityControl.value ?? "";

  String get _unitValue => unitControl.value ?? "";

  String get _nameRawValue => nameControl.value ?? "";

  String get _quantityRawValue => quantityControl.value ?? "";

  String get _unitRawValue => unitControl.value ?? "";

  bool get containsName {
    try {
      form.control(nameControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsQuantity {
    try {
      form.control(quantityControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsUnit {
    try {
      form.control(unitControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> get nameErrors => nameControl.errors;

  Map<String, dynamic> get quantityErrors => quantityControl.errors;

  Map<String, dynamic> get unitErrors => unitControl.errors;

  void get nameFocus => form.focus(nameControlPath());

  void get quantityFocus => form.focus(quantityControlPath());

  void get unitFocus => form.focus(unitControlPath());

  void nameValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    nameControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void quantityValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    quantityControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void unitValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    unitControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void nameValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    nameControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void quantityValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    quantityControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void unitValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    unitControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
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

  void quantityValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => quantityControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void unitValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => unitControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  FormControl<String> get nameControl => form.control(nameControlPath()) as FormControl<String>;

  FormControl<String> get quantityControl => form.control(quantityControlPath()) as FormControl<String>;

  FormControl<String> get unitControl => form.control(unitControlPath()) as FormControl<String>;

  void nameSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      nameControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      nameControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void quantitySetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      quantityControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      quantityControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void unitSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      unitControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      unitControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  @override
  ShoppingItemForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logShoppingItemFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return ShoppingItemForm(name: _nameValue, quantity: _quantityValue, unit: _unitValue);
  }

  @override
  ShoppingItemForm get rawModel {
    return ShoppingItemForm(name: _nameRawValue, quantity: _quantityRawValue, unit: _unitRawValue);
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
  bool equalsTo(ShoppingItemForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(
      currentForm.rawValue,
      ShoppingItemFormForm.formElements(other).rawValue,
    );
  }

  @override
  void submit({required void Function(ShoppingItemForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logShoppingItemFormForm.info('Errors');
      _logShoppingItemFormForm.info('┗━━ ${form.errors}');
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

  ShoppingItemForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([ShoppingItemForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = ShoppingItemFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(ShoppingItemForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm
      .updateValue(ShoppingItemFormForm.formElements(value).rawValue, updateParent: updateParent, emitEvent: emitEvent);

  @override
  void upsertValue(ShoppingItemForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = ShoppingItemFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({ShoppingItemForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(ShoppingItemForm? shoppingItemForm) => FormGroup(
    {
      nameControlName: FormControl<String>(
        value: shoppingItemForm?.name,
        validators: [RequiredValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      quantityControlName: FormControl<String>(
        value: shoppingItemForm?.quantity,
        validators: [DecimalValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      unitControlName: FormControl<String>(
        value: shoppingItemForm?.unit,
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

class ReactiveShoppingItemFormFormArrayBuilder<ReactiveShoppingItemFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveShoppingItemFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveShoppingItemFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveShoppingItemFormFormArrayBuilderT>? Function(ShoppingItemFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, ShoppingItemFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactiveShoppingItemFormFormArrayBuilderT> control,
    ReactiveShoppingItemFormFormArrayBuilderT? item,
    ShoppingItemFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveShoppingItemFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveShoppingItemFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveShoppingItemFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveShoppingItemFormFormArrayBuilder2<ReactiveShoppingItemFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveShoppingItemFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveShoppingItemFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveShoppingItemFormFormArrayBuilderT>? Function(ShoppingItemFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, ShoppingItemFormForm formModel}) params)?
  builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactiveShoppingItemFormFormArrayBuilderT> control,
      ReactiveShoppingItemFormFormArrayBuilderT? item,
      ShoppingItemFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveShoppingItemFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveShoppingItemFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveShoppingItemFormFormArrayBuilderT>(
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

class ReactiveShoppingItemFormFormFormGroupArrayBuilder<ReactiveShoppingItemFormFormFormGroupArrayBuilderT>
    extends StatelessWidget {
  const ReactiveShoppingItemFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveShoppingItemFormFormFormGroupArrayBuilderT>>?
  extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveShoppingItemFormFormFormGroupArrayBuilderT>> Function(
    ShoppingItemFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, ShoppingItemFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactiveShoppingItemFormFormFormGroupArrayBuilderT? item,
    ShoppingItemFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveShoppingItemFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactiveShoppingItemFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
