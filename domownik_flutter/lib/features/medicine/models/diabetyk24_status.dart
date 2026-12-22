import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

import "diabetyk24_order.dart";

part "diabetyk24_status.freezed.dart";

/// Why the last check did not bring orders.
enum Diabetyk24Problem { signedOut, unreachable }

/// The Diabetyk24 connection on this phone.
@freezed
abstract class Diabetyk24Status with _$Diabetyk24Status {
  const factory Diabetyk24Status({
    @Default(false) bool connected,

    /// The orders of the last year.
    @Default(IListConst<Diabetyk24Order>([])) IList<Diabetyk24Order> orders,
    DateTime? checkedAt,
    Diabetyk24Problem? problem,

    /// Order lines the person skipped.
    @Default(ISetConst<String>({})) ISet<String> dismissed,

    /// Names of the supplies the last check added to the cabinet.
    @Default(IListConst<String>([])) IList<String> added,
  }) = _Diabetyk24Status;
}
