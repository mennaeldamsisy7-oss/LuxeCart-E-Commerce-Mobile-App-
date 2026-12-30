/// Money formatting for the store front.
String formatPrice(double value) => 'EGP ${value.toStringAsFixed(2)}';

/// `9.99` + `10.48` -> `-10%`, kept short enough for a badge.
String formatDiscount(double percentage) => '-${percentage.round()}%';
