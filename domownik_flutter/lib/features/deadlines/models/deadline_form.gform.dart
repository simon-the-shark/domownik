// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'deadline_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactiveDeadlineFormFormConsumer extends StatelessWidget {
  const ReactiveDeadlineFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, DeadlineFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveDeadlineFormForm.of(context);

    if (formModel is! DeadlineFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class DeadlineFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const DeadlineFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final DeadlineFormForm form;
}

class ReactiveDeadlineFormForm extends StatelessWidget {
  const ReactiveDeadlineFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final DeadlineFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static DeadlineFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<DeadlineFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<DeadlineFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as DeadlineFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return DeadlineFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactiveDeadlineFormFormExt on BuildContext {
  DeadlineFormForm? deadlineFormFormWatch() => ReactiveDeadlineFormForm.of(this);

  DeadlineFormForm? deadlineFormFormRead() => ReactiveDeadlineFormForm.of(this, listen: false);
}

class DeadlineFormFormBuilder extends StatefulWidget {
  const DeadlineFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final DeadlineForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, DeadlineFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, DeadlineFormForm formModel)? initState;

  @override
  _DeadlineFormFormBuilderState createState() => _DeadlineFormFormBuilderState();
}

class _DeadlineFormFormBuilderState extends State<DeadlineFormFormBuilder> {
  late DeadlineFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = DeadlineFormForm(DeadlineFormForm.formElements(widget.model), null, null, initialModel: widget.model);

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logDeadlineFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant DeadlineFormFormBuilder oldWidget) {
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
    return ReactiveDeadlineFormForm(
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

final _logDeadlineFormForm = Logger.detached('DeadlineFormForm');

class DeadlineFormForm implements FormModel<DeadlineForm, DeadlineForm> {
  DeadlineFormForm(this.form, this.path, this._formModel, {DeadlineForm? initialModel})
    : _ownInitialModel = initialModel;

  static const String titleControlName = "title";

  static const String notesControlName = "notes";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  DeadlineForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = DeadlineFormForm.formElements(_ownInitialModel).rawValue;

  String titleControlPath() => pathBuilder(titleControlName);

  String notesControlPath() => pathBuilder(notesControlName);

  String get _titleValue => titleControl.value ?? "";

  String get _notesValue => notesControl.value ?? "";

  String get _titleRawValue => titleControl.value ?? "";

  String get _notesRawValue => notesControl.value ?? "";

  bool get containsTitle {
    try {
      form.control(titleControlPath());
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

  Map<String, dynamic> get titleErrors => titleControl.errors;

  Map<String, dynamic> get notesErrors => notesControl.errors;

  void get titleFocus => form.focus(titleControlPath());

  void get notesFocus => form.focus(notesControlPath());

  void titleValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    titleControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void notesValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    notesControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void titleValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    titleControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void notesValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    notesControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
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

  FormControl<String> get titleControl => form.control(titleControlPath()) as FormControl<String>;

  FormControl<String> get notesControl => form.control(notesControlPath()) as FormControl<String>;

  void titleSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      titleControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      titleControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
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
  DeadlineForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logDeadlineFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return DeadlineForm(title: _titleValue, notes: _notesValue);
  }

  @override
  DeadlineForm get rawModel {
    return DeadlineForm(title: _titleRawValue, notes: _notesRawValue);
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
  bool equalsTo(DeadlineForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(currentForm.rawValue, DeadlineFormForm.formElements(other).rawValue);
  }

  @override
  void submit({required void Function(DeadlineForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logDeadlineFormForm.info('Errors');
      _logDeadlineFormForm.info('┗━━ ${form.errors}');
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

  DeadlineForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([DeadlineForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = DeadlineFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(DeadlineForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm.updateValue(
    DeadlineFormForm.formElements(value).rawValue,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  @override
  void upsertValue(DeadlineForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = DeadlineFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({DeadlineForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(DeadlineForm? deadlineForm) => FormGroup(
    {
      titleControlName: FormControl<String>(
        value: deadlineForm?.title,
        validators: [RequiredValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      notesControlName: FormControl<String>(
        value: deadlineForm?.notes,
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

class ReactiveDeadlineFormFormArrayBuilder<ReactiveDeadlineFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveDeadlineFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveDeadlineFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveDeadlineFormFormArrayBuilderT>? Function(DeadlineFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, DeadlineFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactiveDeadlineFormFormArrayBuilderT> control,
    ReactiveDeadlineFormFormArrayBuilderT? item,
    DeadlineFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveDeadlineFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveDeadlineFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveDeadlineFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveDeadlineFormFormArrayBuilder2<ReactiveDeadlineFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveDeadlineFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveDeadlineFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveDeadlineFormFormArrayBuilderT>? Function(DeadlineFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, DeadlineFormForm formModel}) params)? builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactiveDeadlineFormFormArrayBuilderT> control,
      ReactiveDeadlineFormFormArrayBuilderT? item,
      DeadlineFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveDeadlineFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveDeadlineFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveDeadlineFormFormArrayBuilderT>(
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

class ReactiveDeadlineFormFormFormGroupArrayBuilder<ReactiveDeadlineFormFormFormGroupArrayBuilderT>
    extends StatelessWidget {
  const ReactiveDeadlineFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveDeadlineFormFormFormGroupArrayBuilderT>>? extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveDeadlineFormFormFormGroupArrayBuilderT>> Function(
    DeadlineFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, DeadlineFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactiveDeadlineFormFormFormGroupArrayBuilderT? item,
    DeadlineFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveDeadlineFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactiveDeadlineFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
