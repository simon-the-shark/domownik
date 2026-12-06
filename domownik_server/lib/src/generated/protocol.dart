/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:domownik_server/src/generated/cookidoo/cookidoo_change.dart' as _ih3me55p;
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart' as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart' as _iais;
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart' as _izehhkf5;

import 'attachments/attachment.dart' as _i6chhhjj;
import 'attachments/attachment_error.dart' as _izre5apx;
import 'attachments/attachment_exception.dart' as _idrottvc;
import 'attachments/attachment_owner.dart' as _inz2n1cr;
import 'calendar/calendar_event.dart' as _i2b1t099;
import 'cookidoo/cookidoo_account.dart' as _io8j7ttv;
import 'cookidoo/cookidoo_change.dart' as _ilw8p7ez;
import 'cookidoo/cookidoo_error.dart' as _io40prs5;
import 'cookidoo/cookidoo_exception.dart' as _izvfnnjc;
import 'cookidoo/cookidoo_item.dart' as _ip28bxps;
import 'cookidoo/cookidoo_list.dart' as _io0xuha5;
import 'cookidoo/cookidoo_status.dart' as _i8rgfcdz;
import 'deadlines/deadline.dart' as _ii30g6w8;
import 'deadlines/deadline_reminder.dart' as _ilh1w1zz;
import 'deadlines/deadline_repeat.dart' as _ir4jx1b9;
import 'deadlines/deadline_type.dart' as _isinkn0g;
import 'expenses/category_ratio.dart' as _icm7vm9l;
import 'expenses/exchange_rate.dart' as _iz7omm1t;
import 'expenses/expense.dart' as _irrz92md;
import 'expenses/expense_category.dart' as _i8meinv7;
import 'expenses/expense_item.dart' as _in1mu8ek;
import 'expenses/recurring_charge.dart' as _ihw4cj81;
import 'expenses/split_kind.dart' as _i0a88o6h;
import 'expenses/split_scheme.dart' as _i2wvzd05;
import 'household/household.dart' as _i6mgtzds;
import 'household/household_error.dart' as _imkc3jn4;
import 'household/household_exception.dart' as _iz8cudb7;
import 'household/household_invite.dart' as _izhucrj6;
import 'household/member.dart' as _iz8ynt8q;
import 'household/member_slot.dart' as _ildvlu02;
import 'inbox/household_mailbox.dart' as _ihd0dri9;
import 'inbox/inbox_document.dart' as _ii55y2j3;
import 'inbox/inbox_kind.dart' as _iolp1f53;
import 'inbox/inbox_status.dart' as _iojfyta7;
import 'inbox/mailbox_info.dart' as _ixqqth5j;
import 'medicine/medicine.dart' as _ic8z97i1;
import 'medicine/medicine_kind.dart' as _i2pzyydp;
import 'medicine/medicine_purchase.dart' as _iep200ya;
import 'medicine/medicine_usage.dart' as _iojwrr05;
import 'recipes/cook_log.dart' as _itfe53dt;
import 'recipes/ingredient.dart' as _ij1ssjuv;
import 'recipes/recipe.dart' as _ihz7f6c5;
import 'recipes/recipe_step.dart' as _i24txk3r;
import 'recipes/web_recipe.dart' as _iwfz9c6x;
import 'settlement/settlement.dart' as _ivsxxgzd;
import 'settlement/settlement_approval.dart' as _i0cd9edg;
import 'shopping/shop_section.dart' as _izlynfb9;
import 'shopping/shopping_item.dart' as _iiy01kib;
import 'shopping/shopping_source.dart' as _irxw9st4;
import 'shopping/store.dart' as _icm155bx;
import 'tasks/task.dart' as _i253is06;
import 'tasks/task_repeat.dart' as _ilhtm3dj;
import 'tasks/task_suggestion.dart' as _iijxx8im;
import 'tasks/task_suggestion_kind.dart' as _ikjws6zu;
import 'web/web_fetch_error.dart' as _ivx22aim;
import 'web/web_fetch_exception.dart' as _ilx714bb;
export 'attachments/attachment.dart';
export 'attachments/attachment_error.dart';
export 'attachments/attachment_exception.dart';
export 'attachments/attachment_owner.dart';
export 'calendar/calendar_event.dart';
export 'cookidoo/cookidoo_account.dart';
export 'cookidoo/cookidoo_change.dart';
export 'cookidoo/cookidoo_error.dart';
export 'cookidoo/cookidoo_exception.dart';
export 'cookidoo/cookidoo_item.dart';
export 'cookidoo/cookidoo_list.dart';
export 'cookidoo/cookidoo_status.dart';
export 'deadlines/deadline.dart';
export 'deadlines/deadline_reminder.dart';
export 'deadlines/deadline_repeat.dart';
export 'deadlines/deadline_type.dart';
export 'expenses/category_ratio.dart';
export 'expenses/exchange_rate.dart';
export 'expenses/expense.dart';
export 'expenses/expense_category.dart';
export 'expenses/expense_item.dart';
export 'expenses/recurring_charge.dart';
export 'expenses/split_kind.dart';
export 'expenses/split_scheme.dart';
export 'household/household.dart';
export 'household/household_error.dart';
export 'household/household_exception.dart';
export 'household/household_invite.dart';
export 'household/member.dart';
export 'household/member_slot.dart';
export 'inbox/household_mailbox.dart';
export 'inbox/inbox_document.dart';
export 'inbox/inbox_kind.dart';
export 'inbox/inbox_status.dart';
export 'inbox/mailbox_info.dart';
export 'medicine/medicine.dart';
export 'medicine/medicine_kind.dart';
export 'medicine/medicine_purchase.dart';
export 'medicine/medicine_usage.dart';
export 'recipes/cook_log.dart';
export 'recipes/ingredient.dart';
export 'recipes/recipe.dart';
export 'recipes/recipe_step.dart';
export 'recipes/web_recipe.dart';
export 'settlement/settlement.dart';
export 'settlement/settlement_approval.dart';
export 'shopping/shop_section.dart';
export 'shopping/shopping_item.dart';
export 'shopping/shopping_source.dart';
export 'shopping/store.dart';
export 'tasks/task.dart';
export 'tasks/task_repeat.dart';
export 'tasks/task_suggestion.dart';
export 'tasks/task_suggestion_kind.dart';
export 'web/web_fetch_error.dart';
export 'web/web_fetch_exception.dart';
export 'sync_tables.dart';

class Protocol extends _is.DatabaseSerializationManager implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata => _is.ProtocolDeserialization.cached(
    this,
    types: const [
      _is.getType<_i6chhhjj.Attachment>,
      _is.getType<_izre5apx.AttachmentError>,
      _is.getType<_idrottvc.AttachmentException>,
      _is.getType<_inz2n1cr.AttachmentOwner>,
      _is.getType<_i2b1t099.CalendarEvent>,
      _is.getType<_io8j7ttv.CookidooAccount>,
      _is.getType<_ilw8p7ez.CookidooChange>,
      _is.getType<_io40prs5.CookidooError>,
      _is.getType<_izvfnnjc.CookidooException>,
      _is.getType<_ip28bxps.CookidooItem>,
      _is.getType<_io0xuha5.CookidooList>,
      _is.getType<_i8rgfcdz.CookidooStatus>,
      _is.getType<_ii30g6w8.Deadline>,
      _is.getType<_ilh1w1zz.DeadlineReminder>,
      _is.getType<_ir4jx1b9.DeadlineRepeat>,
      _is.getType<_isinkn0g.DeadlineType>,
      _is.getType<_icm7vm9l.CategoryRatio>,
      _is.getType<_iz7omm1t.ExchangeRate>,
      _is.getType<_irrz92md.Expense>,
      _is.getType<_i8meinv7.ExpenseCategory>,
      _is.getType<_in1mu8ek.ExpenseItem>,
      _is.getType<_ihw4cj81.RecurringCharge>,
      _is.getType<_i0a88o6h.SplitKind>,
      _is.getType<_i2wvzd05.SplitScheme>,
      _is.getType<_i6mgtzds.Household>,
      _is.getType<_imkc3jn4.HouseholdError>,
      _is.getType<_iz8cudb7.HouseholdException>,
      _is.getType<_izhucrj6.HouseholdInvite>,
      _is.getType<_iz8ynt8q.Member>,
      _is.getType<_ildvlu02.MemberSlot>,
      _is.getType<_ihd0dri9.HouseholdMailbox>,
      _is.getType<_ii55y2j3.InboxDocument>,
      _is.getType<_iolp1f53.InboxKind>,
      _is.getType<_iojfyta7.InboxStatus>,
      _is.getType<_ixqqth5j.MailboxInfo>,
      _is.getType<_ic8z97i1.Medicine>,
      _is.getType<_i2pzyydp.MedicineKind>,
      _is.getType<_iep200ya.MedicinePurchase>,
      _is.getType<_iojwrr05.MedicineUsage>,
      _is.getType<_itfe53dt.CookLog>,
      _is.getType<_ij1ssjuv.Ingredient>,
      _is.getType<_ihz7f6c5.Recipe>,
      _is.getType<_i24txk3r.RecipeStep>,
      _is.getType<_iwfz9c6x.WebRecipe>,
      _is.getType<_ivsxxgzd.Settlement>,
      _is.getType<_i0cd9edg.SettlementApproval>,
      _is.getType<_izlynfb9.ShopSection>,
      _is.getType<_iiy01kib.ShoppingItem>,
      _is.getType<_irxw9st4.ShoppingSource>,
      _is.getType<_icm155bx.Store>,
      _is.getType<_i253is06.Task>,
      _is.getType<_ilhtm3dj.TaskRepeat>,
      _is.getType<_iijxx8im.TaskSuggestion>,
      _is.getType<_ikjws6zu.TaskSuggestionKind>,
      _is.getType<_ivx22aim.WebFetchError>,
      _is.getType<_ilx714bb.WebFetchException>,
      _is.getType<_i6chhhjj.Attachment?>,
      _is.getType<_izre5apx.AttachmentError?>,
      _is.getType<_idrottvc.AttachmentException?>,
      _is.getType<_inz2n1cr.AttachmentOwner?>,
      _is.getType<_i2b1t099.CalendarEvent?>,
      _is.getType<_io8j7ttv.CookidooAccount?>,
      _is.getType<_ilw8p7ez.CookidooChange?>,
      _is.getType<_io40prs5.CookidooError?>,
      _is.getType<_izvfnnjc.CookidooException?>,
      _is.getType<_ip28bxps.CookidooItem?>,
      _is.getType<_io0xuha5.CookidooList?>,
      _is.getType<_i8rgfcdz.CookidooStatus?>,
      _is.getType<_ii30g6w8.Deadline?>,
      _is.getType<_ilh1w1zz.DeadlineReminder?>,
      _is.getType<_ir4jx1b9.DeadlineRepeat?>,
      _is.getType<_isinkn0g.DeadlineType?>,
      _is.getType<_icm7vm9l.CategoryRatio?>,
      _is.getType<_iz7omm1t.ExchangeRate?>,
      _is.getType<_irrz92md.Expense?>,
      _is.getType<_i8meinv7.ExpenseCategory?>,
      _is.getType<_in1mu8ek.ExpenseItem?>,
      _is.getType<_ihw4cj81.RecurringCharge?>,
      _is.getType<_i0a88o6h.SplitKind?>,
      _is.getType<_i2wvzd05.SplitScheme?>,
      _is.getType<_i6mgtzds.Household?>,
      _is.getType<_imkc3jn4.HouseholdError?>,
      _is.getType<_iz8cudb7.HouseholdException?>,
      _is.getType<_izhucrj6.HouseholdInvite?>,
      _is.getType<_iz8ynt8q.Member?>,
      _is.getType<_ildvlu02.MemberSlot?>,
      _is.getType<_ihd0dri9.HouseholdMailbox?>,
      _is.getType<_ii55y2j3.InboxDocument?>,
      _is.getType<_iolp1f53.InboxKind?>,
      _is.getType<_iojfyta7.InboxStatus?>,
      _is.getType<_ixqqth5j.MailboxInfo?>,
      _is.getType<_ic8z97i1.Medicine?>,
      _is.getType<_i2pzyydp.MedicineKind?>,
      _is.getType<_iep200ya.MedicinePurchase?>,
      _is.getType<_iojwrr05.MedicineUsage?>,
      _is.getType<_itfe53dt.CookLog?>,
      _is.getType<_ij1ssjuv.Ingredient?>,
      _is.getType<_ihz7f6c5.Recipe?>,
      _is.getType<_i24txk3r.RecipeStep?>,
      _is.getType<_iwfz9c6x.WebRecipe?>,
      _is.getType<_ivsxxgzd.Settlement?>,
      _is.getType<_i0cd9edg.SettlementApproval?>,
      _is.getType<_izlynfb9.ShopSection?>,
      _is.getType<_iiy01kib.ShoppingItem?>,
      _is.getType<_irxw9st4.ShoppingSource?>,
      _is.getType<_icm155bx.Store?>,
      _is.getType<_i253is06.Task?>,
      _is.getType<_ilhtm3dj.TaskRepeat?>,
      _is.getType<_iijxx8im.TaskSuggestion?>,
      _is.getType<_ikjws6zu.TaskSuggestionKind?>,
      _is.getType<_ivx22aim.WebFetchError?>,
      _is.getType<_ilx714bb.WebFetchException?>,
      _is.getType<List<_ip28bxps.CookidooItem>>,
      _is.getType<List<String>>,
      _is.getType<List<_ih3me55p.CookidooChange>>,
      _is.getType<List<String>>,
    ],
    modules: const [_iais.Protocol.new, _izehhkf5.Protocol.new, _iacs.Protocol.new, _isp.Protocol.new],
    classNames: const [
      'Attachment',
      'AttachmentError',
      'AttachmentException',
      'AttachmentOwner',
      'CalendarEvent',
      'CookidooAccount',
      'CookidooChange',
      'CookidooError',
      'CookidooException',
      'CookidooItem',
      'CookidooList',
      'CookidooStatus',
      'Deadline',
      'DeadlineReminder',
      'DeadlineRepeat',
      'DeadlineType',
      'CategoryRatio',
      'ExchangeRate',
      'Expense',
      'ExpenseCategory',
      'ExpenseItem',
      'RecurringCharge',
      'SplitKind',
      'SplitScheme',
      'Household',
      'HouseholdError',
      'HouseholdException',
      'HouseholdInvite',
      'Member',
      'MemberSlot',
      'HouseholdMailbox',
      'InboxDocument',
      'InboxKind',
      'InboxStatus',
      'MailboxInfo',
      'Medicine',
      'MedicineKind',
      'MedicinePurchase',
      'MedicineUsage',
      'CookLog',
      'Ingredient',
      'Recipe',
      'RecipeStep',
      'WebRecipe',
      'Settlement',
      'SettlementApproval',
      'ShopSection',
      'ShoppingItem',
      'ShoppingSource',
      'Store',
      'Task',
      'TaskRepeat',
      'TaskSuggestion',
      'TaskSuggestionKind',
      'WebFetchError',
      'WebFetchException',
    ],
  );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._izehhkf5.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'attachment',
      dartName: 'Attachment',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'ownerKind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:AttachmentOwner',
        ),
        _isp.ColumnDefinition(
          name: 'ownerId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'storagePath',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'fileName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'mimeType',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'sizeBytes',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'uploadedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'attachment_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'attachment_owner_idx',
          tableSpace: null,
          elements: [_isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'ownerId')],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'calendar_event',
      dartName: 'CalendarEvent',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'title', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'startsAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'endsAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(name: 'allDay', columnType: _isp.ColumnType.boolean, isNullable: false, dartType: 'bool'),
        _isp.ColumnDefinition(name: 'place', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(name: 'notes', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(
          name: 'memberId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'googleEventId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'googleCalendarId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'recurrence',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'recurringEventId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'originalStartsAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'cancelled',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'busyOnly',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'googleSyncedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'deletedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'conflictNote',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'calendar_event_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'calendar_event_google_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'googleEventId'),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'category_ratio',
      dartName: 'CategoryRatio',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ExpenseCategory',
        ),
        _isp.ColumnDefinition(name: 'ratioA', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'category_ratio_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'cook_log',
      dartName: 'CookLog',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'recipeId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'cookedOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'cookedBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(name: 'rating', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'cook_log_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'cook_log_recipe_idx',
          tableSpace: null,
          elements: [_isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'recipeId')],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'cookidoo_account',
      dartName: 'CookidooAccount',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'spaceUuid',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(name: 'email', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(name: 'locale', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'accessToken',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'refreshToken',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'expiresAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'pushAdditional',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'false',
        ),
        _isp.ColumnDefinition(
          name: 'lastError',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'cookidoo_account_space_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'spaceUuid'),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'deadline',
      dartName: 'Deadline',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'title', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:DeadlineType',
        ),
        _isp.ColumnDefinition(
          name: 'dueOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'memberId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'repeat',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:DeadlineRepeat',
        ),
        _isp.ColumnDefinition(name: 'notes', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(
          name: 'doneAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'googleEventId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'googleSyncedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'deletedInGoogleAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'deadline_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'deadline_reminder',
      dartName: 'DeadlineReminder',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:DeadlineType',
        ),
        _isp.ColumnDefinition(
          name: 'daysBefore',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'deadline_reminder_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'expense',
      dartName: 'Expense',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'title', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(name: 'store', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(name: 'amount', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(
          name: 'originalAmount',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'currency',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ExpenseCategory',
        ),
        _isp.ColumnDefinition(
          name: 'spentOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'payerId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'split',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:SplitKind',
        ),
        _isp.ColumnDefinition(name: 'shareA', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(name: 'shareB', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(name: 'notes', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(
          name: 'recurringChargeId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'createdBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'expense_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'expense_spent_on_idx',
          tableSpace: null,
          elements: [_isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'spentOn')],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'expense_item',
      dartName: 'ExpenseItem',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'expenseId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(name: 'name', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(name: 'amount', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(name: 'discount', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(
          name: 'split',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:SplitKind',
        ),
        _isp.ColumnDefinition(name: 'shareA', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(name: 'shareB', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(name: 'position', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'expense_item_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'expense_item_expense_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'expenseId'),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'household',
      dartName: 'Household',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'name', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'spaceUuid',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'ratioA',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '5000',
        ),
        _isp.ColumnDefinition(
          name: 'googleCalendarId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'household_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'household_invite',
      dartName: 'HouseholdInvite',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(name: 'code', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'spaceUuid',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'createdBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'expiresAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'usedBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'household_invite_code_idx',
          tableSpace: null,
          elements: [_isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'code')],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'household_mailbox',
      dartName: 'HouseholdMailbox',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'spaceUuid',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(name: 'code', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'ownerUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'trustedSenders',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'household_mailbox_space_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'spaceUuid'),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'household_mailbox_code_idx',
          tableSpace: null,
          elements: [_isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'code')],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'inbox_document',
      dartName: 'InboxDocument',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:InboxKind',
        ),
        _isp.ColumnDefinition(
          name: 'status',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:InboxStatus',
        ),
        _isp.ColumnDefinition(name: 'sender', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(name: 'subject', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'receivedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'bodyText',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(name: 'title', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(name: 'amount', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'currency',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'dueOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'issuedOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:ExpenseCategory?',
        ),
        _isp.ColumnDefinition(
          name: 'deadlineType',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:DeadlineType?',
        ),
        _isp.ColumnDefinition(
          name: 'savedId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'messageId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'inbox_document_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'inbox_document_received_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'receivedAt'),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'ingredient',
      dartName: 'Ingredient',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'recipeId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(name: 'name', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(name: 'unit', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(name: 'section', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(name: 'position', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'ingredient_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'ingredient_recipe_idx',
          tableSpace: null,
          elements: [_isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'recipeId')],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'medicine',
      dartName: 'Medicine',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'name', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:MedicineKind',
        ),
        _isp.ColumnDefinition(
          name: 'substance',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'strength',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'expiresOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'location',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'memberId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(name: 'notes', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(
          name: 'prescriptionExpiresOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'nextPurchaseOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'earliestPurchaseOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(name: 'stock', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'wearDays', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'inUseSince',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'medicine_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'medicine_purchase',
      dartName: 'MedicinePurchase',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'medicineId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'purchasedOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'coverageDays',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(name: 'units', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'purchasedBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'medicine_purchase_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'medicine_purchase_medicine_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'medicineId'),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'medicine_usage',
      dartName: 'MedicineUsage',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'medicineId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'usedOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'usedBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'medicine_usage_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'medicine_usage_medicine_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'medicineId'),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'member',
      dartName: 'Member',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(name: 'name', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'slot',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:MemberSlot',
        ),
        _isp.ColumnDefinition(
          name: 'joinedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'googleEmail',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'member_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'member_user_idx',
          tableSpace: null,
          elements: [_isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'userId')],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'recipe',
      dartName: 'Recipe',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'title', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(name: 'servings', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(
          name: 'totalMinutes',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(name: 'source', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(
          name: 'sourceUrl',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(name: 'tags', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(name: 'notes', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(
          name: 'favorite',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'recipe_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'recipe_step',
      dartName: 'RecipeStep',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'recipeId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(name: 'text', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(name: 'position', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'recipe_step_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'recipe_step_recipe_idx',
          tableSpace: null,
          elements: [_isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'recipeId')],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'recurring_charge',
      dartName: 'RecurringCharge',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'title', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(name: 'amount', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(
          name: 'dayOfMonth',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ExpenseCategory',
        ),
        _isp.ColumnDefinition(
          name: 'payerId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'split',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:SplitKind',
        ),
        _isp.ColumnDefinition(
          name: 'customRatioA',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'variable',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(name: 'active', columnType: _isp.ColumnType.boolean, isNullable: false, dartType: 'bool'),
        _isp.ColumnDefinition(
          name: 'lastCreatedMonth',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'recurring_charge_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'settlement',
      dartName: 'Settlement',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'month', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(name: 'balanceA', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(name: 'ratioA', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(
          name: 'closedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'transferredAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'correctionA',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'settlement_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'settlement_approval',
      dartName: 'SettlementApproval',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'month', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'memberId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(name: 'balanceA', columnType: _isp.ColumnType.bigint, isNullable: false, dartType: 'int'),
        _isp.ColumnDefinition(
          name: 'approvedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'settlement_approval_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'settlement_approval_month_idx',
          tableSpace: null,
          elements: [_isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'month')],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'shopping_item',
      dartName: 'ShoppingItem',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'name', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _isp.ColumnDefinition(name: 'unit', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(
          name: 'section',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ShopSection',
        ),
        _isp.ColumnDefinition(
          name: 'source',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ShoppingSource',
        ),
        _isp.ColumnDefinition(
          name: 'sourceLabel',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'addedBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'checkedBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'checkedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'cookidooId',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'shopping_item_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'split_scheme',
      dartName: 'SplitScheme',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'name', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(name: 'store', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(
          name: 'split',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:SplitKind',
        ),
        _isp.ColumnDefinition(
          name: 'customRatioA',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:ExpenseCategory?',
        ),
        _isp.ColumnDefinition(
          name: 'itemRules',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'split_scheme_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'store',
      dartName: 'Store',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'name', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(
          name: 'sectionOrder',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'store_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'task',
      dartName: 'Task',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(name: 'title', columnType: _isp.ColumnType.text, isNullable: false, dartType: 'String'),
        _isp.ColumnDefinition(name: 'notes', columnType: _isp.ColumnType.text, isNullable: true, dartType: 'String?'),
        _isp.ColumnDefinition(
          name: 'ownerId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'dueOn',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'repeat',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:TaskRepeat',
        ),
        _isp.ColumnDefinition(
          name: 'createdBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'doneAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'doneBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'task_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'task_suggestion',
      dartName: 'TaskSuggestion',
      schema: 'public',
      module: 'domownik',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue?',
          columnDefault: 'random_v7',
        ),
        _isp.ColumnDefinition(name: 'spaceId', columnType: _isp.ColumnType.bigint, isNullable: true, dartType: 'int?'),
        _isp.ColumnDefinition(
          name: 'taskId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:TaskSuggestionKind',
        ),
        _isp.ColumnDefinition(
          name: 'requestedBy',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'resolvedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'accepted',
          columnType: _isp.ColumnType.boolean,
          isNullable: true,
          dartType: 'bool?',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'task_suggestion_fk_0',
          columns: ['spaceId'],
          referenceTable: 'offline_sync_spaces',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'task_suggestion_task_idx',
          tableSpace: null,
          elements: [_isp.IndexElementDefinition(type: _isp.IndexElementDefinitionType.column, definition: 'taskId')],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) => _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(dynamic data, [Type? t]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({'className': dataClassName, 'data': data});
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i6chhhjj.Attachment) {
      return _i6chhhjj.Attachment.fromJson(data) as T;
    }
    if (t == _izre5apx.AttachmentError) {
      return _izre5apx.AttachmentError.fromJson(data) as T;
    }
    if (t == _idrottvc.AttachmentException) {
      return _idrottvc.AttachmentException.fromJson(data) as T;
    }
    if (t == _inz2n1cr.AttachmentOwner) {
      return _inz2n1cr.AttachmentOwner.fromJson(data) as T;
    }
    if (t == _i2b1t099.CalendarEvent) {
      return _i2b1t099.CalendarEvent.fromJson(data) as T;
    }
    if (t == _io8j7ttv.CookidooAccount) {
      return _io8j7ttv.CookidooAccount.fromJson(data) as T;
    }
    if (t == _ilw8p7ez.CookidooChange) {
      return _ilw8p7ez.CookidooChange.fromJson(data) as T;
    }
    if (t == _io40prs5.CookidooError) {
      return _io40prs5.CookidooError.fromJson(data) as T;
    }
    if (t == _izvfnnjc.CookidooException) {
      return _izvfnnjc.CookidooException.fromJson(data) as T;
    }
    if (t == _ip28bxps.CookidooItem) {
      return _ip28bxps.CookidooItem.fromJson(data) as T;
    }
    if (t == _io0xuha5.CookidooList) {
      return _io0xuha5.CookidooList.fromJson(data) as T;
    }
    if (t == _i8rgfcdz.CookidooStatus) {
      return _i8rgfcdz.CookidooStatus.fromJson(data) as T;
    }
    if (t == _ii30g6w8.Deadline) {
      return _ii30g6w8.Deadline.fromJson(data) as T;
    }
    if (t == _ilh1w1zz.DeadlineReminder) {
      return _ilh1w1zz.DeadlineReminder.fromJson(data) as T;
    }
    if (t == _ir4jx1b9.DeadlineRepeat) {
      return _ir4jx1b9.DeadlineRepeat.fromJson(data) as T;
    }
    if (t == _isinkn0g.DeadlineType) {
      return _isinkn0g.DeadlineType.fromJson(data) as T;
    }
    if (t == _icm7vm9l.CategoryRatio) {
      return _icm7vm9l.CategoryRatio.fromJson(data) as T;
    }
    if (t == _iz7omm1t.ExchangeRate) {
      return _iz7omm1t.ExchangeRate.fromJson(data) as T;
    }
    if (t == _irrz92md.Expense) {
      return _irrz92md.Expense.fromJson(data) as T;
    }
    if (t == _i8meinv7.ExpenseCategory) {
      return _i8meinv7.ExpenseCategory.fromJson(data) as T;
    }
    if (t == _in1mu8ek.ExpenseItem) {
      return _in1mu8ek.ExpenseItem.fromJson(data) as T;
    }
    if (t == _ihw4cj81.RecurringCharge) {
      return _ihw4cj81.RecurringCharge.fromJson(data) as T;
    }
    if (t == _i0a88o6h.SplitKind) {
      return _i0a88o6h.SplitKind.fromJson(data) as T;
    }
    if (t == _i2wvzd05.SplitScheme) {
      return _i2wvzd05.SplitScheme.fromJson(data) as T;
    }
    if (t == _i6mgtzds.Household) {
      return _i6mgtzds.Household.fromJson(data) as T;
    }
    if (t == _imkc3jn4.HouseholdError) {
      return _imkc3jn4.HouseholdError.fromJson(data) as T;
    }
    if (t == _iz8cudb7.HouseholdException) {
      return _iz8cudb7.HouseholdException.fromJson(data) as T;
    }
    if (t == _izhucrj6.HouseholdInvite) {
      return _izhucrj6.HouseholdInvite.fromJson(data) as T;
    }
    if (t == _iz8ynt8q.Member) {
      return _iz8ynt8q.Member.fromJson(data) as T;
    }
    if (t == _ildvlu02.MemberSlot) {
      return _ildvlu02.MemberSlot.fromJson(data) as T;
    }
    if (t == _ihd0dri9.HouseholdMailbox) {
      return _ihd0dri9.HouseholdMailbox.fromJson(data) as T;
    }
    if (t == _ii55y2j3.InboxDocument) {
      return _ii55y2j3.InboxDocument.fromJson(data) as T;
    }
    if (t == _iolp1f53.InboxKind) {
      return _iolp1f53.InboxKind.fromJson(data) as T;
    }
    if (t == _iojfyta7.InboxStatus) {
      return _iojfyta7.InboxStatus.fromJson(data) as T;
    }
    if (t == _ixqqth5j.MailboxInfo) {
      return _ixqqth5j.MailboxInfo.fromJson(data) as T;
    }
    if (t == _ic8z97i1.Medicine) {
      return _ic8z97i1.Medicine.fromJson(data) as T;
    }
    if (t == _i2pzyydp.MedicineKind) {
      return _i2pzyydp.MedicineKind.fromJson(data) as T;
    }
    if (t == _iep200ya.MedicinePurchase) {
      return _iep200ya.MedicinePurchase.fromJson(data) as T;
    }
    if (t == _iojwrr05.MedicineUsage) {
      return _iojwrr05.MedicineUsage.fromJson(data) as T;
    }
    if (t == _itfe53dt.CookLog) {
      return _itfe53dt.CookLog.fromJson(data) as T;
    }
    if (t == _ij1ssjuv.Ingredient) {
      return _ij1ssjuv.Ingredient.fromJson(data) as T;
    }
    if (t == _ihz7f6c5.Recipe) {
      return _ihz7f6c5.Recipe.fromJson(data) as T;
    }
    if (t == _i24txk3r.RecipeStep) {
      return _i24txk3r.RecipeStep.fromJson(data) as T;
    }
    if (t == _iwfz9c6x.WebRecipe) {
      return _iwfz9c6x.WebRecipe.fromJson(data) as T;
    }
    if (t == _ivsxxgzd.Settlement) {
      return _ivsxxgzd.Settlement.fromJson(data) as T;
    }
    if (t == _i0cd9edg.SettlementApproval) {
      return _i0cd9edg.SettlementApproval.fromJson(data) as T;
    }
    if (t == _izlynfb9.ShopSection) {
      return _izlynfb9.ShopSection.fromJson(data) as T;
    }
    if (t == _iiy01kib.ShoppingItem) {
      return _iiy01kib.ShoppingItem.fromJson(data) as T;
    }
    if (t == _irxw9st4.ShoppingSource) {
      return _irxw9st4.ShoppingSource.fromJson(data) as T;
    }
    if (t == _icm155bx.Store) {
      return _icm155bx.Store.fromJson(data) as T;
    }
    if (t == _i253is06.Task) {
      return _i253is06.Task.fromJson(data) as T;
    }
    if (t == _ilhtm3dj.TaskRepeat) {
      return _ilhtm3dj.TaskRepeat.fromJson(data) as T;
    }
    if (t == _iijxx8im.TaskSuggestion) {
      return _iijxx8im.TaskSuggestion.fromJson(data) as T;
    }
    if (t == _ikjws6zu.TaskSuggestionKind) {
      return _ikjws6zu.TaskSuggestionKind.fromJson(data) as T;
    }
    if (t == _ivx22aim.WebFetchError) {
      return _ivx22aim.WebFetchError.fromJson(data) as T;
    }
    if (t == _ilx714bb.WebFetchException) {
      return _ilx714bb.WebFetchException.fromJson(data) as T;
    }
    if (t == _is.getType<_i6chhhjj.Attachment?>()) {
      return (data != null ? _i6chhhjj.Attachment.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izre5apx.AttachmentError?>()) {
      return (data != null ? _izre5apx.AttachmentError.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_idrottvc.AttachmentException?>()) {
      return (data != null ? _idrottvc.AttachmentException.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_inz2n1cr.AttachmentOwner?>()) {
      return (data != null ? _inz2n1cr.AttachmentOwner.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i2b1t099.CalendarEvent?>()) {
      return (data != null ? _i2b1t099.CalendarEvent.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_io8j7ttv.CookidooAccount?>()) {
      return (data != null ? _io8j7ttv.CookidooAccount.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ilw8p7ez.CookidooChange?>()) {
      return (data != null ? _ilw8p7ez.CookidooChange.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_io40prs5.CookidooError?>()) {
      return (data != null ? _io40prs5.CookidooError.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izvfnnjc.CookidooException?>()) {
      return (data != null ? _izvfnnjc.CookidooException.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ip28bxps.CookidooItem?>()) {
      return (data != null ? _ip28bxps.CookidooItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_io0xuha5.CookidooList?>()) {
      return (data != null ? _io0xuha5.CookidooList.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i8rgfcdz.CookidooStatus?>()) {
      return (data != null ? _i8rgfcdz.CookidooStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ii30g6w8.Deadline?>()) {
      return (data != null ? _ii30g6w8.Deadline.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ilh1w1zz.DeadlineReminder?>()) {
      return (data != null ? _ilh1w1zz.DeadlineReminder.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ir4jx1b9.DeadlineRepeat?>()) {
      return (data != null ? _ir4jx1b9.DeadlineRepeat.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_isinkn0g.DeadlineType?>()) {
      return (data != null ? _isinkn0g.DeadlineType.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_icm7vm9l.CategoryRatio?>()) {
      return (data != null ? _icm7vm9l.CategoryRatio.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iz7omm1t.ExchangeRate?>()) {
      return (data != null ? _iz7omm1t.ExchangeRate.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_irrz92md.Expense?>()) {
      return (data != null ? _irrz92md.Expense.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i8meinv7.ExpenseCategory?>()) {
      return (data != null ? _i8meinv7.ExpenseCategory.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_in1mu8ek.ExpenseItem?>()) {
      return (data != null ? _in1mu8ek.ExpenseItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihw4cj81.RecurringCharge?>()) {
      return (data != null ? _ihw4cj81.RecurringCharge.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0a88o6h.SplitKind?>()) {
      return (data != null ? _i0a88o6h.SplitKind.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i2wvzd05.SplitScheme?>()) {
      return (data != null ? _i2wvzd05.SplitScheme.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i6mgtzds.Household?>()) {
      return (data != null ? _i6mgtzds.Household.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_imkc3jn4.HouseholdError?>()) {
      return (data != null ? _imkc3jn4.HouseholdError.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iz8cudb7.HouseholdException?>()) {
      return (data != null ? _iz8cudb7.HouseholdException.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izhucrj6.HouseholdInvite?>()) {
      return (data != null ? _izhucrj6.HouseholdInvite.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iz8ynt8q.Member?>()) {
      return (data != null ? _iz8ynt8q.Member.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ildvlu02.MemberSlot?>()) {
      return (data != null ? _ildvlu02.MemberSlot.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihd0dri9.HouseholdMailbox?>()) {
      return (data != null ? _ihd0dri9.HouseholdMailbox.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ii55y2j3.InboxDocument?>()) {
      return (data != null ? _ii55y2j3.InboxDocument.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iolp1f53.InboxKind?>()) {
      return (data != null ? _iolp1f53.InboxKind.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iojfyta7.InboxStatus?>()) {
      return (data != null ? _iojfyta7.InboxStatus.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ixqqth5j.MailboxInfo?>()) {
      return (data != null ? _ixqqth5j.MailboxInfo.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ic8z97i1.Medicine?>()) {
      return (data != null ? _ic8z97i1.Medicine.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i2pzyydp.MedicineKind?>()) {
      return (data != null ? _i2pzyydp.MedicineKind.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iep200ya.MedicinePurchase?>()) {
      return (data != null ? _iep200ya.MedicinePurchase.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iojwrr05.MedicineUsage?>()) {
      return (data != null ? _iojwrr05.MedicineUsage.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_itfe53dt.CookLog?>()) {
      return (data != null ? _itfe53dt.CookLog.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ij1ssjuv.Ingredient?>()) {
      return (data != null ? _ij1ssjuv.Ingredient.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ihz7f6c5.Recipe?>()) {
      return (data != null ? _ihz7f6c5.Recipe.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i24txk3r.RecipeStep?>()) {
      return (data != null ? _i24txk3r.RecipeStep.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iwfz9c6x.WebRecipe?>()) {
      return (data != null ? _iwfz9c6x.WebRecipe.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ivsxxgzd.Settlement?>()) {
      return (data != null ? _ivsxxgzd.Settlement.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0cd9edg.SettlementApproval?>()) {
      return (data != null ? _i0cd9edg.SettlementApproval.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izlynfb9.ShopSection?>()) {
      return (data != null ? _izlynfb9.ShopSection.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iiy01kib.ShoppingItem?>()) {
      return (data != null ? _iiy01kib.ShoppingItem.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_irxw9st4.ShoppingSource?>()) {
      return (data != null ? _irxw9st4.ShoppingSource.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_icm155bx.Store?>()) {
      return (data != null ? _icm155bx.Store.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i253is06.Task?>()) {
      return (data != null ? _i253is06.Task.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ilhtm3dj.TaskRepeat?>()) {
      return (data != null ? _ilhtm3dj.TaskRepeat.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iijxx8im.TaskSuggestion?>()) {
      return (data != null ? _iijxx8im.TaskSuggestion.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ikjws6zu.TaskSuggestionKind?>()) {
      return (data != null ? _ikjws6zu.TaskSuggestionKind.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ivx22aim.WebFetchError?>()) {
      return (data != null ? _ivx22aim.WebFetchError.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ilx714bb.WebFetchException?>()) {
      return (data != null ? _ilx714bb.WebFetchException.fromJson(data) : null) as T;
    }
    if (t == List<_ip28bxps.CookidooItem>) {
      return (data as List).map((e) => deserialize<_ip28bxps.CookidooItem>(e)).toList() as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_ih3me55p.CookidooChange>) {
      return (data as List).map((e) => deserialize<_ih3me55p.CookidooChange>(e)).toList() as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(t, className: rawDataClassName);
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i6chhhjj.Attachment => 'Attachment',
      _izre5apx.AttachmentError => 'AttachmentError',
      _idrottvc.AttachmentException => 'AttachmentException',
      _inz2n1cr.AttachmentOwner => 'AttachmentOwner',
      _i2b1t099.CalendarEvent => 'CalendarEvent',
      _io8j7ttv.CookidooAccount => 'CookidooAccount',
      _ilw8p7ez.CookidooChange => 'CookidooChange',
      _io40prs5.CookidooError => 'CookidooError',
      _izvfnnjc.CookidooException => 'CookidooException',
      _ip28bxps.CookidooItem => 'CookidooItem',
      _io0xuha5.CookidooList => 'CookidooList',
      _i8rgfcdz.CookidooStatus => 'CookidooStatus',
      _ii30g6w8.Deadline => 'Deadline',
      _ilh1w1zz.DeadlineReminder => 'DeadlineReminder',
      _ir4jx1b9.DeadlineRepeat => 'DeadlineRepeat',
      _isinkn0g.DeadlineType => 'DeadlineType',
      _icm7vm9l.CategoryRatio => 'CategoryRatio',
      _iz7omm1t.ExchangeRate => 'ExchangeRate',
      _irrz92md.Expense => 'Expense',
      _i8meinv7.ExpenseCategory => 'ExpenseCategory',
      _in1mu8ek.ExpenseItem => 'ExpenseItem',
      _ihw4cj81.RecurringCharge => 'RecurringCharge',
      _i0a88o6h.SplitKind => 'SplitKind',
      _i2wvzd05.SplitScheme => 'SplitScheme',
      _i6mgtzds.Household => 'Household',
      _imkc3jn4.HouseholdError => 'HouseholdError',
      _iz8cudb7.HouseholdException => 'HouseholdException',
      _izhucrj6.HouseholdInvite => 'HouseholdInvite',
      _iz8ynt8q.Member => 'Member',
      _ildvlu02.MemberSlot => 'MemberSlot',
      _ihd0dri9.HouseholdMailbox => 'HouseholdMailbox',
      _ii55y2j3.InboxDocument => 'InboxDocument',
      _iolp1f53.InboxKind => 'InboxKind',
      _iojfyta7.InboxStatus => 'InboxStatus',
      _ixqqth5j.MailboxInfo => 'MailboxInfo',
      _ic8z97i1.Medicine => 'Medicine',
      _i2pzyydp.MedicineKind => 'MedicineKind',
      _iep200ya.MedicinePurchase => 'MedicinePurchase',
      _iojwrr05.MedicineUsage => 'MedicineUsage',
      _itfe53dt.CookLog => 'CookLog',
      _ij1ssjuv.Ingredient => 'Ingredient',
      _ihz7f6c5.Recipe => 'Recipe',
      _i24txk3r.RecipeStep => 'RecipeStep',
      _iwfz9c6x.WebRecipe => 'WebRecipe',
      _ivsxxgzd.Settlement => 'Settlement',
      _i0cd9edg.SettlementApproval => 'SettlementApproval',
      _izlynfb9.ShopSection => 'ShopSection',
      _iiy01kib.ShoppingItem => 'ShoppingItem',
      _irxw9st4.ShoppingSource => 'ShoppingSource',
      _icm155bx.Store => 'Store',
      _i253is06.Task => 'Task',
      _ilhtm3dj.TaskRepeat => 'TaskRepeat',
      _iijxx8im.TaskSuggestion => 'TaskSuggestion',
      _ikjws6zu.TaskSuggestionKind => 'TaskSuggestionKind',
      _ivx22aim.WebFetchError => 'WebFetchError',
      _ilx714bb.WebFetchException => 'WebFetchException',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('domownik.', '');
    }

    switch (data) {
      case _i6chhhjj.Attachment():
        return 'Attachment';
      case _izre5apx.AttachmentError():
        return 'AttachmentError';
      case _idrottvc.AttachmentException():
        return 'AttachmentException';
      case _inz2n1cr.AttachmentOwner():
        return 'AttachmentOwner';
      case _i2b1t099.CalendarEvent():
        return 'CalendarEvent';
      case _io8j7ttv.CookidooAccount():
        return 'CookidooAccount';
      case _ilw8p7ez.CookidooChange():
        return 'CookidooChange';
      case _io40prs5.CookidooError():
        return 'CookidooError';
      case _izvfnnjc.CookidooException():
        return 'CookidooException';
      case _ip28bxps.CookidooItem():
        return 'CookidooItem';
      case _io0xuha5.CookidooList():
        return 'CookidooList';
      case _i8rgfcdz.CookidooStatus():
        return 'CookidooStatus';
      case _ii30g6w8.Deadline():
        return 'Deadline';
      case _ilh1w1zz.DeadlineReminder():
        return 'DeadlineReminder';
      case _ir4jx1b9.DeadlineRepeat():
        return 'DeadlineRepeat';
      case _isinkn0g.DeadlineType():
        return 'DeadlineType';
      case _icm7vm9l.CategoryRatio():
        return 'CategoryRatio';
      case _iz7omm1t.ExchangeRate():
        return 'ExchangeRate';
      case _irrz92md.Expense():
        return 'Expense';
      case _i8meinv7.ExpenseCategory():
        return 'ExpenseCategory';
      case _in1mu8ek.ExpenseItem():
        return 'ExpenseItem';
      case _ihw4cj81.RecurringCharge():
        return 'RecurringCharge';
      case _i0a88o6h.SplitKind():
        return 'SplitKind';
      case _i2wvzd05.SplitScheme():
        return 'SplitScheme';
      case _i6mgtzds.Household():
        return 'Household';
      case _imkc3jn4.HouseholdError():
        return 'HouseholdError';
      case _iz8cudb7.HouseholdException():
        return 'HouseholdException';
      case _izhucrj6.HouseholdInvite():
        return 'HouseholdInvite';
      case _iz8ynt8q.Member():
        return 'Member';
      case _ildvlu02.MemberSlot():
        return 'MemberSlot';
      case _ihd0dri9.HouseholdMailbox():
        return 'HouseholdMailbox';
      case _ii55y2j3.InboxDocument():
        return 'InboxDocument';
      case _iolp1f53.InboxKind():
        return 'InboxKind';
      case _iojfyta7.InboxStatus():
        return 'InboxStatus';
      case _ixqqth5j.MailboxInfo():
        return 'MailboxInfo';
      case _ic8z97i1.Medicine():
        return 'Medicine';
      case _i2pzyydp.MedicineKind():
        return 'MedicineKind';
      case _iep200ya.MedicinePurchase():
        return 'MedicinePurchase';
      case _iojwrr05.MedicineUsage():
        return 'MedicineUsage';
      case _itfe53dt.CookLog():
        return 'CookLog';
      case _ij1ssjuv.Ingredient():
        return 'Ingredient';
      case _ihz7f6c5.Recipe():
        return 'Recipe';
      case _i24txk3r.RecipeStep():
        return 'RecipeStep';
      case _iwfz9c6x.WebRecipe():
        return 'WebRecipe';
      case _ivsxxgzd.Settlement():
        return 'Settlement';
      case _i0cd9edg.SettlementApproval():
        return 'SettlementApproval';
      case _izlynfb9.ShopSection():
        return 'ShopSection';
      case _iiy01kib.ShoppingItem():
        return 'ShoppingItem';
      case _irxw9st4.ShoppingSource():
        return 'ShoppingSource';
      case _icm155bx.Store():
        return 'Store';
      case _i253is06.Task():
        return 'Task';
      case _ilhtm3dj.TaskRepeat():
        return 'TaskRepeat';
      case _iijxx8im.TaskSuggestion():
        return 'TaskSuggestion';
      case _ikjws6zu.TaskSuggestionKind():
        return 'TaskSuggestionKind';
      case _ivx22aim.WebFetchError():
        return 'WebFetchError';
      case _ilx714bb.WebFetchException():
        return 'WebFetchException';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod_auth_idp.$className';
    }
    className = _izehhkf5.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod_offline_sync.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Attachment') {
      return deserialize<_i6chhhjj.Attachment>(data['data']);
    }
    if (dataClassName == 'AttachmentError') {
      return deserialize<_izre5apx.AttachmentError>(data['data']);
    }
    if (dataClassName == 'AttachmentException') {
      return deserialize<_idrottvc.AttachmentException>(data['data']);
    }
    if (dataClassName == 'AttachmentOwner') {
      return deserialize<_inz2n1cr.AttachmentOwner>(data['data']);
    }
    if (dataClassName == 'CalendarEvent') {
      return deserialize<_i2b1t099.CalendarEvent>(data['data']);
    }
    if (dataClassName == 'CookidooAccount') {
      return deserialize<_io8j7ttv.CookidooAccount>(data['data']);
    }
    if (dataClassName == 'CookidooChange') {
      return deserialize<_ilw8p7ez.CookidooChange>(data['data']);
    }
    if (dataClassName == 'CookidooError') {
      return deserialize<_io40prs5.CookidooError>(data['data']);
    }
    if (dataClassName == 'CookidooException') {
      return deserialize<_izvfnnjc.CookidooException>(data['data']);
    }
    if (dataClassName == 'CookidooItem') {
      return deserialize<_ip28bxps.CookidooItem>(data['data']);
    }
    if (dataClassName == 'CookidooList') {
      return deserialize<_io0xuha5.CookidooList>(data['data']);
    }
    if (dataClassName == 'CookidooStatus') {
      return deserialize<_i8rgfcdz.CookidooStatus>(data['data']);
    }
    if (dataClassName == 'Deadline') {
      return deserialize<_ii30g6w8.Deadline>(data['data']);
    }
    if (dataClassName == 'DeadlineReminder') {
      return deserialize<_ilh1w1zz.DeadlineReminder>(data['data']);
    }
    if (dataClassName == 'DeadlineRepeat') {
      return deserialize<_ir4jx1b9.DeadlineRepeat>(data['data']);
    }
    if (dataClassName == 'DeadlineType') {
      return deserialize<_isinkn0g.DeadlineType>(data['data']);
    }
    if (dataClassName == 'CategoryRatio') {
      return deserialize<_icm7vm9l.CategoryRatio>(data['data']);
    }
    if (dataClassName == 'ExchangeRate') {
      return deserialize<_iz7omm1t.ExchangeRate>(data['data']);
    }
    if (dataClassName == 'Expense') {
      return deserialize<_irrz92md.Expense>(data['data']);
    }
    if (dataClassName == 'ExpenseCategory') {
      return deserialize<_i8meinv7.ExpenseCategory>(data['data']);
    }
    if (dataClassName == 'ExpenseItem') {
      return deserialize<_in1mu8ek.ExpenseItem>(data['data']);
    }
    if (dataClassName == 'RecurringCharge') {
      return deserialize<_ihw4cj81.RecurringCharge>(data['data']);
    }
    if (dataClassName == 'SplitKind') {
      return deserialize<_i0a88o6h.SplitKind>(data['data']);
    }
    if (dataClassName == 'SplitScheme') {
      return deserialize<_i2wvzd05.SplitScheme>(data['data']);
    }
    if (dataClassName == 'Household') {
      return deserialize<_i6mgtzds.Household>(data['data']);
    }
    if (dataClassName == 'HouseholdError') {
      return deserialize<_imkc3jn4.HouseholdError>(data['data']);
    }
    if (dataClassName == 'HouseholdException') {
      return deserialize<_iz8cudb7.HouseholdException>(data['data']);
    }
    if (dataClassName == 'HouseholdInvite') {
      return deserialize<_izhucrj6.HouseholdInvite>(data['data']);
    }
    if (dataClassName == 'Member') {
      return deserialize<_iz8ynt8q.Member>(data['data']);
    }
    if (dataClassName == 'MemberSlot') {
      return deserialize<_ildvlu02.MemberSlot>(data['data']);
    }
    if (dataClassName == 'HouseholdMailbox') {
      return deserialize<_ihd0dri9.HouseholdMailbox>(data['data']);
    }
    if (dataClassName == 'InboxDocument') {
      return deserialize<_ii55y2j3.InboxDocument>(data['data']);
    }
    if (dataClassName == 'InboxKind') {
      return deserialize<_iolp1f53.InboxKind>(data['data']);
    }
    if (dataClassName == 'InboxStatus') {
      return deserialize<_iojfyta7.InboxStatus>(data['data']);
    }
    if (dataClassName == 'MailboxInfo') {
      return deserialize<_ixqqth5j.MailboxInfo>(data['data']);
    }
    if (dataClassName == 'Medicine') {
      return deserialize<_ic8z97i1.Medicine>(data['data']);
    }
    if (dataClassName == 'MedicineKind') {
      return deserialize<_i2pzyydp.MedicineKind>(data['data']);
    }
    if (dataClassName == 'MedicinePurchase') {
      return deserialize<_iep200ya.MedicinePurchase>(data['data']);
    }
    if (dataClassName == 'MedicineUsage') {
      return deserialize<_iojwrr05.MedicineUsage>(data['data']);
    }
    if (dataClassName == 'CookLog') {
      return deserialize<_itfe53dt.CookLog>(data['data']);
    }
    if (dataClassName == 'Ingredient') {
      return deserialize<_ij1ssjuv.Ingredient>(data['data']);
    }
    if (dataClassName == 'Recipe') {
      return deserialize<_ihz7f6c5.Recipe>(data['data']);
    }
    if (dataClassName == 'RecipeStep') {
      return deserialize<_i24txk3r.RecipeStep>(data['data']);
    }
    if (dataClassName == 'WebRecipe') {
      return deserialize<_iwfz9c6x.WebRecipe>(data['data']);
    }
    if (dataClassName == 'Settlement') {
      return deserialize<_ivsxxgzd.Settlement>(data['data']);
    }
    if (dataClassName == 'SettlementApproval') {
      return deserialize<_i0cd9edg.SettlementApproval>(data['data']);
    }
    if (dataClassName == 'ShopSection') {
      return deserialize<_izlynfb9.ShopSection>(data['data']);
    }
    if (dataClassName == 'ShoppingItem') {
      return deserialize<_iiy01kib.ShoppingItem>(data['data']);
    }
    if (dataClassName == 'ShoppingSource') {
      return deserialize<_irxw9st4.ShoppingSource>(data['data']);
    }
    if (dataClassName == 'Store') {
      return deserialize<_icm155bx.Store>(data['data']);
    }
    if (dataClassName == 'Task') {
      return deserialize<_i253is06.Task>(data['data']);
    }
    if (dataClassName == 'TaskRepeat') {
      return deserialize<_ilhtm3dj.TaskRepeat>(data['data']);
    }
    if (dataClassName == 'TaskSuggestion') {
      return deserialize<_iijxx8im.TaskSuggestion>(data['data']);
    }
    if (dataClassName == 'TaskSuggestionKind') {
      return deserialize<_ikjws6zu.TaskSuggestionKind>(data['data']);
    }
    if (dataClassName == 'WebFetchError') {
      return deserialize<_ivx22aim.WebFetchError>(data['data']);
    }
    if (dataClassName == 'WebFetchException') {
      return deserialize<_ilx714bb.WebFetchException>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({...data, 'className': dataClassName.substring(19)});
    }
    if (dataClassName.startsWith('serverpod_offline_sync.')) {
      return _izehhkf5.Protocol().deserializeByClassName({...data, 'className': dataClassName.substring(23)});
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({...data, 'className': dataClassName.substring(20)});
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({...data, 'className': dataClassName.substring(10)});
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('domownik', this);
    _izehhkf5.Protocol().registerHostProtocol('domownik', this);
    _iacs.Protocol().registerHostProtocol('domownik', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _izehhkf5.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i6chhhjj.Attachment:
        return _i6chhhjj.Attachment.t;
      case _i2b1t099.CalendarEvent:
        return _i2b1t099.CalendarEvent.t;
      case _io8j7ttv.CookidooAccount:
        return _io8j7ttv.CookidooAccount.t;
      case _ii30g6w8.Deadline:
        return _ii30g6w8.Deadline.t;
      case _ilh1w1zz.DeadlineReminder:
        return _ilh1w1zz.DeadlineReminder.t;
      case _icm7vm9l.CategoryRatio:
        return _icm7vm9l.CategoryRatio.t;
      case _irrz92md.Expense:
        return _irrz92md.Expense.t;
      case _in1mu8ek.ExpenseItem:
        return _in1mu8ek.ExpenseItem.t;
      case _ihw4cj81.RecurringCharge:
        return _ihw4cj81.RecurringCharge.t;
      case _i2wvzd05.SplitScheme:
        return _i2wvzd05.SplitScheme.t;
      case _i6mgtzds.Household:
        return _i6mgtzds.Household.t;
      case _izhucrj6.HouseholdInvite:
        return _izhucrj6.HouseholdInvite.t;
      case _iz8ynt8q.Member:
        return _iz8ynt8q.Member.t;
      case _ihd0dri9.HouseholdMailbox:
        return _ihd0dri9.HouseholdMailbox.t;
      case _ii55y2j3.InboxDocument:
        return _ii55y2j3.InboxDocument.t;
      case _ic8z97i1.Medicine:
        return _ic8z97i1.Medicine.t;
      case _iep200ya.MedicinePurchase:
        return _iep200ya.MedicinePurchase.t;
      case _iojwrr05.MedicineUsage:
        return _iojwrr05.MedicineUsage.t;
      case _itfe53dt.CookLog:
        return _itfe53dt.CookLog.t;
      case _ij1ssjuv.Ingredient:
        return _ij1ssjuv.Ingredient.t;
      case _ihz7f6c5.Recipe:
        return _ihz7f6c5.Recipe.t;
      case _i24txk3r.RecipeStep:
        return _i24txk3r.RecipeStep.t;
      case _ivsxxgzd.Settlement:
        return _ivsxxgzd.Settlement.t;
      case _i0cd9edg.SettlementApproval:
        return _i0cd9edg.SettlementApproval.t;
      case _iiy01kib.ShoppingItem:
        return _iiy01kib.ShoppingItem.t;
      case _icm155bx.Store:
        return _icm155bx.Store.t;
      case _i253is06.Task:
        return _i253is06.Task.t;
      case _iijxx8im.TaskSuggestion:
        return _iijxx8im.TaskSuggestion.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() => targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'domownik';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _izehhkf5.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
