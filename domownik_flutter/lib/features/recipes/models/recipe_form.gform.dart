// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_form.dart';

// **************************************************************************
// ReactiveFormsGenerator
// **************************************************************************

class ReactiveRecipeFormFormConsumer extends StatelessWidget {
  const ReactiveRecipeFormFormConsumer({Key? key, required this.builder, this.child}) : super(key: key);

  final Widget? child;

  final Widget Function(BuildContext context, RecipeFormForm formModel, Widget? child) builder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveRecipeFormForm.of(context);

    if (formModel is! RecipeFormForm) {
      throw FormControlParentNotFoundException(this);
    }
    return builder(context, formModel, child);
  }
}

class RecipeFormFormInheritedStreamer extends InheritedStreamer<dynamic> {
  const RecipeFormFormInheritedStreamer({
    Key? key,
    required this.form,
    required Stream<dynamic> stream,
    required Widget child,
  }) : super(stream, child, key: key);

  final RecipeFormForm form;
}

class ReactiveRecipeFormForm extends StatelessWidget {
  const ReactiveRecipeFormForm({
    Key? key,
    required this.form,
    required this.child,
    this.canPop,
    this.onPopInvokedWithResult,
  }) : super(key: key);

  final Widget child;

  final RecipeFormForm form;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  static RecipeFormForm? of(BuildContext context, {bool listen = true}) {
    if (listen) {
      return context.dependOnInheritedWidgetOfExactType<RecipeFormFormInheritedStreamer>()?.form;
    }

    final element = context.getElementForInheritedWidgetOfExactType<RecipeFormFormInheritedStreamer>();
    return element == null ? null : (element.widget as RecipeFormFormInheritedStreamer).form;
  }

  @override
  Widget build(BuildContext context) {
    return RecipeFormFormInheritedStreamer(
      form: form,
      stream: form.form.statusChanged,
      child: ReactiveFormPopScope(canPop: canPop, onPopInvokedWithResult: onPopInvokedWithResult, child: child),
    );
  }
}

extension ReactiveReactiveRecipeFormFormExt on BuildContext {
  RecipeFormForm? recipeFormFormWatch() => ReactiveRecipeFormForm.of(this);

  RecipeFormForm? recipeFormFormRead() => ReactiveRecipeFormForm.of(this, listen: false);
}

class RecipeFormFormBuilder extends StatefulWidget {
  const RecipeFormFormBuilder({
    Key? key,
    this.model,
    this.child,
    this.canPop,
    this.onPopInvokedWithResult,
    required this.builder,
    this.initState,
  }) : super(key: key);

  final RecipeForm? model;

  final Widget? child;

  final bool Function(FormGroup formGroup)? canPop;

  final ReactiveFormPopInvokedWithResultCallback<dynamic>? onPopInvokedWithResult;

  final Widget Function(BuildContext context, RecipeFormForm formModel, Widget? child) builder;

  final void Function(BuildContext context, RecipeFormForm formModel)? initState;

  @override
  _RecipeFormFormBuilderState createState() => _RecipeFormFormBuilderState();
}

class _RecipeFormFormBuilderState extends State<RecipeFormFormBuilder> {
  late RecipeFormForm _formModel;

  StreamSubscription<LogRecord>? _logSubscription;

  @override
  void initState() {
    _formModel = RecipeFormForm(RecipeFormForm.formElements(widget.model), null, null, initialModel: widget.model);

    if (_formModel.form.disabled) {
      _formModel.form.markAsDisabled();
    }

    widget.initState?.call(context, _formModel);

    _logSubscription = _logRecipeFormForm.onRecord.listen((LogRecord e) {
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
  void didUpdateWidget(covariant RecipeFormFormBuilder oldWidget) {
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
    return ReactiveRecipeFormForm(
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

final _logRecipeFormForm = Logger.detached('RecipeFormForm');

class RecipeFormForm implements FormModel<RecipeForm, RecipeForm> {
  RecipeFormForm(this.form, this.path, this._formModel, {RecipeForm? initialModel}) : _ownInitialModel = initialModel;

  static const String titleControlName = "title";

  static const String servingsControlName = "servings";

  static const String minutesControlName = "minutes";

  static const String sourceControlName = "source";

  static const String sourceUrlControlName = "sourceUrl";

  static const String tagsControlName = "tags";

  static const String ingredientsControlName = "ingredients";

  static const String stepsControlName = "steps";

  static const String notesControlName = "notes";

  final FormGroup form;

  final String? path;

  // ignore: unused_field
  final FormModel<dynamic, dynamic>? _formModel;

  final Map<String, bool> _disabled = {};

  RecipeForm? _ownInitialModel;

  late Map<String, Object?> _ownInitialRawValue = RecipeFormForm.formElements(_ownInitialModel).rawValue;

  String titleControlPath() => pathBuilder(titleControlName);

  String servingsControlPath() => pathBuilder(servingsControlName);

  String minutesControlPath() => pathBuilder(minutesControlName);

  String sourceControlPath() => pathBuilder(sourceControlName);

  String sourceUrlControlPath() => pathBuilder(sourceUrlControlName);

  String tagsControlPath() => pathBuilder(tagsControlName);

  String ingredientsControlPath() => pathBuilder(ingredientsControlName);

  String stepsControlPath() => pathBuilder(stepsControlName);

  String notesControlPath() => pathBuilder(notesControlName);

  String get _titleValue => titleControl.value ?? "";

  String get _servingsValue => servingsControl.value ?? "4";

  String get _minutesValue => minutesControl.value ?? "";

  String get _sourceValue => sourceControl.value ?? "";

  String get _sourceUrlValue => sourceUrlControl.value ?? "";

  String get _tagsValue => tagsControl.value ?? "";

  String get _ingredientsValue => ingredientsControl.value ?? "";

  String get _stepsValue => stepsControl.value ?? "";

  String get _notesValue => notesControl.value ?? "";

  String get _titleRawValue => titleControl.value ?? "";

  String get _servingsRawValue => servingsControl.value ?? "4";

  String get _minutesRawValue => minutesControl.value ?? "";

  String get _sourceRawValue => sourceControl.value ?? "";

  String get _sourceUrlRawValue => sourceUrlControl.value ?? "";

  String get _tagsRawValue => tagsControl.value ?? "";

  String get _ingredientsRawValue => ingredientsControl.value ?? "";

  String get _stepsRawValue => stepsControl.value ?? "";

  String get _notesRawValue => notesControl.value ?? "";

  bool get containsTitle {
    try {
      form.control(titleControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsServings {
    try {
      form.control(servingsControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsMinutes {
    try {
      form.control(minutesControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsSource {
    try {
      form.control(sourceControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsSourceUrl {
    try {
      form.control(sourceUrlControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsTags {
    try {
      form.control(tagsControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsIngredients {
    try {
      form.control(ingredientsControlPath());
      return true;
    } catch (e) {
      return false;
    }
  }

  bool get containsSteps {
    try {
      form.control(stepsControlPath());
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

  Map<String, dynamic> get servingsErrors => servingsControl.errors;

  Map<String, dynamic> get minutesErrors => minutesControl.errors;

  Map<String, dynamic> get sourceErrors => sourceControl.errors;

  Map<String, dynamic> get sourceUrlErrors => sourceUrlControl.errors;

  Map<String, dynamic> get tagsErrors => tagsControl.errors;

  Map<String, dynamic> get ingredientsErrors => ingredientsControl.errors;

  Map<String, dynamic> get stepsErrors => stepsControl.errors;

  Map<String, dynamic> get notesErrors => notesControl.errors;

  void get titleFocus => form.focus(titleControlPath());

  void get servingsFocus => form.focus(servingsControlPath());

  void get minutesFocus => form.focus(minutesControlPath());

  void get sourceFocus => form.focus(sourceControlPath());

  void get sourceUrlFocus => form.focus(sourceUrlControlPath());

  void get tagsFocus => form.focus(tagsControlPath());

  void get ingredientsFocus => form.focus(ingredientsControlPath());

  void get stepsFocus => form.focus(stepsControlPath());

  void get notesFocus => form.focus(notesControlPath());

  void titleValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    titleControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void servingsValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    servingsControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void minutesValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    minutesControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void sourceValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    sourceControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void sourceUrlValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    sourceUrlControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void tagsValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    tagsControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void ingredientsValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    ingredientsControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void stepsValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    stepsControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void notesValueUpdate(String value, {bool updateParent = true, bool emitEvent = true}) {
    notesControl.updateValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void titleValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    titleControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void servingsValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    servingsControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void minutesValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    minutesControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void sourceValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    sourceControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void sourceUrlValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    sourceUrlControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void tagsValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    tagsControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void ingredientsValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    ingredientsControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
  }

  void stepsValuePatch(String value, {bool updateParent = true, bool emitEvent = true}) {
    stepsControl.patchValue(value, updateParent: updateParent, emitEvent: emitEvent);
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

  void servingsValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => servingsControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void minutesValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => minutesControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void sourceValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => sourceControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void sourceUrlValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => sourceUrlControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void tagsValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => tagsControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void ingredientsValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => ingredientsControl.reset(
    value: value,
    updateParent: updateParent,
    emitEvent: emitEvent,
    removeFocus: removeFocus,
    disabled: disabled,
  );

  void stepsValueReset(
    String value, {
    bool updateParent = true,
    bool emitEvent = true,
    bool removeFocus = false,
    bool? disabled,
  }) => stepsControl.reset(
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

  FormControl<String> get servingsControl => form.control(servingsControlPath()) as FormControl<String>;

  FormControl<String> get minutesControl => form.control(minutesControlPath()) as FormControl<String>;

  FormControl<String> get sourceControl => form.control(sourceControlPath()) as FormControl<String>;

  FormControl<String> get sourceUrlControl => form.control(sourceUrlControlPath()) as FormControl<String>;

  FormControl<String> get tagsControl => form.control(tagsControlPath()) as FormControl<String>;

  FormControl<String> get ingredientsControl => form.control(ingredientsControlPath()) as FormControl<String>;

  FormControl<String> get stepsControl => form.control(stepsControlPath()) as FormControl<String>;

  FormControl<String> get notesControl => form.control(notesControlPath()) as FormControl<String>;

  void titleSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      titleControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      titleControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void servingsSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      servingsControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      servingsControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void minutesSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      minutesControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      minutesControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void sourceSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      sourceControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      sourceControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void sourceUrlSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      sourceUrlControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      sourceUrlControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void tagsSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      tagsControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      tagsControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void ingredientsSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      ingredientsControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      ingredientsControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
    }
  }

  void stepsSetDisabled(bool disabled, {bool updateParent = true, bool emitEvent = true}) {
    if (disabled) {
      stepsControl.markAsDisabled(updateParent: updateParent, emitEvent: emitEvent);
    } else {
      stepsControl.markAsEnabled(updateParent: updateParent, emitEvent: emitEvent);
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
  RecipeForm get model {
    final isValid = !currentForm.hasErrors && currentForm.errors.isEmpty;

    if (!isValid) {
      _logRecipeFormForm.warning(
        'Avoid calling `model` on invalid form.Possible exceptions for non-nullable fields which should be guarded by `required` validator.',
        null,
        StackTrace.current,
      );
    }
    return RecipeForm(
      title: _titleValue,
      servings: _servingsValue,
      minutes: _minutesValue,
      source: _sourceValue,
      sourceUrl: _sourceUrlValue,
      tags: _tagsValue,
      ingredients: _ingredientsValue,
      steps: _stepsValue,
      notes: _notesValue,
    );
  }

  @override
  RecipeForm get rawModel {
    return RecipeForm(
      title: _titleRawValue,
      servings: _servingsRawValue,
      minutes: _minutesRawValue,
      source: _sourceRawValue,
      sourceUrl: _sourceUrlRawValue,
      tags: _tagsRawValue,
      ingredients: _ingredientsRawValue,
      steps: _stepsRawValue,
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
  bool equalsTo(RecipeForm? other) {
    final currentForm = this.currentForm;

    return const DeepCollectionEquality().equals(currentForm.rawValue, RecipeFormForm.formElements(other).rawValue);
  }

  @override
  void submit({required void Function(RecipeForm model) onValid, void Function()? onNotValid}) {
    currentForm.markAllAsTouched();
    if (currentForm.valid) {
      onValid(model);
    } else {
      _logRecipeFormForm.info('Errors');
      _logRecipeFormForm.info('┗━━ ${form.errors}');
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

  RecipeForm? get initialModel {
    return _ownInitialModel;
  }

  void commitInitial([RecipeForm? newModel]) {
    _ownInitialModel = newModel ?? rawModel;
    _ownInitialRawValue = RecipeFormForm.formElements(_ownInitialModel).rawValue;
  }

  @override
  FormGroup get currentForm {
    return path == null ? form : form.control(path!) as FormGroup;
  }

  @override
  void updateValue(RecipeForm? value, {bool updateParent = true, bool emitEvent = true}) => currentForm.updateValue(
    RecipeFormForm.formElements(value).rawValue,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  @override
  void upsertValue(RecipeForm? value, {bool updateParent = true, bool emitEvent = true}) {
    final formElements = RecipeFormForm.formElements(value);

    currentForm.addAll(formElements.controls);
  }

  @override
  void reset({RecipeForm? value, bool updateParent = true, bool emitEvent = true}) => currentForm.reset(
    value: value != null ? formElements(value).rawValue : null,
    updateParent: updateParent,
    emitEvent: emitEvent,
  );

  String pathBuilder(String? pathItem) => [path, pathItem].whereType<String>().join(".");

  static FormGroup formElements(RecipeForm? recipeForm) => FormGroup(
    {
      titleControlName: FormControl<String>(
        value: recipeForm?.title,
        validators: [RequiredValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      servingsControlName: FormControl<String>(
        value: recipeForm?.servings,
        validators: [RequiredValidator(), PositiveIntValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      minutesControlName: FormControl<String>(
        value: recipeForm?.minutes,
        validators: [PositiveIntValidator()],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      sourceControlName: FormControl<String>(
        value: recipeForm?.source,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      sourceUrlControlName: FormControl<String>(
        value: recipeForm?.sourceUrl,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      tagsControlName: FormControl<String>(
        value: recipeForm?.tags,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      ingredientsControlName: FormControl<String>(
        value: recipeForm?.ingredients,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      stepsControlName: FormControl<String>(
        value: recipeForm?.steps,
        validators: [],
        asyncValidators: [],
        asyncValidatorsDebounceTime: 250,
        disabled: false,
        touched: false,
      ),
      notesControlName: FormControl<String>(
        value: recipeForm?.notes,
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

class ReactiveRecipeFormFormArrayBuilder<ReactiveRecipeFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveRecipeFormFormArrayBuilder({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveRecipeFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveRecipeFormFormArrayBuilderT>? Function(RecipeFormForm formModel)? control;

  final Widget Function(BuildContext context, List<Widget> itemList, RecipeFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    FormControl<ReactiveRecipeFormFormArrayBuilderT> control,
    ReactiveRecipeFormFormArrayBuilderT? item,
    RecipeFormForm formModel,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveRecipeFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveRecipeFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveRecipeFormFormArrayBuilderT>(
      formControl: formControl ?? control?.call(formModel),
      builder: builder != null ? (context, itemList) => builder(context, itemList, formModel) : null,
      itemBuilder: (context, i, control, item) => itemBuilder(context, i, control, item, formModel),
      emptyBuilder: emptyBuilder,
      controlFilter: controlFilter,
    );
  }
}

class ReactiveRecipeFormFormArrayBuilder2<ReactiveRecipeFormFormArrayBuilderT> extends StatelessWidget {
  const ReactiveRecipeFormFormArrayBuilder2({
    Key? key,
    this.control,
    this.formControl,
    this.builder,
    required this.itemBuilder,
    this.emptyBuilder,
    this.controlFilter,
  }) : assert(control != null || formControl != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final FormArray<ReactiveRecipeFormFormArrayBuilderT>? formControl;

  final FormArray<ReactiveRecipeFormFormArrayBuilderT>? Function(RecipeFormForm formModel)? control;

  final Widget Function(({BuildContext context, List<Widget> itemList, RecipeFormForm formModel}) params)? builder;

  final Widget Function(
    ({
      BuildContext context,
      int i,
      FormControl<ReactiveRecipeFormFormArrayBuilderT> control,
      ReactiveRecipeFormFormArrayBuilderT? item,
      RecipeFormForm formModel,
    })
    params,
  )
  itemBuilder;

  final Widget Function(BuildContext context)? emptyBuilder;

  final bool Function(FormControl<ReactiveRecipeFormFormArrayBuilderT> control)? controlFilter;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveRecipeFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final builder = this.builder;
    final itemBuilder = this.itemBuilder;

    return ReactiveFormArrayItemBuilder<ReactiveRecipeFormFormArrayBuilderT>(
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

class ReactiveRecipeFormFormFormGroupArrayBuilder<ReactiveRecipeFormFormFormGroupArrayBuilderT>
    extends StatelessWidget {
  const ReactiveRecipeFormFormFormGroupArrayBuilder({
    Key? key,
    this.extended,
    this.getExtended,
    this.builder,
    required this.itemBuilder,
  }) : assert(extended != null || getExtended != null, "You have to specify `control` or `formControl`!"),
       super(key: key);

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveRecipeFormFormFormGroupArrayBuilderT>>? extended;

  final ExtendedControl<List<Map<String, Object?>?>, List<ReactiveRecipeFormFormFormGroupArrayBuilderT>> Function(
    RecipeFormForm formModel,
  )?
  getExtended;

  final Widget Function(BuildContext context, List<Widget> itemList, RecipeFormForm formModel)? builder;

  final Widget Function(
    BuildContext context,
    int i,
    ReactiveRecipeFormFormFormGroupArrayBuilderT? item,
    RecipeFormForm formModel,
  )
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final formModel = ReactiveRecipeFormForm.of(context);

    if (formModel == null) {
      throw FormControlParentNotFoundException(this);
    }

    final value = (extended ?? getExtended?.call(formModel))!;

    return StreamBuilder<List<Map<String, Object?>?>?>(
      stream: value.control.valueChanges,
      builder: (context, snapshot) {
        final itemList = (value.value() ?? <ReactiveRecipeFormFormFormGroupArrayBuilderT>[])
            .asMap()
            .map((i, item) => MapEntry(i, itemBuilder(context, i, item, formModel)))
            .values
            .toList();

        return builder?.call(context, itemList, formModel) ?? Column(children: itemList);
      },
    );
  }
}
