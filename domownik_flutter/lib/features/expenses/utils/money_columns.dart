/// Columns of an expense that only make sense as a set: a merge must not mix two people's amounts and shares.
const expenseMoneyColumns = {"amount", "originalAmount", "currency", "split", "shareA", "shareB"};

/// The same of a receipt line.
const itemMoneyColumns = {"amount", "discount", "split", "shareA", "shareB"};
