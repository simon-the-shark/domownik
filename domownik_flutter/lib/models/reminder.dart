/// A notification planned on this phone: when, and what it says. `deadlineId` marks a deadline reminder, which
/// gets the "Załatwione" and "Przypomnij jutro" buttons.
typedef Reminder = ({DateTime at, String title, String body, String? deadlineId});
