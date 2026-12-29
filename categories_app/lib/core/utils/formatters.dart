/// Money formatting for the store front.
/// DummyJSON prices are US dollars, so the symbol is fixed here.
String formatPrice(double value) => '\$${value.toStringAsFixed(2)}';

/// `9.99` + `10.48` -> `-10%`, kept short enough for a badge.
String formatDiscount(double percentage) => '-${percentage.round()}%';
