/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'dart:typed_data' as _idt;

import 'package:domownik_client/src/protocol/cookidoo/cookidoo_change.dart' as _i4769od2;
import 'package:domownik_client/src/protocol/cookidoo/cookidoo_list.dart' as _inalcu56;
import 'package:domownik_client/src/protocol/cookidoo/cookidoo_status.dart' as _imij0ha1;
import 'package:domownik_client/src/protocol/expenses/exchange_rate.dart' as _in9rh1rb;
import 'package:domownik_client/src/protocol/inbox/mailbox_info.dart' as _i7v76dgp;
import 'package:domownik_client/src/protocol/recipes/web_recipe.dart' as _iljsxrwr;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart' as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart' as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:serverpod_database/serverpod_database.dart' as _isd;
import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart' as _ipulbpi2;

import 'protocol.dart' as _il2as5qe;
import 'sync_tables.dart' as _ii3f3u05;

import 'package:domownik_client/migrations/migration_registry.dart';

/// Files of attachments in private cloud storage. Every path is `attachments/<space>/<file>`, and only members of
/// that household space may upload, download or delete it. The Attachment rows themselves sync like other records.
/// {@category Endpoint}
class EndpointAttachment extends _isc.EndpointRef {
  EndpointAttachment(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'attachment';

  /// A description for the client's FileUploader; the file goes straight to the storage.
  _ida.Future<String> uploadDescription(_isc.UuidValue space, String path) =>
      caller.callServerEndpoint<String>('attachment', 'uploadDescription', {'space': space, 'path': path});

  /// Confirms a direct upload; false when the file did not arrive.
  _ida.Future<bool> verifyUpload(_isc.UuidValue space, String path) =>
      caller.callServerEndpoint<bool>('attachment', 'verifyUpload', {'space': space, 'path': path});

  _ida.Future<_idt.ByteData> download(_isc.UuidValue space, String path) =>
      caller.callServerEndpoint<_idt.ByteData>('attachment', 'download', {'space': space, 'path': path});

  _ida.Future<void> delete(_isc.UuidValue space, String path) =>
      caller.callServerEndpoint<void>('attachment', 'delete', {'space': space, 'path': path});
}

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget on
/// the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>('emailIdp', 'startOtpLogin', {'email': email});

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>('emailIdp', 'verifyOtpLoginCode', {
    'otpLoginRequestId': otpLoginRequestId,
    'verificationCode': verificationCode,
  });

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({required String otpLoginToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>('emailIdp', 'finishOtpLogin', {'otpLoginToken': otpLoginToken});

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({required String otpLoginToken, String? password}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>('emailIdp', 'finishOtpRegistration', {
        'otpLoginToken': otpLoginToken,
        'password': password,
      });

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({required String email, required String password}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>('emailIdp', 'login', {'email': email, 'password': password});

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Always returns a account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>('emailIdp', 'startRegistration', {'email': email});

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>('emailIdp', 'verifyRegistrationCode', {
    'accountRequestId': accountRequestId,
    'verificationCode': verificationCode,
  });

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({required String registrationToken, required String password}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>('emailIdp', 'finishRegistration', {
        'registrationToken': registrationToken,
        'password': password,
      });

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>('emailIdp', 'startPasswordReset', {'email': email});

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>('emailIdp', 'verifyPasswordResetCode', {
    'passwordResetRequestId': passwordResetRequestId,
    'verificationCode': verificationCode,
  });

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({required String finishPasswordResetToken, required String newPassword}) =>
      caller.callServerEndpoint<void>('emailIdp', 'finishPasswordReset', {
        'finishPasswordResetToken': finishPasswordResetToken,
        'newPassword': newPassword,
      });

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>('emailIdp', 'hasAccount', {});
}

/// Google sign-in. Active once `googleClientSecret` is set in `config/passwords.yaml`
/// (see `GoogleIdpConfigFromPasswords` in `lib/server.dart`). Without that password the
/// endpoint exists but login fails, and the app hides the button.
/// {@category Endpoint}
class EndpointGoogleIdp extends _iaic.EndpointGoogleIdpBase {
  EndpointGoogleIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'googleIdp';

  /// Validates a Google ID token and either logs in the associated user or
  /// creates a new user account if the Google account ID is not yet known.
  ///
  /// If a new user is created an associated [UserProfile] is also created.
  @override
  _ida.Future<_iacc.AuthSuccess> login({required String idToken, required String? accessToken}) => caller
      .callServerEndpoint<_iacc.AuthSuccess>('googleIdp', 'login', {'idToken': idToken, 'accessToken': accessToken});

  /// Validates a Google authorization code from the web OAuth2 PKCE flow and
  /// either logs in the associated user or creates a new account.
  ///
  /// This is the web counterpart of [login], which accepts an ID token directly
  /// (used on native platforms via the `google_sign_in` package).
  ///
  /// If a new user is created an associated [UserProfile] is also created.
  @override
  _ida.Future<_iacc.AuthSuccess> loginWithCode({
    required String code,
    required String codeVerifier,
    required String redirectUri,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>('googleIdp', 'loginWithCode', {
    'code': code,
    'codeVerifier': codeVerifier,
    'redirectUri': redirectUri,
  });

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>('googleIdp', 'hasAccount', {});
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>('jwtRefresh', 'refreshAccessToken', {
        'refreshToken': refreshToken,
      }, authenticated: false);
}

/// The household's Cookidoo shopping list. The app keeps its own list and calls [sync] to exchange check-offs;
/// the server only holds the Cookidoo tokens (one account per household, shared by both people).
/// {@category Endpoint}
class EndpointCookidoo extends _isc.EndpointRef {
  EndpointCookidoo(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'cookidoo';

  _ida.Future<_imij0ha1.CookidooStatus> status(_isc.UuidValue space) =>
      caller.callServerEndpoint<_imij0ha1.CookidooStatus>('cookidoo', 'status', {'space': space});

  /// Signs the household in to Cookidoo. The password is passed to Vorwerk once and never stored.
  _ida.Future<_imij0ha1.CookidooStatus> connect(_isc.UuidValue space, String email, String password, String locale) =>
      caller.callServerEndpoint<_imij0ha1.CookidooStatus>('cookidoo', 'connect', {
        'space': space,
        'email': email,
        'password': password,
        'locale': locale,
      });

  _ida.Future<_imij0ha1.CookidooStatus> disconnect(_isc.UuidValue space) =>
      caller.callServerEndpoint<_imij0ha1.CookidooStatus>('cookidoo', 'disconnect', {'space': space});

  /// Whether manual items of the list also go to Cookidoo's additional items.
  _ida.Future<_imij0ha1.CookidooStatus> setPushAdditional(_isc.UuidValue space, bool value) => caller
      .callServerEndpoint<_imij0ha1.CookidooStatus>('cookidoo', 'setPushAdditional', {'space': space, 'value': value});

  /// Applies the app's check-offs ([changes]) and new additional items ([add], only when pushing is on), then
  /// returns Cookidoo's whole list for the app to merge into its own.
  _ida.Future<_inalcu56.CookidooList> sync(
    _isc.UuidValue space,
    List<_i4769od2.CookidooChange> changes,
    List<String> add,
  ) => caller.callServerEndpoint<_inalcu56.CookidooList>('cookidoo', 'sync', {
    'space': space,
    'changes': changes,
    'add': add,
  });
}

/// Household membership: the shared offline-sync space and invitations for the second person.
/// The data itself (Household, Member, everything else) is written by the clients into that space and synced.
/// {@category Endpoint}
class EndpointHousehold extends _isc.EndpointRef {
  EndpointHousehold(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'household';

  /// Creates the shared space of a new household for the signed-in user and returns its id.
  _ida.Future<_isc.UuidValue> createSpace() =>
      caller.callServerEndpoint<_isc.UuidValue>('household', 'createSpace', {});

  /// Creates an invitation code for [spaceUuid]. Only a member of the space can invite.
  _ida.Future<String> createInvite(_isc.UuidValue spaceUuid) =>
      caller.callServerEndpoint<String>('household', 'createInvite', {'spaceUuid': spaceUuid});

  /// Joins the household of [code] with read-write access and returns its space id.
  _ida.Future<_isc.UuidValue> joinWithCode(String code) =>
      caller.callServerEndpoint<_isc.UuidValue>('household', 'joinWithCode', {'code': code});
}

/// The household e-mail address and who may send to it.
/// {@category Endpoint}
class EndpointInbox extends _isc.EndpointRef {
  EndpointInbox(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'inbox';

  /// The address of [space]'s household, created on first use. `address` is null when the server has no mailbox.
  _ida.Future<_i7v76dgp.MailboxInfo> mailbox(_isc.UuidValue space) =>
      caller.callServerEndpoint<_i7v76dgp.MailboxInfo>('inbox', 'mailbox', {'space': space});

  /// Replaces the trusted senders (addresses, or `@domain` for a whole supplier).
  _ida.Future<_i7v76dgp.MailboxInfo> setTrustedSenders(_isc.UuidValue space, List<String> senders) => caller
      .callServerEndpoint<_i7v76dgp.MailboxInfo>('inbox', 'setTrustedSenders', {'space': space, 'senders': senders});
}

/// NBP mid rates (table A) for expenses in foreign currencies. The app calls this when online and falls back to
/// a rate typed by hand.
/// {@category Endpoint}
class EndpointExchangeRate extends _isc.EndpointRef {
  EndpointExchangeRate(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'exchangeRate';

  /// The mid rate of [currency] (ISO code, e.g. "EUR") on [day], or on the last NBP working day before it.
  _ida.Future<_in9rh1rb.ExchangeRate> midRate(String currency, DateTime day) =>
      caller.callServerEndpoint<_in9rh1rb.ExchangeRate>('exchangeRate', 'midRate', {'currency': currency, 'day': day});
}

/// Reads a recipe from a link shared to the app. The page is fetched by the server, so the app gets one small
/// answer instead of a whole web page, and sites that block mobile apps still work.
/// {@category Endpoint}
class EndpointRecipeImport extends _isc.EndpointRef {
  EndpointRecipeImport(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'recipeImport';

  _ida.Future<_iljsxrwr.WebRecipe> fromUrl(String url) =>
      caller.callServerEndpoint<_iljsxrwr.WebRecipe>('recipeImport', 'fromUrl', {'url': url});
}

class Modules {
  Modules(Client client) {
    serverpod_auth_idp = _iaic.Caller(client);
    offline_sync = _ipulbpi2.Caller(client);
    serverpod_auth_core = _iacc.Caller(client);
  }

  late final _iaic.Caller serverpod_auth_idp;

  late final _ipulbpi2.Caller offline_sync;

  late final _iacc.Caller serverpod_auth_core;
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(_isc.MethodCallContext, Object, StackTrace)? onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection: disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       ) {
    attachment = EndpointAttachment(this);
    emailIdp = EndpointEmailIdp(this);
    googleIdp = EndpointGoogleIdp(this);
    jwtRefresh = EndpointJwtRefresh(this);
    cookidoo = EndpointCookidoo(this);
    household = EndpointHousehold(this);
    inbox = EndpointInbox(this);
    exchangeRate = EndpointExchangeRate(this);
    recipeImport = EndpointRecipeImport(this);
    modules = Modules(this);
  }

  late final EndpointAttachment attachment;

  late final EndpointEmailIdp emailIdp;

  late final EndpointGoogleIdp googleIdp;

  late final EndpointJwtRefresh jwtRefresh;

  late final EndpointCookidoo cookidoo;

  late final EndpointHousehold household;

  late final EndpointInbox inbox;

  late final EndpointExchangeRate exchangeRate;

  late final EndpointRecipeImport recipeImport;

  late final Modules modules;

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'attachment': attachment,
    'emailIdp': emailIdp,
    'googleIdp': googleIdp,
    'jwtRefresh': jwtRefresh,
    'cookidoo': cookidoo,
    'household': household,
    'inbox': inbox,
    'exchangeRate': exchangeRate,
    'recipeImport': recipeImport,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'offline_sync': modules.offline_sync,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };

  /// Creates a new client-side database session for the given path.
  ///
  /// The [path] is the file path to the SQLite database file. Since SQLite uses
  /// WAL mode, note that `[path]-shm` and `[path]-wal` files might also exist
  /// transiently for the database while the session is open.
  ///
  /// If [runMigrations] is true, pending migrations will be applied when
  /// opening the database. Be careful when setting this to false, as it might
  /// lead to inconsistencies between the models and the database.
  ///
  /// If [isDebugMode] is true, the database integrity will be verified after
  /// the migrations are applied to provide feedback of possible issues. On a
  /// Flutter application, this should be set to [kDebugMode].
  _ida.Future<_isd.ClientDatabaseSession> createSession(
    String path, {
    bool runMigrations = true,
    bool isDebugMode = false,
  }) async {
    return await _isd.ClientDatabaseSession.open(
      path,
      _il2as5qe.Protocol(),
      clientMigrations: MigrationRegistry.migrations,
      runMigrations: runMigrations,
      isDebugMode: isDebugMode,
    );
  }

  /// Creates a new client-side database session for the given path, wrapped
  /// with the `serverpod_offline_sync` engine for the tables declared with
  /// `database: sync`. See [createSession] for the [path], [runMigrations] and
  /// [isDebugMode] parameters.
  ///
  /// The [persistentUserId] is the user all local operations belong to. When
  /// omitted, the user must be passed through the transaction.
  _ida.Future<_ipulbpi2.OfflineSyncDatabaseSession> createSyncSession(
    String path, {
    bool runMigrations = true,
    bool isDebugMode = false,
    _isc.UuidValue? persistentUserId,
  }) async {
    final session = _ipulbpi2.OfflineSyncDatabaseSession.wraps(
      await createSession(path, runMigrations: runMigrations, isDebugMode: isDebugMode),
      syncTables: _ii3f3u05.syncTables,
      persistentUserId: persistentUserId,
    );
    await session.db.initialize();
    return session;
  }
}
