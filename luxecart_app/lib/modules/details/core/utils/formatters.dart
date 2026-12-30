/// Display formatting helpers for prices, ratings, categories, and gallery tabs.
class Formatters {
  const Formatters._();

  static const List<String> _defaultGalleryLabels = [
    'Studio',
    'Close-up',
    'Campaign',
  ];

  /// Formats a numeric price as USD with two decimal places (e.g. `$49.00`).
  static String formatPrice(double price) {
    final safePrice = price.isNaN || price.isInfinite ? 0.0 : price;
    return 'EGP ${safePrice.toStringAsFixed(2)}';
  }

  /// Formats a rating to one decimal place (e.g. `4.4`).
  static String formatRating(double rating) {
    final safeRating = rating.isNaN || rating.isInfinite ? 0.0 : rating;
    return safeRating.toStringAsFixed(1);
  }

  /// Formats a DummyJSON category slug such as `smart-phones` to `SMART PHONES`.
  static String formatCategory(String category) {
    final trimmed = category.trim();
    if (trimmed.isEmpty) return 'GENERAL';
    return trimmed.replaceAll('-', ' ').replaceAll('_', ' ').toUpperCase();
  }

  /// Returns a user-friendly label for each image slot matching the design.
  static String galleryLabelForIndex(int index) {
    if (index >= 0 && index < _defaultGalleryLabels.length) {
      return _defaultGalleryLabels[index];
    }
    return 'View ${index + 1}';
  }

  /// Shortens a reviewer name like `Sam Roberts` to `Sam R.` to match the card
  /// layout while keeping single-word names intact.
  static String formatReviewerName(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'Verified Buyer';
    if (parts.length == 1) return parts.first;
    return '${parts.first} ${parts.last[0].toUpperCase()}.';
  }
}
