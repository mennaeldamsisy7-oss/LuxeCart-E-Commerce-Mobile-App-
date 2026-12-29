import 'package:flutter_test/flutter_test.dart';
import 'package:product_details_app/core/utils/formatters.dart';
import 'package:product_details_app/features/product_details/data/models/product_model.dart';
import 'package:product_details_app/features/product_details/data/models/product_review_model.dart';

void main() {
  group('ProductModel.fromJson', () {
    test('parses a complete DummyJSON product payload including reviews', () {
      final product = ProductModel.fromJson(const {
        'id': 7,
        'title': 'Pocket Speaker',
        'description':
            'A portable wireless speaker small enough to take on a weekend away.',
        'category': 'tech',
        'price': 49,
        'discountPercentage': 10.5,
        'rating': 4.4,
        'stock': 12,
        'brand': 'E-COMO Audio',
        'thumbnail': 'https://cdn.dummyjson.com/speaker-thumb.png',
        'images': [
          'https://cdn.dummyjson.com/speaker-1.png',
          'https://cdn.dummyjson.com/speaker-2.png',
          'https://cdn.dummyjson.com/speaker-3.png',
        ],
        'reviews': [
          {
            'rating': 5,
            'comment': 'Just as described. I would order it again.',
            'date': '2025-04-30T09:41:02.053Z',
            'reviewerName': 'Sam Roberts',
            'reviewerEmail': 'sam@example.com',
          },
          {
            'rating': 4,
            'comment': 'Good quality and easy to use.',
            'reviewerName': 'Jordan Lee',
          },
        ],
      });

      expect(product.id, 7);
      expect(product.title, 'Pocket Speaker');
      expect(product.category, 'tech');
      expect(product.price, 49.0);
      expect(product.rating, 4.4);
      expect(product.stock, 12);
      expect(product.isOutOfStock, isFalse);
      expect(product.displayImages.length, 3);
      expect(product.reviews.length, 2);
      expect(product.reviews.first.reviewerName, 'Sam Roberts');
      expect(product.reviews.first.rating, 5.0);
      expect(product.reviews.first.date, isNotNull);
    });

    test('falls back to thumbnail when images list is empty', () {
      final product = ProductModel.fromJson(const {
        'id': 1,
        'title': 'Minimal Watch',
        'thumbnail': 'https://cdn.dummyjson.com/watch.png',
        'images': <String>[],
      });

      expect(product.displayImages, ['https://cdn.dummyjson.com/watch.png']);
      expect(product.isOutOfStock, isTrue);
    });

    test('deduplicates images and ignores blank values', () {
      final product = ProductModel.fromJson(const {
        'id': 2,
        'images': [
          'https://cdn.dummyjson.com/a.png',
          '  ',
          'https://cdn.dummyjson.com/a.png',
          'https://cdn.dummyjson.com/b.png',
        ],
      });

      expect(product.displayImages, [
        'https://cdn.dummyjson.com/a.png',
        'https://cdn.dummyjson.com/b.png',
      ]);
    });

    test('parses review defensively when optional fields are missing', () {
      final review = ProductReviewModel.fromJson(const {
        'rating': '9',
        'comment': '  Nice!  ',
      });

      expect(review.rating, 5.0);
      expect(review.comment, 'Nice!');
      expect(review.reviewerName, 'Verified Buyer');
      expect(review.date, isNull);
    });
  });

  group('Formatters', () {
    test('formats prices, ratings, categories, labels, and reviewer names', () {
      expect(Formatters.formatPrice(49), '\$49.00');
      expect(Formatters.formatPrice(19.5), '\$19.50');
      expect(Formatters.formatRating(4.4), '4.4');
      expect(Formatters.formatCategory('mobile-accessories'), 'MOBILE ACCESSORIES');
      expect(Formatters.galleryLabelForIndex(0), 'Studio');
      expect(Formatters.galleryLabelForIndex(1), 'Close-up');
      expect(Formatters.galleryLabelForIndex(2), 'Campaign');
      expect(Formatters.galleryLabelForIndex(3), 'View 4');
      expect(Formatters.formatReviewerName('Sam Roberts'), 'Sam R.');
      expect(Formatters.formatReviewerName('Jordan'), 'Jordan');
    });
  });
}
