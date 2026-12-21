/// One form field that can be filled from a photo read as [T]: its label, its value now (when it changed since the
/// photo was taken, the person's own value stays), and putting the photo's value into the form, which returns false
/// when the photo gave none.
typedef PhotoField<T> = ({String label, Object? Function() current, bool Function(T reading) fill});
