import "dart:async";

import "package:flutter/widgets.dart";

import "../i18n/strings.g.dart";
import "../models/household_state.dart";
import "../providers/household_provider.dart" show NotSyncedException;
import "../theme/app_icons.dart";
import "app_button.dart";
import "app_sheet.dart";
import "confirm_sheet.dart";

/// "Usuń konto" with a sheet that says what goes and what stays with the others in [household].
class DeleteAccountButton extends StatelessWidget {
  const DeleteAccountButton({required this.household, required this.onDelete, this.enabled = true, super.key});

  /// Null while the person is in no household.
  final HouseholdState? household;
  final Future<void> Function() onDelete;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.t.common.deleteAccount;
    void ask() {
      final household = this.household;
      final joined = household?.joined ?? false;
      unawaited(
        showAppSheet<void>(
          context,
          title: t.title,
          builder: (_) => ConfirmSheet(
            paragraphs: [
              t.gone,
              if (joined && household!.others.isEmpty) t.lastPerson else if (joined) t.stays,
              t.forever,
            ],
            confirm: t.confirm,
            working: t.working,
            errorText: (error) => error is NotSyncedException ? context.t.common.notSynced : t.error,
            onConfirm: onDelete,
          ),
        ),
      );
    }

    return AppButton(
      label: t.button,
      icon: AppIcons.trash,
      variant: AppButtonVariant.text,
      onPressed: enabled ? ask : null,
    );
  }
}
