import "package:domownik_client/domownik_client.dart";

/// A trip with its days: the calendar event's when it is linked (moved in Google, the trip follows), else its own.
typedef TripView = ({Trip trip, DateTime start, DateTime end, CalendarEvent? event});
