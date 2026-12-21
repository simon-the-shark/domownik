/// One product line of a Diabetyk24 order. `slug` is the product page path (stable, unlike the display name);
/// `units` is the "3 szt." count when the page shows one.
typedef Diabetyk24Item = ({String name, String slug, int? units});

/// An order from the Diabetyk24 order history. `placedOn` is a local calendar day.
typedef Diabetyk24Order = ({String number, DateTime placedOn, String status, List<Diabetyk24Item> items});
