/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: no_leading_underscores_for_local_identifiers

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'dart:io' as _idi;
import 'dart:typed_data' as _idt;

import 'package:domownik_server/src/generated/ai/document_reading.dart' as _i6wxqgwu;
import 'package:domownik_server/src/generated/ai/listed_rule.dart' as _ie2ahgj4;
import 'package:domownik_server/src/generated/ai/medicine_box_reading.dart' as _i4rtqel6;
import 'package:domownik_server/src/generated/ai/photo_kind.dart' as _iszis0sm;
import 'package:domownik_server/src/generated/ai/receipt_reading.dart' as _irxzhu35;
import 'package:domownik_server/src/generated/ai/recipe_reading.dart' as _i2terwax;
import 'package:domownik_server/src/generated/ai/rule_proposal.dart' as _iubdfvau;
import 'package:domownik_server/src/generated/ai/rules_answer.dart' as _i8g2hdi6;
import 'package:domownik_server/src/generated/apartment/apartment_status.dart' as _ijwqo5z4;
import 'package:domownik_server/src/generated/cookidoo/cookidoo_change.dart' as _ih3me55p;
import 'package:domownik_server/src/generated/cookidoo/cookidoo_list.dart' as _itrsy25c;
import 'package:domownik_server/src/generated/cookidoo/cookidoo_status.dart' as _i5pgesex;
import 'package:domownik_server/src/generated/expenses/exchange_rate.dart' as _ikmscvls;
import 'package:domownik_server/src/generated/inbox/mailbox_info.dart' as _iwbksn21;
import 'package:domownik_server/src/generated/medicine/medicine_pack.dart' as _i6pg4wr7;
import 'package:domownik_server/src/generated/recipes/web_recipe.dart' as _i1lx9zar;
import 'package:domownik_server/src/generated/trips/trip_weather.dart' as _icdbikwt;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart' as _iacs;
import 'package:serverpod_test/serverpod_test.dart' as _ist;
import 'package:domownik_server/src/generated/protocol.dart';
import 'package:domownik_server/src/generated/endpoints.dart';
export 'package:serverpod_test/serverpod_test_public_exports.dart';

/// Creates a new test group that takes a callback that can be used to write tests.
/// The callback has two parameters: `sessionBuilder` and `endpoints`.
/// `sessionBuilder` is used to build a `Session` object that represents the server state during an endpoint call and is used to set up scenarios.
/// `endpoints` contains all your Serverpod endpoints and lets you call them:
/// ```dart
/// withServerpod('Given Example endpoint', (sessionBuilder, endpoints) {
///   test('when calling `hello` then should return greeting', () async {
///     final greeting = await endpoints.example.hello(sessionBuilder, 'Michael');
///     expect(greeting, 'Hello Michael');
///   });
/// });
/// ```
///
/// **Configuration options**
///
/// [applyMigrations] Whether pending migrations should be applied when starting Serverpod. Defaults to `true`
///
/// [enableSessionLogging] Whether session logging should be enabled. Defaults to `false`
///
/// [ephemeralDatabase] Whether this group gets its own empty database, created when the group starts and dropped when it finishes. Defaults to `true`.
/// Set this to `false` to use the database configured for [runMode], including a previously seeded database. [configOverride] can still replace that database. The configured database is not created or dropped, so groups that share it cannot run in parallel. [rollbackDatabase] still controls whether writes inside the group are rolled back.
///
/// [rollbackDatabase] Options for when to rollback the database during the test lifecycle.
/// By default `withServerpod` does all database operations inside a transaction that is rolled back after each `test` case.
/// Just like the following enum describes, the behavior of the automatic rollbacks can be configured:
/// ```dart
/// /// Options for when to rollback the database during the test lifecycle.
/// enum RollbackDatabase {
///   /// After each test. This is the default.
///   afterEach,
///
///   /// After all tests.
///   afterAll,
///
///   /// Disable rolling back the database.
///   disabled,
/// }
/// ```
///
/// [runMode] The run mode that Serverpod should be running in. Defaults to `test`.
///
/// [serverpodLoggingMode] The logging mode used when creating Serverpod. Defaults to `ServerpodLoggingMode.normal`
///
/// [serverpodStartTimeout] The timeout to use when starting Serverpod, which connects to the database among other things. Defaults to `Duration(seconds: 120)`.
///
/// [testServerOutputMode] Options for controlling test server output during test execution. Defaults to `TestServerOutputMode.normal`.
/// ```dart
/// /// Options for controlling test server output during test execution.
/// enum TestServerOutputMode {
///   /// Default mode - only stderr is printed (stdout suppressed).
///   /// This hides normal startup/shutdown logs while preserving error messages.
///   normal,
///
///   /// All logging - both stdout and stderr are printed.
///   /// Useful for debugging when you need to see all server output.
///   verbose,
///
///   /// No logging - both stdout and stderr are suppressed.
///   /// Completely silent mode, useful when you don't want any server output.
///   silent,
/// }
/// ```
///
/// [configOverride] A function to override the server configuration. This function is called with
/// the default server configuration after it is loaded from the config/ directory
/// and before it is used to start the server. Use this to override particular
/// settings in the server configuration.
///
/// [databaseInterceptor] Optional interceptor that replaces the default database for each session.
/// See [Serverpod.databaseInterceptor] for more information.
///
/// [testGroupTagsOverride] By default Serverpod test tools tags the `withServerpod` test group with `"integration"`.
/// This is to provide a simple way to only run unit or integration tests.
/// This property allows this tag to be overridden to something else. Defaults to `['integration']`.
///
/// [experimentalFeatures] Optionally specify experimental features. See [Serverpod] for more information.
///
/// [serverDirectory] The server package directory `config/<runMode>.yaml`, `config/passwords.yaml`,
/// and `migrations/<module>/...` are resolved against. Defaults to
/// [Directory.current] at the time the test boots. Pass this when the test
/// isolate's cwd is not the server package root (e.g. running tests from a
/// workspace parent directory) so config and migrations are still loaded
/// from the right place.
@_ist.isTestGroup
void withServerpod(
  String testGroupName,
  _ist.TestClosure<TestEndpoints> testClosure, {
  bool? applyMigrations,
  _is.ServerpodConfig Function(_is.ServerpodConfig)? configOverride,
  _is.DatabaseInterceptor? databaseInterceptor,
  bool? enableSessionLogging,
  bool? ephemeralDatabase,
  _is.ExperimentalFeatures? experimentalFeatures,
  _ist.RollbackDatabase? rollbackDatabase,
  String? runMode,
  _is.RuntimeParametersListBuilder? runtimeParametersBuilder,
  _idi.Directory? serverDirectory,
  _is.ServerpodLoggingMode? serverpodLoggingMode,
  Duration? serverpodStartTimeout,
  List<String>? testGroupTagsOverride,
  _ist.TestServerOutputMode? testServerOutputMode,
}) {
  _ist.buildWithServerpod<_InternalTestEndpoints>(
    testGroupName,
    _ist.TestServerpod(
      testEndpoints: _InternalTestEndpoints(),
      endpoints: Endpoints(),
      serializationManager: Protocol(),
      runMode: runMode,
      applyMigrations: applyMigrations,
      ephemeralDatabase: ephemeralDatabase,
      isDatabaseEnabled: true,
      serverpodLoggingMode: serverpodLoggingMode,
      testServerOutputMode: testServerOutputMode,
      serverDirectory: serverDirectory,
      experimentalFeatures: experimentalFeatures,
      configOverride: configOverride,
      runtimeParametersBuilder: runtimeParametersBuilder,
      databaseInterceptor: databaseInterceptor,
    ),
    maybeRollbackDatabase: rollbackDatabase,
    maybeEnableSessionLogging: enableSessionLogging,
    maybeTestGroupTagsOverride: testGroupTagsOverride,
    maybeServerpodStartTimeout: serverpodStartTimeout,
    maybeTestServerOutputMode: testServerOutputMode,
  )(testClosure);
}

class TestEndpoints {
  late final _AssistantEndpoint assistant;

  late final _ApartmentEndpoint apartment;

  late final _AttachmentEndpoint attachment;

  late final _AccountEndpoint account;

  late final _GoogleIdpEndpoint googleIdp;

  late final _JwtRefreshEndpoint jwtRefresh;

  late final _CookidooEndpoint cookidoo;

  late final _ServerVersionEndpoint serverVersion;

  late final _HouseholdEndpoint household;

  late final _InboxEndpoint inbox;

  late final _MedicineRegistryEndpoint medicineRegistry;

  late final _ExchangeRateEndpoint exchangeRate;

  late final _RecipeImportEndpoint recipeImport;

  late final _WeatherEndpoint weather;
}

class _InternalTestEndpoints extends TestEndpoints implements _ist.InternalTestEndpoints {
  @override
  void initialize(_is.SerializationManager serializationManager, _is.EndpointDispatch endpoints) {
    assistant = _AssistantEndpoint(endpoints, serializationManager);
    apartment = _ApartmentEndpoint(endpoints, serializationManager);
    attachment = _AttachmentEndpoint(endpoints, serializationManager);
    account = _AccountEndpoint(endpoints, serializationManager);
    googleIdp = _GoogleIdpEndpoint(endpoints, serializationManager);
    jwtRefresh = _JwtRefreshEndpoint(endpoints, serializationManager);
    cookidoo = _CookidooEndpoint(endpoints, serializationManager);
    serverVersion = _ServerVersionEndpoint(endpoints, serializationManager);
    household = _HouseholdEndpoint(endpoints, serializationManager);
    inbox = _InboxEndpoint(endpoints, serializationManager);
    medicineRegistry = _MedicineRegistryEndpoint(endpoints, serializationManager);
    exchangeRate = _ExchangeRateEndpoint(endpoints, serializationManager);
    recipeImport = _RecipeImportEndpoint(endpoints, serializationManager);
    weather = _WeatherEndpoint(endpoints, serializationManager);
  }
}

class _AssistantEndpoint {
  _AssistantEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_iszis0sm.PhotoKind?> photoKind(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    _idt.ByteData photo,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'assistant',
        method: 'photoKind',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'assistant',
          methodName: 'photoKind',
          parameters: _ist.testObjectToJson({'space': space, 'photo': photo}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_iszis0sm.PhotoKind?>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_irxzhu35.ReceiptReading> receipt(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    _idt.ByteData photo,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'assistant',
        method: 'receipt',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'assistant',
          methodName: 'receipt',
          parameters: _ist.testObjectToJson({'space': space, 'photo': photo}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_irxzhu35.ReceiptReading>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i4rtqel6.MedicineBoxReading> medicineBox(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    _idt.ByteData photo,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'assistant',
        method: 'medicineBox',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'assistant',
          methodName: 'medicineBox',
          parameters: _ist.testObjectToJson({'space': space, 'photo': photo}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_i4rtqel6.MedicineBoxReading>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i6wxqgwu.DocumentReading> document(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    _idt.ByteData photo, {
    List<String>? people,
  }) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'assistant',
        method: 'document',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'assistant',
          methodName: 'document',
          parameters: _ist.testObjectToJson({'space': space, 'photo': photo, 'people': people}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_i6wxqgwu.DocumentReading>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i2terwax.RecipeReading> recipe(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    _idt.ByteData photo,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'assistant',
        method: 'recipe',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'assistant',
          methodName: 'recipe',
          parameters: _ist.testObjectToJson({'space': space, 'photo': photo}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_i2terwax.RecipeReading>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i8g2hdi6.RulesAnswer> packingRules(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    String request,
    List<_ie2ahgj4.ListedRule> rules,
    List<String> tags,
    List<_iubdfvau.RuleProposal> previous, {
    List<String>? earlier,
  }) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'assistant',
        method: 'packingRules',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'assistant',
          methodName: 'packingRules',
          parameters: _ist.testObjectToJson({
            'space': space,
            'request': request,
            'rules': rules,
            'tags': tags,
            'previous': previous,
            'earlier': earlier,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_i8g2hdi6.RulesAnswer>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _ApartmentEndpoint {
  _ApartmentEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_ijwqo5z4.ApartmentStatus> status(_ist.TestSessionBuilder sessionBuilder, _is.UuidValue space) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'apartment',
        method: 'status',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'apartment',
          methodName: 'status',
          parameters: _ist.testObjectToJson({'space': space}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_ijwqo5z4.ApartmentStatus>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_ijwqo5z4.ApartmentStatus> connect(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    int userNumber,
    String password,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'apartment',
        method: 'connect',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'apartment',
          methodName: 'connect',
          parameters: _ist.testObjectToJson({'space': space, 'userNumber': userNumber, 'password': password}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_ijwqo5z4.ApartmentStatus>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_ijwqo5z4.ApartmentStatus> setCommunity(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    int communityId,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'apartment',
        method: 'setCommunity',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'apartment',
          methodName: 'setCommunity',
          parameters: _ist.testObjectToJson({'space': space, 'communityId': communityId}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_ijwqo5z4.ApartmentStatus>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_ijwqo5z4.ApartmentStatus> syncNow(_ist.TestSessionBuilder sessionBuilder, _is.UuidValue space) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'apartment',
        method: 'syncNow',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'apartment',
          methodName: 'syncNow',
          parameters: _ist.testObjectToJson({'space': space}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_ijwqo5z4.ApartmentStatus>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_ijwqo5z4.ApartmentStatus> disconnect(_ist.TestSessionBuilder sessionBuilder, _is.UuidValue space) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'apartment',
        method: 'disconnect',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'apartment',
          methodName: 'disconnect',
          parameters: _ist.testObjectToJson({'space': space}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_ijwqo5z4.ApartmentStatus>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _AttachmentEndpoint {
  _AttachmentEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<bool> upload(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    String path,
    _idt.ByteData bytes,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'attachment',
        method: 'upload',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'attachment',
          methodName: 'upload',
          parameters: _ist.testObjectToJson({'space': space, 'path': path, 'bytes': bytes}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<bool>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<String> uploadDescription(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    String path,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'attachment',
        method: 'uploadDescription',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'attachment',
          methodName: 'uploadDescription',
          parameters: _ist.testObjectToJson({'space': space, 'path': path}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<String>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<bool> verifyUpload(_ist.TestSessionBuilder sessionBuilder, _is.UuidValue space, String path) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'attachment',
        method: 'verifyUpload',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'attachment',
          methodName: 'verifyUpload',
          parameters: _ist.testObjectToJson({'space': space, 'path': path}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<bool>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_idt.ByteData> download(_ist.TestSessionBuilder sessionBuilder, _is.UuidValue space, String path) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'attachment',
        method: 'download',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'attachment',
          methodName: 'download',
          parameters: _ist.testObjectToJson({'space': space, 'path': path}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_idt.ByteData>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<void> delete(_ist.TestSessionBuilder sessionBuilder, _is.UuidValue space, String path) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'attachment',
        method: 'delete',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'attachment',
          methodName: 'delete',
          parameters: _ist.testObjectToJson({'space': space, 'path': path}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<void>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _AccountEndpoint {
  _AccountEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<void> delete(_ist.TestSessionBuilder sessionBuilder) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'account',
        method: 'delete',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'account',
          methodName: 'delete',
          parameters: _ist.testObjectToJson({}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<void>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _GoogleIdpEndpoint {
  _GoogleIdpEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_iacs.AuthSuccess> login(
    _ist.TestSessionBuilder sessionBuilder, {
    required String idToken,
    required String? accessToken,
  }) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'googleIdp',
        method: 'login',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'googleIdp',
          methodName: 'login',
          parameters: _ist.testObjectToJson({'idToken': idToken, 'accessToken': accessToken}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_iacs.AuthSuccess>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iacs.AuthSuccess> loginWithCode(
    _ist.TestSessionBuilder sessionBuilder, {
    required String code,
    required String codeVerifier,
    required String redirectUri,
  }) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'googleIdp',
        method: 'loginWithCode',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'googleIdp',
          methodName: 'loginWithCode',
          parameters: _ist.testObjectToJson({'code': code, 'codeVerifier': codeVerifier, 'redirectUri': redirectUri}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_iacs.AuthSuccess>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<bool> hasAccount(_ist.TestSessionBuilder sessionBuilder) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'googleIdp',
        method: 'hasAccount',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'googleIdp',
          methodName: 'hasAccount',
          parameters: _ist.testObjectToJson({}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<bool>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _JwtRefreshEndpoint {
  _JwtRefreshEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_iacs.AuthSuccess> refreshAccessToken(
    _ist.TestSessionBuilder sessionBuilder, {
    String? refreshToken,
  }) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'jwtRefresh',
        method: 'refreshAccessToken',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'jwtRefresh',
          methodName: 'refreshAccessToken',
          parameters: _ist.testObjectToJson({'refreshToken': refreshToken}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_iacs.AuthSuccess>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _CookidooEndpoint {
  _CookidooEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_i5pgesex.CookidooStatus> status(_ist.TestSessionBuilder sessionBuilder, _is.UuidValue space) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'cookidoo',
        method: 'status',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'cookidoo',
          methodName: 'status',
          parameters: _ist.testObjectToJson({'space': space}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_i5pgesex.CookidooStatus>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i5pgesex.CookidooStatus> connect(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    String email,
    String password,
    String locale,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'cookidoo',
        method: 'connect',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'cookidoo',
          methodName: 'connect',
          parameters: _ist.testObjectToJson({'space': space, 'email': email, 'password': password, 'locale': locale}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_i5pgesex.CookidooStatus>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i5pgesex.CookidooStatus> disconnect(_ist.TestSessionBuilder sessionBuilder, _is.UuidValue space) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'cookidoo',
        method: 'disconnect',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'cookidoo',
          methodName: 'disconnect',
          parameters: _ist.testObjectToJson({'space': space}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_i5pgesex.CookidooStatus>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_i5pgesex.CookidooStatus> setPushAdditional(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    bool value,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'cookidoo',
        method: 'setPushAdditional',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'cookidoo',
          methodName: 'setPushAdditional',
          parameters: _ist.testObjectToJson({'space': space, 'value': value}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_i5pgesex.CookidooStatus>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_itrsy25c.CookidooList> sync(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    List<_ih3me55p.CookidooChange> changes,
    List<String> add,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'cookidoo',
        method: 'sync',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'cookidoo',
          methodName: 'sync',
          parameters: _ist.testObjectToJson({'space': space, 'changes': changes, 'add': add}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_itrsy25c.CookidooList>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _ServerVersionEndpoint {
  _ServerVersionEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<String> current(_ist.TestSessionBuilder sessionBuilder) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'serverVersion',
        method: 'current',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'serverVersion',
          methodName: 'current',
          parameters: _ist.testObjectToJson({}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<String>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _HouseholdEndpoint {
  _HouseholdEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_is.UuidValue> createSpace(_ist.TestSessionBuilder sessionBuilder) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'household',
        method: 'createSpace',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'household',
          methodName: 'createSpace',
          parameters: _ist.testObjectToJson({}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_is.UuidValue>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<String> createInvite(_ist.TestSessionBuilder sessionBuilder, _is.UuidValue spaceUuid) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'household',
        method: 'createInvite',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'household',
          methodName: 'createInvite',
          parameters: _ist.testObjectToJson({'spaceUuid': spaceUuid}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<String>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_is.UuidValue> joinWithCode(_ist.TestSessionBuilder sessionBuilder, String code) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'household',
        method: 'joinWithCode',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'household',
          methodName: 'joinWithCode',
          parameters: _ist.testObjectToJson({'code': code}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_is.UuidValue>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<void> leave(_ist.TestSessionBuilder sessionBuilder, _is.UuidValue spaceUuid) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'household',
        method: 'leave',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'household',
          methodName: 'leave',
          parameters: _ist.testObjectToJson({'spaceUuid': spaceUuid}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<void>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<void> removeMember(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue spaceUuid,
    _is.UuidValue userId,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'household',
        method: 'removeMember',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'household',
          methodName: 'removeMember',
          parameters: _ist.testObjectToJson({'spaceUuid': spaceUuid, 'userId': userId}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<void>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _InboxEndpoint {
  _InboxEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_iwbksn21.MailboxInfo> mailbox(_ist.TestSessionBuilder sessionBuilder, _is.UuidValue space) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'inbox',
        method: 'mailbox',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'inbox',
          methodName: 'mailbox',
          parameters: _ist.testObjectToJson({'space': space}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_iwbksn21.MailboxInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iwbksn21.MailboxInfo> setTrustedSenders(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    List<String> senders,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'inbox',
        method: 'setTrustedSenders',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'inbox',
          methodName: 'setTrustedSenders',
          parameters: _ist.testObjectToJson({'space': space, 'senders': senders}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_iwbksn21.MailboxInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_iwbksn21.MailboxInfo> setAlias(
    _ist.TestSessionBuilder sessionBuilder,
    _is.UuidValue space,
    String alias,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'inbox',
        method: 'setAlias',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'inbox',
          methodName: 'setAlias',
          parameters: _ist.testObjectToJson({'space': space, 'alias': alias}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_iwbksn21.MailboxInfo>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _MedicineRegistryEndpoint {
  _MedicineRegistryEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_i6pg4wr7.MedicinePack?> lookup(_ist.TestSessionBuilder sessionBuilder, String gtin) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'medicineRegistry',
        method: 'lookup',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'medicineRegistry',
          methodName: 'lookup',
          parameters: _ist.testObjectToJson({'gtin': gtin}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_i6pg4wr7.MedicinePack?>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _ExchangeRateEndpoint {
  _ExchangeRateEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_ikmscvls.ExchangeRate> midRate(
    _ist.TestSessionBuilder sessionBuilder,
    String currency,
    DateTime day,
  ) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'exchangeRate',
        method: 'midRate',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'exchangeRate',
          methodName: 'midRate',
          parameters: _ist.testObjectToJson({'currency': currency, 'day': day}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_ikmscvls.ExchangeRate>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _RecipeImportEndpoint {
  _RecipeImportEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_i1lx9zar.WebRecipe> fromUrl(_ist.TestSessionBuilder sessionBuilder, String url) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'recipeImport',
        method: 'fromUrl',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'recipeImport',
          methodName: 'fromUrl',
          parameters: _ist.testObjectToJson({'url': url}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_i1lx9zar.WebRecipe>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }

  _ida.Future<_idt.ByteData> picture(_ist.TestSessionBuilder sessionBuilder, String url) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'recipeImport',
        method: 'picture',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'recipeImport',
          methodName: 'picture',
          parameters: _ist.testObjectToJson({'url': url}),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_idt.ByteData>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}

class _WeatherEndpoint {
  _WeatherEndpoint(this._endpointDispatch, this._serializationManager);

  final _is.EndpointDispatch _endpointDispatch;

  final _is.SerializationManager _serializationManager;

  _ida.Future<_icdbikwt.TripWeather> forTrip(
    _ist.TestSessionBuilder sessionBuilder,
    String destination,
    DateTime startsOn,
    DateTime endsOn, [
    int? outdoorFrom,
    int? outdoorTo,
  ]) async {
    return _ist.callAwaitableFunctionAndHandleExceptions(() async {
      var _localUniqueSession = (sessionBuilder as _ist.InternalTestSessionBuilder).internalBuild(
        endpoint: 'weather',
        method: 'forTrip',
      );
      try {
        var _localCallContext = await _endpointDispatch.getMethodCallContext(
          createSessionCallback: (_) => _localUniqueSession,
          endpointPath: 'weather',
          methodName: 'forTrip',
          parameters: _ist.testObjectToJson({
            'destination': destination,
            'startsOn': startsOn,
            'endsOn': endsOn,
            'outdoorFrom': outdoorFrom,
            'outdoorTo': outdoorTo,
          }),
          serializationManager: _serializationManager,
        );
        var _localReturnValue = await (_localCallContext.method.call(
          _localUniqueSession,
          _localCallContext.arguments,
        ) as _ida.Future<_icdbikwt.TripWeather>);
        return _localReturnValue;
      } finally {
        await _localUniqueSession.close();
      }
    });
  }
}
