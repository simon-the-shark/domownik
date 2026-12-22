import "../generated/protocol.dart";

// What the rules of `mail_classifier.dart` look for. Polish first, English as a fallback; all lowercase.

const invoiceWords = [
  "faktura",
  "fakturę",
  "faktury",
  "rachunek za",
  "do zapłaty",
  "termin płatności",
  "invoice",
  "amount due",
  "nota obciążeniowa",
  "prognoza",
];
const receiptWords = [
  "paragon",
  "e-paragon",
  "potwierdzenie zamówienia",
  "potwierdzenie zakupu",
  "twoje zamówienie",
  "zamówienie nr",
  "dziękujemy za zakup",
  "dziękujemy za zamówienie",
  "receipt",
  "order confirmation",
];
const documentWords = [
  "polisa",
  "polisę",
  "polisy",
  "umowa",
  "umowę",
  "umowy",
  "aneks",
  "ubezpieczenie",
  "ubezpieczenia",
  "certyfikat",
  "gwarancja",
  "karta gwarancyjna",
  "policy",
  "contract",
];

/// What stands before a payment date.
const dueLabels = [
  "termin płatności",
  "termin zapłaty",
  "płatne do",
  "płatność do",
  "zapłać do",
  "należy zapłacić do",
  "do dnia",
  "due date",
  "payment due",
];

/// What stands before the date of issue.
const issueLabels = ["data wystawienia", "wystawiono", "data zakupu", "data sprzedaży", "issue date", "invoice date"];

/// A supplier and what its invoices are filed under.
typedef KnownVendor = ({String name, ExpenseCategory category});

/// Suppliers whose invoices and receipts commonly arrive by e-mail.
const knownVendors = <String, KnownVendor>{
  "pge": (name: "PGE", category: ExpenseCategory.bills),
  "tauron": (name: "Tauron", category: ExpenseCategory.bills),
  "enea": (name: "Enea", category: ExpenseCategory.bills),
  "energa": (name: "Energa", category: ExpenseCategory.bills),
  "e.on": (name: "E.ON", category: ExpenseCategory.bills),
  "pgnig": (name: "PGNiG", category: ExpenseCategory.bills),
  "fortum": (name: "Fortum", category: ExpenseCategory.bills),
  "veolia": (name: "Veolia", category: ExpenseCategory.bills),
  "orange": (name: "Orange", category: ExpenseCategory.bills),
  "t-mobile": (name: "T-Mobile", category: ExpenseCategory.bills),
  "plus.pl": (name: "Plus", category: ExpenseCategory.bills),
  "play.pl": (name: "Play", category: ExpenseCategory.bills),
  "upc": (name: "UPC", category: ExpenseCategory.bills),
  "vectra": (name: "Vectra", category: ExpenseCategory.bills),
  "netia": (name: "Netia", category: ExpenseCategory.bills),
  "inea": (name: "Inea", category: ExpenseCategory.bills),
  "netflix": (name: "Netflix", category: ExpenseCategory.entertainment),
  "spotify": (name: "Spotify", category: ExpenseCategory.entertainment),
  "allegro": (name: "Allegro", category: ExpenseCategory.home),
  "amazon": (name: "Amazon", category: ExpenseCategory.home),
  "ikea": (name: "IKEA", category: ExpenseCategory.home),
  "biedronka": (name: "Biedronka", category: ExpenseCategory.groceries),
  "lidl": (name: "Lidl", category: ExpenseCategory.groceries),
  "carrefour": (name: "Carrefour", category: ExpenseCategory.groceries),
  "auchan": (name: "Auchan", category: ExpenseCategory.groceries),
  "frisco": (name: "Frisco", category: ExpenseCategory.groceries),
  "rossmann": (name: "Rossmann", category: ExpenseCategory.cosmetics),
  "hebe": (name: "Hebe", category: ExpenseCategory.cosmetics),
  "zalando": (name: "Zalando", category: ExpenseCategory.clothes),
  "pyszne": (name: "Pyszne.pl", category: ExpenseCategory.eatingOut),
  "glovo": (name: "Glovo", category: ExpenseCategory.eatingOut),
  "uber": (name: "Uber", category: ExpenseCategory.transport),
  "bolt": (name: "Bolt", category: ExpenseCategory.transport),
  "pkp": (name: "PKP Intercity", category: ExpenseCategory.transport),
  "orlen": (name: "Orlen", category: ExpenseCategory.transport),
};
