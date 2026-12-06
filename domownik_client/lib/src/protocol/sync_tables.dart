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
import 'package:serverpod_database/serverpod_database.dart' as _isd;

import 'attachments/attachment.dart' as _i6chhhjj;
import 'calendar/calendar_event.dart' as _i2b1t099;
import 'deadlines/deadline.dart' as _ii30g6w8;
import 'deadlines/deadline_reminder.dart' as _ilh1w1zz;
import 'expenses/category_ratio.dart' as _icm7vm9l;
import 'expenses/expense.dart' as _irrz92md;
import 'expenses/expense_item.dart' as _in1mu8ek;
import 'expenses/recurring_charge.dart' as _ihw4cj81;
import 'expenses/split_scheme.dart' as _i2wvzd05;
import 'household/household.dart' as _i6mgtzds;
import 'household/member.dart' as _iz8ynt8q;
import 'inbox/inbox_document.dart' as _ii55y2j3;
import 'medicine/medicine.dart' as _ic8z97i1;
import 'medicine/medicine_purchase.dart' as _iep200ya;
import 'medicine/medicine_usage.dart' as _iojwrr05;
import 'recipes/cook_log.dart' as _itfe53dt;
import 'recipes/ingredient.dart' as _ij1ssjuv;
import 'recipes/recipe.dart' as _ihz7f6c5;
import 'recipes/recipe_step.dart' as _i24txk3r;
import 'settlement/settlement.dart' as _ivsxxgzd;
import 'settlement/settlement_approval.dart' as _i0cd9edg;
import 'shopping/shopping_item.dart' as _iiy01kib;
import 'shopping/store.dart' as _icm155bx;
import 'tasks/task.dart' as _i253is06;
import 'tasks/task_suggestion.dart' as _iijxx8im;

/// The tables synchronized between client and server by the
/// `serverpod_offline_sync` package, including the ones owned by modules and
/// shared packages.
final List<_isd.Table> syncTables = [
  _i6chhhjj.Attachment.t,
  _i2b1t099.CalendarEvent.t,
  _icm7vm9l.CategoryRatio.t,
  _itfe53dt.CookLog.t,
  _ii30g6w8.Deadline.t,
  _ilh1w1zz.DeadlineReminder.t,
  _irrz92md.Expense.t,
  _in1mu8ek.ExpenseItem.t,
  _i6mgtzds.Household.t,
  _ii55y2j3.InboxDocument.t,
  _ij1ssjuv.Ingredient.t,
  _ic8z97i1.Medicine.t,
  _iep200ya.MedicinePurchase.t,
  _iojwrr05.MedicineUsage.t,
  _iz8ynt8q.Member.t,
  _ihz7f6c5.Recipe.t,
  _i24txk3r.RecipeStep.t,
  _ihw4cj81.RecurringCharge.t,
  _ivsxxgzd.Settlement.t,
  _i0cd9edg.SettlementApproval.t,
  _iiy01kib.ShoppingItem.t,
  _i2wvzd05.SplitScheme.t,
  _icm155bx.Store.t,
  _i253is06.Task.t,
  _iijxx8im.TaskSuggestion.t,
];
