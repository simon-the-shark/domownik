// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'medicine_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactiveMedicineFormFormConsumer extends StatelessWidget {
  const ReactiveMedicineFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, MedicineFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveMedicineFormForm.of(context);

    if (formModel is! MedicineFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class MedicineFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const MedicineFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final MedicineFormForm form;
}

class ReactiveMedicineFormForm extends StatelessWidget {
  const ReactiveMedicineFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final MedicineFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static MedicineFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<MedicineFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<MedicineFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as MedicineFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return MedicineFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactiveMedicineFormFormExt on BuildContext {
  MedicineFormForm? medicineFormFormWatch() => ReactiveMedicineFormForm.of(this);

  MedicineFormForm? medicineFormFormRead() => ReactiveMedicineFormForm.of(this, listen: false);
}

class MedicineFormFormBuilder extends StatefulWidget {
  const MedicineFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final MedicineForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, MedicineFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, MedicineFormForm formModel)? initState;

  @override
  _MedicineFormFormBuilderState createState() => _MedicineFormFormBuilderState();
}

class _MedicineFormFormBuilderState extends State<MedicineFormFormBuilder> {
  late MedicineFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = MedicineFormForm(MedicineFormForm.formElements(widget.model), null, null, initialModel: widget.model);

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logMedicineFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant MedicineFormFormBuilder oldWidget) {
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
    return ReactiveMedicineFormForm(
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

final _logMedicineFormForm = Logger.detached('MedicineFormForm');

class MedicineFormForm implements FormModel<MedicineForm, MedicineForm> {
  MedicineFormForm(this.form, this.path, this._formModel, {MedicineForm? initialModel})
    : _ownInitialModel = initialModel;

  static const String nameControlName = "name";

  static const String substanceControlName = "substance";

  static const String strengthControlName = "strength";

  static const String quantityControlName = "quantity";

  static const String locationControlName = "location";

  static const String notesControlName = "notes";

  static const String stockControlName = "stock";

  static const String wearDaysControlName = "wearDays";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  MedicineForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = MedicineFormForm.formElements(_ownInitialModel).rawValue;

  String nameControlPath() => pathBuilder(nameControlName);

  String substanceControlPath() => pathBuilder(substanceControlName);

  String strengthControlPath() => pathBuilder(strengthControlName);

  String quantityControlPath() => pathBuilder(quantityControlName);

  String locationControlPath() => pathBuilder(locationControlName);

  String notesControlPath() => pathBuilder(notesControlName);

  String stockControlPath() => pathBuilder(stockControlName);

  String wearDaysControlPath() => pathBuilder(wearDaysControlName);

  String get _nameValue => nameControl.value ?? "";

  String get _substanceValue => substanceControl.value ?? "";

  String get _strengthValue => strengthControl.value ?? "";

  String get _quantityValue => quantityControl.value ?? "";

  String get _locationValue => locationControl.value ?? "";

  String get _notesValue => notesControl.value ?? "";

  String get _stockValue => stockControl.value ?? "";

  String get _wearDaysValue => wearDaysControl.value ?? "";

  String get _nameRawValue => nameControl.value ?? "";

  String get _substanceRawValue => substanceControl.value ?? "";

  String get _strengthRawValue => strengthControl.value ?? "";

  String get _quantityRawValue => quantityControl.value ?? "";

  String get _locationRawValue => locationControl.value ?? "";

  String get _notesRawValue => notesControl.value ?? "";

  String get _stockRawValue => stockControl.value ?? "";

  String get _wearDaysRawValue => wearDaysControl.value ?? "";

  bool get containsName {
    try {
      form.control(nameControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsSubstance {
    try {
      form.control(substanceControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsStrength {
    try {
      form.control(strengthControlPath());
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

  bool get containsLocation {
    try {
      form.control(locationControlPath());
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

  bool get containsStock {
    try {
      form.control(stockControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsWearDays {
    try {
      form.control(wearDaysControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> get nameErrors => nameControl.errors;

  Map<String, dynamic> get substanceErrors => substanceControl.errors;

  Map<String, dynamic> get strengthErrors => strengthControl.errors;

  Map<String, dynamic> get quantityErrors => quantityControl.errors;

  Map<String, dynamic> get locationErrors => locationControl.errors;

  Map<String, dynamic> get notesErrors => notesControl.errors;

  Map<String, dynamic> get stockErrors => stockControl.errors;

  Map<String, dynamic> get wearDaysErrors => wearDaysControl.errors;

  void get nameFocus => form.focus(nameControlPath());

  void get substanceFocus => form.focus(substanceControlPath());

  void get strengthFocus => form.focus(strengthControlPath());

  void get quantityFocus => form.focus(quantityControlPath());

  void get locationFocus => form.focus(locationControlPath());

  void get notesFocus => form.focus(notesControlPath());

  void get stockFocus => form.focus(stockControlPath());

  void get wearDaysFocus => form.focus(wearDaysControlPath());

  void nameValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    nameControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void substanceValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    substanceControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void strengthValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    strengthControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void quantityValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    quantityControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void locationValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    locationControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void notesValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    notesControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void stockValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    stockControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void wearDaysValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    wearDaysControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void nameValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    nameControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void substanceValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    substanceControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void strengthValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    strengthControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void quantityValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    quantityControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void locationValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    locationControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void notesValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    notesControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void stockValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    stockControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void wearDaysValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    wearDaysControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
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

  void substanceValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => substanceControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void strengthValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => strengthControl.reset(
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

  void locationValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => locationControl.reset(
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

  void stockValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => stockControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void wearDaysValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => wearDaysControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  FormControl<String> get nameControl => form.control(nameControlPath()) as FormControl<String>;

  FormControl<String> get substanceControl => form.control(substanceControlPath()) as FormControl<String>;

  FormControl<String> get strengthControl => form.control(strengthControlPath()) as FormControl<String>;

  FormControl<String> get quantityControl => form.control(quantityControlPath()) as FormControl<String>;

  FormControl<String> get locationControl => form.control(locationControlPath()) as FormControl<String>;

  FormControl<String> get notesControl => form.control(notesControlPath()) as FormControl<String>;

  FormControl<String> get stockControl => form.control(stockControlPath()) as FormControl<String>;

  FormControl<String> get wearDaysControl => form.control(wearDaysControlPath()) as FormControl<String>;

  void nameSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      nameControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      nameControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void substanceSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      substanceControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      substanceControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void strengthSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      strengthControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      strengthControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void quantitySetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      quantityControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      quantityControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void locationSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      locationControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      locationControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void notesSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      notesControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      notesControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void stockSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      stockControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      stockControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void wearDaysSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      wearDaysControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      wearDaysControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  @override
  MedicineForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logMedicineFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return MedicineForm(
      name: _nameValue,
      substance: _substanceValue,
      strength: _strengthValue,
      quantity: _quantityValue,
      location: _locationValue,
      notes: _notesValue,
      stock: _stockValue,
      wearDays: _wearDaysValue,
    );
  }

  @override
  MedicineForm get rawModel {
    return MedicineForm(
      name: _nameRawValue,
      substance: _substanceRawValue,
      strength: _strengthRawValue,
      quantity: _quantityRawValue,
      location: _locationRawValue,
      notes: _notesRawValue,
      stock: _stockRawValue,
      wearDays: _wearDaysRawValue,
    );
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
  bool equalsTo(MedicineForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(currentForm.rawValue, MedicineFormForm.formElements(other).rawValue);
  }

  @override
  void submit({required void Function(MedicineForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logMedicineFormForm.info('Errors');
      _logMedicineFormForm.info('┗━━ ${form.errors}');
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

  MedicineForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([MedicineForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = MedicineFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(MedicineForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm.updateValue(
    MedicineFormForm.formElements(value).rawValue,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  @override
  void upsertValue(MedicineForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = MedicineFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({MedicineForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(MedicineForm? medicineForm) => FormGroup(
    {
      nameControlName: FormControl<String>(
        value: medicineForm?.name,
        validators: [RequiredValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      substanceControlName: FormControl<String>(
        value: medicineForm?.substance,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      strengthControlName: FormControl<String>(
        value: medicineForm?.strength,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      quantityControlName: FormControl<String>(
        value: medicineForm?.quantity,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      locationControlName: FormControl<String>(
        value: medicineForm?.location,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      notesControlName: FormControl<String>(
        value: medicineForm?.notes,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      stockControlName: FormControl<String>(
        value: medicineForm?.stock,
        validators: [CountValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      wearDaysControlName: FormControl<String>(
        value: medicineForm?.wearDays,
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

class ReactiveMedicineFormFormArrayBuilder<ReactiveMedicineFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveMedicineFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveMedicineFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveMedicineFormFormArrayBuilderT>? Function(MedicineFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, MedicineFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactiveMedicineFormFormArrayBuilderT> control,
    ReactiveMedicineFormFormArrayBuilderT? item,
    MedicineFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveMedicineFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveMedicineFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveMedicineFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveMedicineFormFormArrayBuilder2<ReactiveMedicineFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveMedicineFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveMedicineFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveMedicineFormFormArrayBuilderT>? Function(MedicineFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, MedicineFormForm formModel}) params)? builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactiveMedicineFormFormArrayBuilderT> control,
      ReactiveMedicineFormFormArrayBuilderT? item,
      MedicineFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveMedicineFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveMedicineFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveMedicineFormFormArrayBuilderT>(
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

class ReactiveMedicineFormFormFormGroupArrayBuilder<ReactiveMedicineFormFormFormGroupArrayBuilderT>
    extends StatelessWidget {
  const ReactiveMedicineFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveMedicineFormFormFormGroupArrayBuilderT>>? extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveMedicineFormFormFormGroupArrayBuilderT>> Function(
    MedicineFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, MedicineFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactiveMedicineFormFormFormGroupArrayBuilderT? item,
    MedicineFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveMedicineFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactiveMedicineFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
