import "pending_attachment.dart";

/// A photo taken to fill a form: its text, read on the phone, and the photo itself, attached to the record on save.
typedef ScannedPhoto = ({String text, PendingAttachment file});
