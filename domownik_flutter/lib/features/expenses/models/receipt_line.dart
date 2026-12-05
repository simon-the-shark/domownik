import "package:domownik_client/domownik_client.dart";

/// One receipt line in the editor. `amount` is what was paid (after `discount`); grosze.
typedef ReceiptLine = ({String name, int amount, int discount, SplitKind split});

/// The lines saved with an expense, back into the editor.
ReceiptLine receiptLineOf(ExpenseItem item) =>
    (name: item.name, amount: item.amount, discount: item.discount, split: item.split);
