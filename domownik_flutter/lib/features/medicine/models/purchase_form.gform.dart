// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'purchase_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactivePurchaseFormFormConsumer extends StatelessWidget {
  const ReactivePurchaseFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, PurchaseFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactivePurchaseFormForm.of(context);

    if (formModel is! PurchaseFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class PurchaseFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const PurchaseFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final PurchaseFormForm form;
}

class ReactivePurchaseFormForm extends StatelessWidget {
  const ReactivePurchaseFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final PurchaseFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static PurchaseFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<PurchaseFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<PurchaseFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as PurchaseFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return PurchaseFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactivePurchaseFormFormExt on BuildContext {
  PurchaseFormForm? purchaseFormFormWatch() => ReactivePurchaseFormForm.of(this);

  PurchaseFormForm? purchaseFormFormRead() => ReactivePurchaseFormForm.of(this, listen: false);
}

class PurchaseFormFormBuilder extends StatefulWidget {
  const PurchaseFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final PurchaseForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, PurchaseFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, PurchaseFormForm formModel)? initState;

  @override
  _PurchaseFormFormBuilderState createState() => _PurchaseFormFormBuilderState();
}

class _PurchaseFormFormBuilderState extends State<PurchaseFormFormBuilder> {
  late PurchaseFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = PurchaseFormForm(PurchaseFormForm.formElements(widget.model), null, null, initialModel: widget.model);

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logPurchaseFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant PurchaseFormFormBuilder oldWidget) {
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
    return ReactivePurchaseFormForm(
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

final _logPurchaseFormForm = Logger.detached('PurchaseFormForm');

class PurchaseFormForm implements FormModel<PurchaseForm, PurchaseForm> {
  PurchaseFormForm(this.form, this.path, this._formModel, {PurchaseForm? initialModel})
    : _ownInitialModel = initialModel;

  static const String quantityControlName = "quantity";

  static const String unitsControlName = "units";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  PurchaseForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = PurchaseFormForm.formElements(_ownInitialModel).rawValue;

  String quantityControlPath() => pathBuilder(quantityControlName);

  String unitsControlPath() => pathBuilder(unitsControlName);

  String get _quantityValue => quantityControl.value ?? "";

  String get _unitsValue => unitsControl.value ?? "";

  String get _quantityRawValue => quantityControl.value ?? "";

  String get _unitsRawValue => unitsControl.value ?? "";

  bool get containsQuantity {
    try {
      form.control(quantityControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsUnits {
    try {
      form.control(unitsControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> get quantityErrors => quantityControl.errors;

  Map<String, dynamic> get unitsErrors => unitsControl.errors;

  void get quantityFocus => form.focus(quantityControlPath());

  void get unitsFocus => form.focus(unitsControlPath());

  void quantityValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    quantityControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void unitsValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    unitsControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void quantityValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    quantityControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void unitsValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    unitsControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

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

  void unitsValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => unitsControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  FormControl<String> get quantityControl => form.control(quantityControlPath()) as FormControl<String>;

  FormControl<String> get unitsControl => form.control(unitsControlPath()) as FormControl<String>;

  void quantitySetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      quantityControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      quantityControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void unitsSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      unitsControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      unitsControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  @override
  PurchaseForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logPurchaseFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return PurchaseForm(quantity: _quantityValue, units: _unitsValue);
  }

  @override
  PurchaseForm get rawModel {
    return PurchaseForm(quantity: _quantityRawValue, units: _unitsRawValue);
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
  bool equalsTo(PurchaseForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(currentForm.rawValue, PurchaseFormForm.formElements(other).rawValue);
  }

  @override
  void submit({required void Function(PurchaseForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logPurchaseFormForm.info('Errors');
      _logPurchaseFormForm.info('┗━━ ${form.errors}');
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

  PurchaseForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([PurchaseForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = PurchaseFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(PurchaseForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm.updateValue(
    PurchaseFormForm.formElements(value).rawValue,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  @override
  void upsertValue(PurchaseForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = PurchaseFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({PurchaseForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(PurchaseForm? purchaseForm) => FormGroup(
    {
      quantityControlName: FormControl<String>(
        value: purchaseForm?.quantity,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      unitsControlName: FormControl<String>(
        value: purchaseForm?.units,
        validators: [CountValidator()],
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

class ReactivePurchaseFormFormArrayBuilder<ReactivePurchaseFormFormArrayBuilderT> extends StatelessWidget {
  const ReactivePurchaseFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactivePurchaseFormFormArrayBuilderT>? formControl;

  final FormArray<ReactivePurchaseFormFormArrayBuilderT>? Function(PurchaseFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, PurchaseFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactivePurchaseFormFormArrayBuilderT> control,
    ReactivePurchaseFormFormArrayBuilderT? item,
    PurchaseFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactivePurchaseFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactivePurchaseFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactivePurchaseFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactivePurchaseFormFormArrayBuilder2<ReactivePurchaseFormFormArrayBuilderT> extends StatelessWidget {
  const ReactivePurchaseFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactivePurchaseFormFormArrayBuilderT>? formControl;

  final FormArray<ReactivePurchaseFormFormArrayBuilderT>? Function(PurchaseFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, PurchaseFormForm formModel}) params)? builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactivePurchaseFormFormArrayBuilderT> control,
      ReactivePurchaseFormFormArrayBuilderT? item,
      PurchaseFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactivePurchaseFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactivePurchaseFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactivePurchaseFormFormArrayBuilderT>(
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

class ReactivePurchaseFormFormFormGroupArrayBuilder<ReactivePurchaseFormFormFormGroupArrayBuilderT>
    extends StatelessWidget {
  const ReactivePurchaseFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactivePurchaseFormFormFormGroupArrayBuilderT>>? extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactivePurchaseFormFormFormGroupArrayBuilderT>> Function(
    PurchaseFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, PurchaseFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactivePurchaseFormFormFormGroupArrayBuilderT? item,
    PurchaseFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactivePurchaseFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactivePurchaseFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
