// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactiveEventFormFormConsumer extends StatelessWidget {
  const ReactiveEventFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, EventFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveEventFormForm.of(context);

    if (formModel is! EventFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class EventFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const EventFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final EventFormForm form;
}

class ReactiveEventFormForm extends StatelessWidget {
  const ReactiveEventFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final EventFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static EventFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<EventFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<EventFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as EventFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return EventFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactiveEventFormFormExt on BuildContext {
  EventFormForm? eventFormFormWatch() => ReactiveEventFormForm.of(this);

  EventFormForm? eventFormFormRead() => ReactiveEventFormForm.of(this, listen: false);
}

class EventFormFormBuilder extends StatefulWidget {
  const EventFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final EventForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, EventFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, EventFormForm formModel)? initState;

  @override
  _EventFormFormBuilderState createState() => _EventFormFormBuilderState();
}

class _EventFormFormBuilderState extends State<EventFormFormBuilder> {
  late EventFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = EventFormForm(EventFormForm.formElements(widget.model), null, null, initialModel: widget.model);

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logEventFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant EventFormFormBuilder oldWidget) {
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
    return ReactiveEventFormForm(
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

final _logEventFormForm = Logger.detached('EventFormForm');

class EventFormForm implements FormModel<EventForm, EventForm> {
  EventFormForm(this.form, this.path, this._formModel, {EventForm? initialModel}) : _ownInitialModel = initialModel;

  static const String titleControlName = "title";

  static const String startControlName = "start";

  static const String endControlName = "end";

  static const String placeControlName = "place";

  static const String notesControlName = "notes";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  EventForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = EventFormForm.formElements(_ownInitialModel).rawValue;

  String titleControlPath() => pathBuilder(titleControlName);

  String startControlPath() => pathBuilder(startControlName);

  String endControlPath() => pathBuilder(endControlName);

  String placeControlPath() => pathBuilder(placeControlName);

  String notesControlPath() => pathBuilder(notesControlName);

  String get _titleValue => titleControl.value ?? "";

  String get _startValue => startControl.value ?? "";

  String get _endValue => endControl.value ?? "";

  String get _placeValue => placeControl.value ?? "";

  String get _notesValue => notesControl.value ?? "";

  String get _titleRawValue => titleControl.value ?? "";

  String get _startRawValue => startControl.value ?? "";

  String get _endRawValue => endControl.value ?? "";

  String get _placeRawValue => placeControl.value ?? "";

  String get _notesRawValue => notesControl.value ?? "";

  bool get containsTitle {
    try {
      form.control(titleControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsStart {
    try {
      form.control(startControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsEnd {
    try {
      form.control(endControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsPlace {
    try {
      form.control(placeControlPath());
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

  Map<String, dynamic> get startErrors => startControl.errors;

  Map<String, dynamic> get endErrors => endControl.errors;

  Map<String, dynamic> get placeErrors => placeControl.errors;

  Map<String, dynamic> get notesErrors => notesControl.errors;

  void get titleFocus => form.focus(titleControlPath());

  void get startFocus => form.focus(startControlPath());

  void get endFocus => form.focus(endControlPath());

  void get placeFocus => form.focus(placeControlPath());

  void get notesFocus => form.focus(notesControlPath());

  void titleValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    titleControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void startValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    startControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void endValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    endControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void placeValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    placeControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void notesValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    notesControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void titleValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    titleControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void startValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    startControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void endValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    endControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void placeValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    placeControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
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

  void startValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => startControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void endValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => endControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void placeValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => placeControl.reset(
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

  FormControl<String> get startControl => form.control(startControlPath()) as FormControl<String>;

  FormControl<String> get endControl => form.control(endControlPath()) as FormControl<String>;

  FormControl<String> get placeControl => form.control(placeControlPath()) as FormControl<String>;

  FormControl<String> get notesControl => form.control(notesControlPath()) as FormControl<String>;

  void titleSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      titleControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      titleControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void startSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      startControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      startControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void endSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      endControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      endControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void placeSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      placeControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      placeControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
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
  EventForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logEventFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return EventForm(title: _titleValue, start: _startValue, end: _endValue, place: _placeValue, notes: _notesValue);
  }

  @override
  EventForm get rawModel {
    return EventForm(
      title: _titleRawValue,
      start: _startRawValue,
      end: _endRawValue,
      place: _placeRawValue,
      notes: _notesRawValue,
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
  bool equalsTo(EventForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(currentForm.rawValue, EventFormForm.formElements(other).rawValue);
  }

  @override
  void submit({required void Function(EventForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logEventFormForm.info('Errors');
      _logEventFormForm.info('┗━━ ${form.errors}');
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

  EventForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([EventForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = EventFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(EventForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm.updateValue(
    EventFormForm.formElements(value).rawValue,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  @override
  void upsertValue(EventForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = EventFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({EventForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(EventForm? eventForm) => FormGroup(
    {
      titleControlName: FormControl<String>(
        value: eventForm?.title,
        validators: [RequiredValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      startControlName: FormControl<String>(
        value: eventForm?.start,
        validators: [TimeValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      endControlName: FormControl<String>(
        value: eventForm?.end,
        validators: [TimeValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      placeControlName: FormControl<String>(
        value: eventForm?.place,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      notesControlName: FormControl<String>(
        value: eventForm?.notes,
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

class ReactiveEventFormFormArrayBuilder<ReactiveEventFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveEventFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveEventFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveEventFormFormArrayBuilderT>? Function(EventFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, EventFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactiveEventFormFormArrayBuilderT> control,
    ReactiveEventFormFormArrayBuilderT? item,
    EventFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveEventFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveEventFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveEventFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveEventFormFormArrayBuilder2<ReactiveEventFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveEventFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveEventFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveEventFormFormArrayBuilderT>? Function(EventFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, EventFormForm formModel}) params)? builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactiveEventFormFormArrayBuilderT> control,
      ReactiveEventFormFormArrayBuilderT? item,
      EventFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveEventFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveEventFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveEventFormFormArrayBuilderT>(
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

class ReactiveEventFormFormFormGroupArrayBuilder<ReactiveEventFormFormFormGroupArrayBuilderT> extends StatelessWidget {
  const ReactiveEventFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveEventFormFormFormGroupArrayBuilderT>>? extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveEventFormFormFormGroupArrayBuilderT>> Function(
    EventFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, EventFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactiveEventFormFormFormGroupArrayBuilderT? item,
    EventFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveEventFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactiveEventFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
