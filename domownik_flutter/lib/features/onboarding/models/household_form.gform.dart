// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'household_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactiveHouseholdFormFormConsumer extends StatelessWidget {
  const ReactiveHouseholdFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, HouseholdFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveHouseholdFormForm.of(context);

    if (formModel is! HouseholdFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class HouseholdFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const HouseholdFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final HouseholdFormForm form;
}

class ReactiveHouseholdFormForm extends StatelessWidget {
  const ReactiveHouseholdFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final HouseholdFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static HouseholdFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<HouseholdFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<HouseholdFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as HouseholdFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return HouseholdFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactiveHouseholdFormFormExt on BuildContext {
  HouseholdFormForm? householdFormFormWatch() => ReactiveHouseholdFormForm.of(this);

  HouseholdFormForm? householdFormFormRead() => ReactiveHouseholdFormForm.of(this, listen: false);
}

class HouseholdFormFormBuilder extends StatefulWidget {
  const HouseholdFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final HouseholdForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, HouseholdFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, HouseholdFormForm formModel)? initState;

  @override
  _HouseholdFormFormBuilderState createState() => _HouseholdFormFormBuilderState();
}

class _HouseholdFormFormBuilderState extends State<HouseholdFormFormBuilder> {
  late HouseholdFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = HouseholdFormForm(
      HouseholdFormForm.formElements(widget.model),
      null,
      null,
      initialModel: widget.model,
    );

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logHouseholdFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant HouseholdFormFormBuilder oldWidget) {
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
    return ReactiveHouseholdFormForm(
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

final _logHouseholdFormForm = Logger.detached('HouseholdFormForm');

class HouseholdFormForm implements FormModel<HouseholdForm, HouseholdForm> {
  HouseholdFormForm(this.form, this.path, this._formModel, {HouseholdForm? initialModel})
    : _ownInitialModel = initialModel;

  static const String householdNameControlName = "householdName";

  static const String myNameControlName = "myName";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  HouseholdForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = HouseholdFormForm.formElements(_ownInitialModel).rawValue;

  String householdNameControlPath() => pathBuilder(householdNameControlName);

  String myNameControlPath() => pathBuilder(myNameControlName);

  String get _householdNameValue => householdNameControl.value ?? "";

  String get _myNameValue => myNameControl.value ?? "";

  String get _householdNameRawValue => householdNameControl.value ?? "";

  String get _myNameRawValue => myNameControl.value ?? "";

  bool get containsHouseholdName {
    try {
      form.control(householdNameControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsMyName {
    try {
      form.control(myNameControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> get householdNameErrors => householdNameControl.errors;

  Map<String, dynamic> get myNameErrors => myNameControl.errors;

  void get householdNameFocus => form.focus(householdNameControlPath());

  void get myNameFocus => form.focus(myNameControlPath());

  void householdNameValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    householdNameControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void myNameValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    myNameControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void householdNameValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    householdNameControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void myNameValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    myNameControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void householdNameValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => householdNameControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void myNameValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => myNameControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  FormControl<String> get householdNameControl => form.control(householdNameControlPath()) as FormControl<String>;

  FormControl<String> get myNameControl => form.control(myNameControlPath()) as FormControl<String>;

  void householdNameSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      householdNameControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      householdNameControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void myNameSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      myNameControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      myNameControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  @override
  HouseholdForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logHouseholdFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return HouseholdForm(householdName: _householdNameValue, myName: _myNameValue);
  }

  @override
  HouseholdForm get rawModel {
    return HouseholdForm(householdName: _householdNameRawValue, myName: _myNameRawValue);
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
  bool equalsTo(HouseholdForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(currentForm.rawValue, HouseholdFormForm.formElements(other).rawValue);
  }

  @override
  void submit({required void Function(HouseholdForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logHouseholdFormForm.info('Errors');
      _logHouseholdFormForm.info('┗━━ ${form.errors}');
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

  HouseholdForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([HouseholdForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = HouseholdFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(HouseholdForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm.updateValue(
    HouseholdFormForm.formElements(value).rawValue,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  @override
  void upsertValue(HouseholdForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = HouseholdFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({HouseholdForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(HouseholdForm? householdForm) => FormGroup(
    {
      householdNameControlName: FormControl<String>(
        value: householdForm?.householdName,
        validators: [RequiredValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      myNameControlName: FormControl<String>(
        value: householdForm?.myName,
        validators: [RequiredValidator()],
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

class ReactiveHouseholdFormFormArrayBuilder<ReactiveHouseholdFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveHouseholdFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveHouseholdFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveHouseholdFormFormArrayBuilderT>? Function(HouseholdFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, HouseholdFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactiveHouseholdFormFormArrayBuilderT> control,
    ReactiveHouseholdFormFormArrayBuilderT? item,
    HouseholdFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveHouseholdFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveHouseholdFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveHouseholdFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveHouseholdFormFormArrayBuilder2<ReactiveHouseholdFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveHouseholdFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveHouseholdFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveHouseholdFormFormArrayBuilderT>? Function(HouseholdFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, HouseholdFormForm formModel}) params)? builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactiveHouseholdFormFormArrayBuilderT> control,
      ReactiveHouseholdFormFormArrayBuilderT? item,
      HouseholdFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveHouseholdFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveHouseholdFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveHouseholdFormFormArrayBuilderT>(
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

class ReactiveHouseholdFormFormFormGroupArrayBuilder<ReactiveHouseholdFormFormFormGroupArrayBuilderT>
    extends StatelessWidget {
  const ReactiveHouseholdFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveHouseholdFormFormFormGroupArrayBuilderT>>? extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveHouseholdFormFormFormGroupArrayBuilderT>> Function(
    HouseholdFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, HouseholdFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactiveHouseholdFormFormFormGroupArrayBuilderT? item,
    HouseholdFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveHouseholdFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactiveHouseholdFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
