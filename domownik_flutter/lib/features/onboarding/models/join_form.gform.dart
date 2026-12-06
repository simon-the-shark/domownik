// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactiveJoinFormFormConsumer extends StatelessWidget {
  const ReactiveJoinFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, JoinFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveJoinFormForm.of(context);

    if (formModel is! JoinFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class JoinFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const JoinFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final JoinFormForm form;
}

class ReactiveJoinFormForm extends StatelessWidget {
  const ReactiveJoinFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final JoinFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static JoinFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<JoinFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<JoinFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as JoinFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return JoinFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactiveJoinFormFormExt on BuildContext {
  JoinFormForm? joinFormFormWatch() => ReactiveJoinFormForm.of(this);

  JoinFormForm? joinFormFormRead() => ReactiveJoinFormForm.of(this, listen: false);
}

class JoinFormFormBuilder extends StatefulWidget {
  const JoinFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final JoinForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, JoinFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, JoinFormForm formModel)? initState;

  @override
  _JoinFormFormBuilderState createState() => _JoinFormFormBuilderState();
}

class _JoinFormFormBuilderState extends State<JoinFormFormBuilder> {
  late JoinFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = JoinFormForm(JoinFormForm.formElements(widget.model), null, null, initialModel: widget.model);

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logJoinFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant JoinFormFormBuilder oldWidget) {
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
    return ReactiveJoinFormForm(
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

final _logJoinFormForm = Logger.detached('JoinFormForm');

class JoinFormForm implements FormModel<JoinForm, JoinForm> {
  JoinFormForm(this.form, this.path, this._formModel, {JoinForm? initialModel}) : _ownInitialModel = initialModel;

  static const String codeControlName = "code";

  static const String myNameControlName = "myName";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  JoinForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = JoinFormForm.formElements(_ownInitialModel).rawValue;

  String codeControlPath() => pathBuilder(codeControlName);

  String myNameControlPath() => pathBuilder(myNameControlName);

  String get _codeValue => codeControl.value ?? "";

  String get _myNameValue => myNameControl.value ?? "";

  String get _codeRawValue => codeControl.value ?? "";

  String get _myNameRawValue => myNameControl.value ?? "";

  bool get containsCode {
    try {
      form.control(codeControlPath());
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

  Map<String, dynamic> get codeErrors => codeControl.errors;

  Map<String, dynamic> get myNameErrors => myNameControl.errors;

  void get codeFocus => form.focus(codeControlPath());

  void get myNameFocus => form.focus(myNameControlPath());

  void codeValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    codeControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void myNameValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    myNameControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void codeValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    codeControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void myNameValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    myNameControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void codeValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => codeControl.reset(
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

  FormControl<String> get codeControl => form.control(codeControlPath()) as FormControl<String>;

  FormControl<String> get myNameControl => form.control(myNameControlPath()) as FormControl<String>;

  void codeSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      codeControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      codeControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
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
  JoinForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logJoinFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return JoinForm(code: _codeValue, myName: _myNameValue);
  }

  @override
  JoinForm get rawModel {
    return JoinForm(code: _codeRawValue, myName: _myNameRawValue);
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
  bool equalsTo(JoinForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(currentForm.rawValue, JoinFormForm.formElements(other).rawValue);
  }

  @override
  void submit({required void Function(JoinForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logJoinFormForm.info('Errors');
      _logJoinFormForm.info('┗━━ ${form.errors}');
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

  JoinForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([JoinForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = JoinFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(JoinForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm.updateValue(
    JoinFormForm.formElements(value).rawValue,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  @override
  void upsertValue(JoinForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = JoinFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({JoinForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(JoinForm? joinForm) => FormGroup(
    {
      codeControlName: FormControl<String>(
        value: joinForm?.code,
        validators: [RequiredValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      myNameControlName: FormControl<String>(
        value: joinForm?.myName,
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

class ReactiveJoinFormFormArrayBuilder<ReactiveJoinFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveJoinFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveJoinFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveJoinFormFormArrayBuilderT>? Function(JoinFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, JoinFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactiveJoinFormFormArrayBuilderT> control,
    ReactiveJoinFormFormArrayBuilderT? item,
    JoinFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveJoinFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveJoinFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveJoinFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveJoinFormFormArrayBuilder2<ReactiveJoinFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveJoinFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveJoinFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveJoinFormFormArrayBuilderT>? Function(JoinFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, JoinFormForm formModel}) params)? builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactiveJoinFormFormArrayBuilderT> control,
      ReactiveJoinFormFormArrayBuilderT? item,
      JoinFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveJoinFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveJoinFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveJoinFormFormArrayBuilderT>(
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

class ReactiveJoinFormFormFormGroupArrayBuilder<ReactiveJoinFormFormFormGroupArrayBuilderT> extends StatelessWidget {
  const ReactiveJoinFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveJoinFormFormFormGroupArrayBuilderT>>? extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveJoinFormFormFormGroupArrayBuilderT>> Function(
    JoinFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, JoinFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactiveJoinFormFormFormGroupArrayBuilderT? item,
    JoinFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveJoinFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactiveJoinFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
