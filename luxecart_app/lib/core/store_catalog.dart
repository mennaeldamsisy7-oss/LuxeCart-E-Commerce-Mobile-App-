import 'package:dio/dio.dart';

/// The one product source for Home, Categories and Details, so every id on
/// screen is an id the cart accepts.
class StoreCatalog {
  StoreCatalog({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: 'https://accessories-eshop.runasp.net',
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 20),
            ));

  final Dio _dio;

  /// Every page of `GET /api/products`.
  Future<List<Map<String, dynamic>>> fetchAll() async {
    final rows = <Map<String, dynamic>>[];
    for (var page = 1; page <= 20; page++) {
      final response = await _dio.get<dynamic>(
        '/api/products',
        queryParameters: {'page': page, 'pageSize': 50},
      );
      final body = response.data;
      if (body is! Map || body['items'] is! List) {
        throw const FormatException('The products API did not return a list.');
      }
      rows.addAll((body['items'] as List)
          .whereType<Map>()
          .map((row) => Map<String, dynamic>.from(row)));
      if (body['hasNextPage'] != true) break;
    }
    return rows;
  }

  static double number(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

  /// Price the customer pays, after the product discount.
  static double finalPrice(Map<String, dynamic> row) => double.parse(
      (number(row['price']) * (1 - number(row['discountPercentage']) / 100))
          .toStringAsFixed(2));

  static String categoryOf(Map<String, dynamic> row) {
    final list = row['categories'];
    return list is List && list.isNotEmpty ? '${list.first}' : 'General';
  }
}
