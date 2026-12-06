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
import 'package:domownik_server/src/generated/cookidoo/cookidoo_change.dart' as _ih3me55p;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart' as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart' as _iais;
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart' as _izehhkf5;

import '../attachments/attachment_endpoint.dart' as _iq7hrylv;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/google_idp_endpoint.dart' as _i71axiz0;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../cookidoo/cookidoo_endpoint.dart' as _iyrocd0c;
import '../household/household_endpoint.dart' as _ibrq9pgn;
import '../inbox/inbox_endpoint.dart' as _i4we402o;
import '../web/exchange_rate_endpoint.dart' as _i6li5ckf;
import '../web/recipe_import_endpoint.dart' as _i72fao6v;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()..initializeOwnEndpoints(server);
    modules['serverpod_offline_sync'] = _izehhkf5.Endpoints()..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'attachment': _iq7hrylv.AttachmentEndpoint()..initialize(server, 'attachment', null),
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()..initialize(server, 'emailIdp', null),
      'googleIdp': _i71axiz0.GoogleIdpEndpoint()..initialize(server, 'googleIdp', null),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()..initialize(server, 'jwtRefresh', null),
      'cookidoo': _iyrocd0c.CookidooEndpoint()..initialize(server, 'cookidoo', null),
      'household': _ibrq9pgn.HouseholdEndpoint()..initialize(server, 'household', null),
      'inbox': _i4we402o.InboxEndpoint()..initialize(server, 'inbox', null),
      'exchangeRate': _i6li5ckf.ExchangeRateEndpoint()..initialize(server, 'exchangeRate', null),
      'recipeImport': _i72fao6v.RecipeImportEndpoint()..initialize(server, 'recipeImport', null),
    };
    connectors['attachment'] = _is.EndpointConnector(
      name: 'attachment',
      endpoint: endpoints['attachment']!,
      methodConnectors: {
        'uploadDescription': _is.MethodConnector(
          name: 'uploadDescription',
          params: {
            'space': _is.ParameterDescription(name: 'space', type: _is.getType<_is.UuidValue>(), nullable: false),
            'path': _is.ParameterDescription(name: 'path', type: _is.getType<String>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['attachment'] as _iq7hrylv.AttachmentEndpoint).uploadDescription(
                session,
                params['space'],
                params['path'],
              ),
        ),
        'verifyUpload': _is.MethodConnector(
          name: 'verifyUpload',
          params: {
            'space': _is.ParameterDescription(name: 'space', type: _is.getType<_is.UuidValue>(), nullable: false),
            'path': _is.ParameterDescription(name: 'path', type: _is.getType<String>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['attachment'] as _iq7hrylv.AttachmentEndpoint).verifyUpload(
                session,
                params['space'],
                params['path'],
              ),
        ),
        'download': _is.MethodConnector(
          name: 'download',
          params: {
            'space': _is.ParameterDescription(name: 'space', type: _is.getType<_is.UuidValue>(), nullable: false),
            'path': _is.ParameterDescription(name: 'path', type: _is.getType<String>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['attachment'] as _iq7hrylv.AttachmentEndpoint).download(
                session,
                params['space'],
                params['path'],
              ),
        ),
        'delete': _is.MethodConnector(
          name: 'delete',
          params: {
            'space': _is.ParameterDescription(name: 'space', type: _is.getType<_is.UuidValue>(), nullable: false),
            'path': _is.ParameterDescription(name: 'path', type: _is.getType<String>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['attachment'] as _iq7hrylv.AttachmentEndpoint).delete(
                session,
                params['space'],
                params['path'],
              ),
        ),
      },
    );
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startOtpLogin': _is.MethodConnector(
          name: 'startOtpLogin',
          params: {'email': _is.ParameterDescription(name: 'email', type: _is.getType<String>(), nullable: false)},
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).startOtpLogin(session, email: params['email']),
        ),
        'verifyOtpLoginCode': _is.MethodConnector(
          name: 'verifyOtpLoginCode',
          params: {
            'otpLoginRequestId': _is.ParameterDescription(
              name: 'otpLoginRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).verifyOtpLoginCode(
                session,
                otpLoginRequestId: params['otpLoginRequestId'],
                verificationCode: params['verificationCode'],
              ),
        ),
        'finishOtpLogin': _is.MethodConnector(
          name: 'finishOtpLogin',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).finishOtpLogin(
                session,
                otpLoginToken: params['otpLoginToken'],
              ),
        ),
        'finishOtpRegistration': _is.MethodConnector(
          name: 'finishOtpRegistration',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(name: 'password', type: _is.getType<String?>(), nullable: true),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).finishOtpRegistration(
                session,
                otpLoginToken: params['otpLoginToken'],
                password: params['password'],
              ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(name: 'email', type: _is.getType<String>(), nullable: false),
            'password': _is.ParameterDescription(name: 'password', type: _is.getType<String>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                session,
                email: params['email'],
                password: params['password'],
              ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {'email': _is.ParameterDescription(name: 'email', type: _is.getType<String>(), nullable: false)},
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).startRegistration(session, email: params['email']),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).verifyRegistrationCode(
                session,
                accountRequestId: params['accountRequestId'],
                verificationCode: params['verificationCode'],
              ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(name: 'password', type: _is.getType<String>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).finishRegistration(
                session,
                registrationToken: params['registrationToken'],
                password: params['password'],
              ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {'email': _is.ParameterDescription(name: 'email', type: _is.getType<String>(), nullable: false)},
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).startPasswordReset(session, email: params['email']),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).verifyPasswordResetCode(
                session,
                passwordResetRequestId: params['passwordResetRequestId'],
                verificationCode: params['verificationCode'],
              ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(name: 'newPassword', type: _is.getType<String>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).finishPasswordReset(
                session,
                finishPasswordResetToken: params['finishPasswordResetToken'],
                newPassword: params['newPassword'],
              ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).hasAccount(session),
        ),
      },
    );
    connectors['googleIdp'] = _is.EndpointConnector(
      name: 'googleIdp',
      endpoint: endpoints['googleIdp']!,
      methodConnectors: {
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'idToken': _is.ParameterDescription(name: 'idToken', type: _is.getType<String>(), nullable: false),
            'accessToken': _is.ParameterDescription(name: 'accessToken', type: _is.getType<String?>(), nullable: true),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['googleIdp'] as _i71axiz0.GoogleIdpEndpoint).login(
                session,
                idToken: params['idToken'],
                accessToken: params['accessToken'],
              ),
        ),
        'loginWithCode': _is.MethodConnector(
          name: 'loginWithCode',
          params: {
            'code': _is.ParameterDescription(name: 'code', type: _is.getType<String>(), nullable: false),
            'codeVerifier': _is.ParameterDescription(
              name: 'codeVerifier',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'redirectUri': _is.ParameterDescription(name: 'redirectUri', type: _is.getType<String>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['googleIdp'] as _i71axiz0.GoogleIdpEndpoint).loginWithCode(
                session,
                code: params['code'],
                codeVerifier: params['codeVerifier'],
                redirectUri: params['redirectUri'],
              ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['googleIdp'] as _i71axiz0.GoogleIdpEndpoint).hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint).refreshAccessToken(
                session,
                refreshToken: params['refreshToken'],
              ),
        ),
      },
    );
    connectors['cookidoo'] = _is.EndpointConnector(
      name: 'cookidoo',
      endpoint: endpoints['cookidoo']!,
      methodConnectors: {
        'status': _is.MethodConnector(
          name: 'status',
          params: {
            'space': _is.ParameterDescription(name: 'space', type: _is.getType<_is.UuidValue>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['cookidoo'] as _iyrocd0c.CookidooEndpoint).status(session, params['space']),
        ),
        'connect': _is.MethodConnector(
          name: 'connect',
          params: {
            'space': _is.ParameterDescription(name: 'space', type: _is.getType<_is.UuidValue>(), nullable: false),
            'email': _is.ParameterDescription(name: 'email', type: _is.getType<String>(), nullable: false),
            'password': _is.ParameterDescription(name: 'password', type: _is.getType<String>(), nullable: false),
            'locale': _is.ParameterDescription(name: 'locale', type: _is.getType<String>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['cookidoo'] as _iyrocd0c.CookidooEndpoint).connect(
                session,
                params['space'],
                params['email'],
                params['password'],
                params['locale'],
              ),
        ),
        'disconnect': _is.MethodConnector(
          name: 'disconnect',
          params: {
            'space': _is.ParameterDescription(name: 'space', type: _is.getType<_is.UuidValue>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['cookidoo'] as _iyrocd0c.CookidooEndpoint).disconnect(session, params['space']),
        ),
        'setPushAdditional': _is.MethodConnector(
          name: 'setPushAdditional',
          params: {
            'space': _is.ParameterDescription(name: 'space', type: _is.getType<_is.UuidValue>(), nullable: false),
            'value': _is.ParameterDescription(name: 'value', type: _is.getType<bool>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['cookidoo'] as _iyrocd0c.CookidooEndpoint).setPushAdditional(
                session,
                params['space'],
                params['value'],
              ),
        ),
        'sync': _is.MethodConnector(
          name: 'sync',
          params: {
            'space': _is.ParameterDescription(name: 'space', type: _is.getType<_is.UuidValue>(), nullable: false),
            'changes': _is.ParameterDescription(
              name: 'changes',
              type: _is.getType<List<_ih3me55p.CookidooChange>>(),
              nullable: false,
            ),
            'add': _is.ParameterDescription(name: 'add', type: _is.getType<List<String>>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['cookidoo'] as _iyrocd0c.CookidooEndpoint).sync(
                session,
                params['space'],
                params['changes'],
                params['add'],
              ),
        ),
      },
    );
    connectors['household'] = _is.EndpointConnector(
      name: 'household',
      endpoint: endpoints['household']!,
      methodConnectors: {
        'createSpace': _is.MethodConnector(
          name: 'createSpace',
          params: {},
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['household'] as _ibrq9pgn.HouseholdEndpoint).createSpace(session),
        ),
        'createInvite': _is.MethodConnector(
          name: 'createInvite',
          params: {
            'spaceUuid': _is.ParameterDescription(
              name: 'spaceUuid',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['household'] as _ibrq9pgn.HouseholdEndpoint).createInvite(session, params['spaceUuid']),
        ),
        'joinWithCode': _is.MethodConnector(
          name: 'joinWithCode',
          params: {'code': _is.ParameterDescription(name: 'code', type: _is.getType<String>(), nullable: false)},
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['household'] as _ibrq9pgn.HouseholdEndpoint).joinWithCode(session, params['code']),
        ),
      },
    );
    connectors['inbox'] = _is.EndpointConnector(
      name: 'inbox',
      endpoint: endpoints['inbox']!,
      methodConnectors: {
        'mailbox': _is.MethodConnector(
          name: 'mailbox',
          params: {
            'space': _is.ParameterDescription(name: 'space', type: _is.getType<_is.UuidValue>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['inbox'] as _i4we402o.InboxEndpoint).mailbox(session, params['space']),
        ),
        'setTrustedSenders': _is.MethodConnector(
          name: 'setTrustedSenders',
          params: {
            'space': _is.ParameterDescription(name: 'space', type: _is.getType<_is.UuidValue>(), nullable: false),
            'senders': _is.ParameterDescription(name: 'senders', type: _is.getType<List<String>>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['inbox'] as _i4we402o.InboxEndpoint).setTrustedSenders(
                session,
                params['space'],
                params['senders'],
              ),
        ),
      },
    );
    connectors['exchangeRate'] = _is.EndpointConnector(
      name: 'exchangeRate',
      endpoint: endpoints['exchangeRate']!,
      methodConnectors: {
        'midRate': _is.MethodConnector(
          name: 'midRate',
          params: {
            'currency': _is.ParameterDescription(name: 'currency', type: _is.getType<String>(), nullable: false),
            'day': _is.ParameterDescription(name: 'day', type: _is.getType<DateTime>(), nullable: false),
          },
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['exchangeRate'] as _i6li5ckf.ExchangeRateEndpoint).midRate(
                session,
                params['currency'],
                params['day'],
              ),
        ),
      },
    );
    connectors['recipeImport'] = _is.EndpointConnector(
      name: 'recipeImport',
      endpoint: endpoints['recipeImport']!,
      methodConnectors: {
        'fromUrl': _is.MethodConnector(
          name: 'fromUrl',
          params: {'url': _is.ParameterDescription(name: 'url', type: _is.getType<String>(), nullable: false)},
          call: (_is.Session session, Map<String, dynamic> params) async =>
              (endpoints['recipeImport'] as _i72fao6v.RecipeImportEndpoint).fromUrl(session, params['url']),
        ),
      },
    );
  }
}
