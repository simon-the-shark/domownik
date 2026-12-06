import "package:domownik_client/domownik_client.dart";

import "../models/month_report.dart";

/// Fake report rendered under the skeleton while the real one loads.
MonthReport reportFixture(String month) => MonthReport(
  month: month,
  total: 512000,
  previousTotal: 480000,
  shared: 420000,
  joint: 0,
  personalA: 52000,
  personalB: 40000,
  categories: const [
    (category: ExpenseCategory.groceries, amount: 180000, previous: 160000),
    (category: ExpenseCategory.bills, amount: 150000, previous: 150000),
  ],
  stores: const [(store: "Biedronka", amount: 120000, count: 9)],
  balanceA: 62000,
  settlement: null,
  doneDeadlines: 1,
  expiringMedicines: 0,
  topRecipe: (name: "Pierogi", times: 2),
);
