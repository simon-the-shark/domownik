// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cookidoo_sign_in_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactiveCookidooSignInFormFormConsumer extends StatelessWidget {
  const ReactiveCookidooSignInFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, CookidooSignInFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveCookidooSignInFormForm.of(context);

    if (formModel is! CookidooSignInFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class CookidooSignInFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const CookidooSignInFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final CookidooSignInFormForm form;
}

class ReactiveCookidooSignInFormForm extends StatelessWidget {
  const ReactiveCookidooSignInFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final CookidooSignInFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static CookidooSignInFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<CookidooSignInFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<CookidooSignInFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as CookidooSignInFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return CookidooSignInFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactiveCookidooSignInFormFormExt on BuildContext {
  CookidooSignInFormForm? cookidooSignInFormFormWatch() => ReactiveCookidooSignInFormForm.of(this);

  CookidooSignInFormForm? cookidooSignInFormFormRead() => ReactiveCookidooSignInFormForm.of(this, listen: false);
}

class CookidooSignInFormFormBuilder extends StatefulWidget {
  const CookidooSignInFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final CookidooSignInForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, CookidooSignInFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, CookidooSignInFormForm formModel)? initState;

  @override
  _CookidooSignInFormFormBuilderState createState() => _CookidooSignInFormFormBuilderState();
}

class _CookidooSignInFormFormBuilderState extends State<CookidooSignInFormFormBuilder> {
  late CookidooSignInFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = CookidooSignInFormForm(
      CookidooSignInFormForm.formElements(widget.model),
      null,
      null,
      initialModel: widget.model,
    );

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logCookidooSignInFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant CookidooSignInFormFormBuilder oldWidget) {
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
    return ReactiveCookidooSignInFormForm(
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

final _logCookidooSignInFormForm = Logger.detached('CookidooSignInFormForm');

class CookidooSignInFormForm implements FormModel<CookidooSignInForm, CookidooSignInForm> {
  CookidooSignInFormForm(this.form, this.path, this._formModel, {CookidooSignInForm? initialModel})
    : _ownInitialModel = initialModel;

  static const String emailControlName = "email";

  static const String passwordControlName = "password";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  CookidooSignInForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = CookidooSignInFormForm.formElements(_ownInitialModel).rawValue;

  String emailControlPath() => pathBuilder(emailControlName);

  String passwordControlPath() => pathBuilder(passwordControlName);

  String get _emailValue => emailControl.value ?? "";

  String get _passwordValue => passwordControl.value ?? "";

  String get _emailRawValue => emailControl.value ?? "";

  String get _passwordRawValue => passwordControl.value ?? "";

  bool get containsEmail {
    try {
      form.control(emailControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsPassword {
    try {
      form.control(passwordControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  Map<String, dynamic> get emailErrors => emailControl.errors;

  Map<String, dynamic> get passwordErrors => passwordControl.errors;

  void get emailFocus => form.focus(emailControlPath());

  void get passwordFocus => form.focus(passwordControlPath());

  void emailValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    emailControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void passwordValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    passwordControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void emailValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    emailControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void passwordValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    passwordControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void emailValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => emailControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void passwordValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => passwordControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  FormControl<String> get emailControl => form.control(emailControlPath()) as FormControl<String>;

  FormControl<String> get passwordControl => form.control(passwordControlPath()) as FormControl<String>;

  void emailSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      emailControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      emailControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void passwordSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      passwordControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      passwordControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  @override
  CookidooSignInForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logCookidooSignInFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return CookidooSignInForm(email: _emailValue, password: _passwordValue);
  }

  @override
  CookidooSignInForm get rawModel {
    return CookidooSignInForm(email: _emailRawValue, password: _passwordRawValue);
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
  bool equalsTo(CookidooSignInForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(
      currentForm.rawValue,
      CookidooSignInFormForm.formElements(other).rawValue,
    );
  }

  @override
  void submit({required void Function(CookidooSignInForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logCookidooSignInFormForm.info('Errors');
      _logCookidooSignInFormForm.info('┗━━ ${form.errors}');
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

  CookidooSignInForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([CookidooSignInForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = CookidooSignInFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(CookidooSignInForm? value, {bool updateParent = true, bool emitEvent = true}) =>
      currentForm.updateValue(
        CookidooSignInFormForm.formElements(value).rawValue,
        updateParent: updateParent,
        emitEvent: emitEvent,
      );

  @override
  void upsertValue(CookidooSignInForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = CookidooSignInFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({CookidooSignInForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(CookidooSignInForm? cookidooSignInForm) => FormGroup(
    {
      emailControlName: FormControl<String>(
        value: cookidooSignInForm?.email,
        validators: [RequiredValidator(), EmailValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      passwordControlName: FormControl<String>(
        value: cookidooSignInForm?.password,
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

class ReactiveCookidooSignInFormFormArrayBuilder<ReactiveCookidooSignInFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveCookidooSignInFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveCookidooSignInFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveCookidooSignInFormFormArrayBuilderT>? Function(CookidooSignInFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, CookidooSignInFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactiveCookidooSignInFormFormArrayBuilderT> control,
    ReactiveCookidooSignInFormFormArrayBuilderT? item,
    CookidooSignInFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveCookidooSignInFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveCookidooSignInFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveCookidooSignInFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveCookidooSignInFormFormArrayBuilder2<ReactiveCookidooSignInFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveCookidooSignInFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveCookidooSignInFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveCookidooSignInFormFormArrayBuilderT>? Function(CookidooSignInFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, CookidooSignInFormForm formModel}) params)?
  builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactiveCookidooSignInFormFormArrayBuilderT> control,
      ReactiveCookidooSignInFormFormArrayBuilderT? item,
      CookidooSignInFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveCookidooSignInFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveCookidooSignInFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveCookidooSignInFormFormArrayBuilderT>(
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

class ReactiveCookidooSignInFormFormFormGroupArrayBuilder<ReactiveCookidooSignInFormFormFormGroupArrayBuilderT>
    extends StatelessWidget {
  const ReactiveCookidooSignInFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveCookidooSignInFormFormFormGroupArrayBuilderT>>?
  extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveCookidooSignInFormFormFormGroupArrayBuilderT>>
  Function(CookidooSignInFormForm formModel)?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, CookidooSignInFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactiveCookidooSignInFormFormFormGroupArrayBuilderT? item,
    CookidooSignInFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveCookidooSignInFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactiveCookidooSignInFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
