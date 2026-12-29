# E-COMO / LuxeCart — Product Details Module

Standalone Flutter Product Details screen built with **Cubit (`flutter_bloc`)** and **Dio**, connected live to the **DummyJSON Products API** (`https://dummyjson.com/products`).

## Features

- **E-COMO. Header** with brand mark and a quick product switcher button (bottom sheet populated from `GET /products`) to preview any product live.
- **Swipeable Image Gallery** backed by the API's `images` array (with fallback to `thumbnail`) and smooth transitions.
- **Synced Variant Chips** (`Studio`, `Close-up`, `Campaign`, …) linked directly to the gallery `PageView`.
- **Product Info**: uppercase category slug, product title, formatted price (`$49.00`), star rating (`4.4`), and description.
- **Quantity Stepper & Add to Cart**: stock-aware quantity control (`1..stock`), out-of-stock state, SnackBar confirmation, and cart count badge on the bottom nav.
- **Customer Reviews**: bordered review cards mapped from the DummyJSON `reviews` array (reviewer name, rating, comment) with an empty-state fallback.
- **Loading, Error & Refresh States**: layout skeleton while loading, user-friendly error view with retry, and pull-to-refresh.
- **Bottom Navigation Shell**: `Home`, `Categories`, `Cart` (with badge), and `Profile`.

## API Integration

Base URL: `https://dummyjson.com`

| Action | Endpoint |
| --- | --- |
| Load product catalog (for standalone preview & switcher) | `GET /products?limit=20&skip=0` |
| Load single product details & reviews | `GET /products/{id}` |

All HTTP requests go through `ApiClient` (`lib/core/network/api_client.dart`) and translate Dio / parsing errors into `ApiException`.

## Project Structure

```text
product_details_app/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── constants/api_constants.dart
│   │   ├── errors/api_exception.dart
│   │   ├── network/api_client.dart
│   │   ├── theme/app_colors.dart
│   │   ├── theme/app_theme.dart
│   │   └── utils/formatters.dart
│   └── features/product_details/
│       ├── cubit/
│       │   ├── product_details_cubit.dart
│       │   └── product_details_state.dart
│       ├── data/
│       │   ├── datasources/product_details_remote_datasource.dart
│       │   ├── models/product_model.dart
│       │   ├── models/product_review_model.dart
│       │   └── repositories/product_details_repository.dart
│       └── presentation/
│           ├── screens/product_details_screen.dart
│           └── widgets/
│               ├── ecomo_app_bar.dart
│               ├── ecomo_bottom_nav.dart
│               ├── image_variant_chips.dart
│               ├── product_error_view.dart
│               ├── product_image_gallery.dart
│               ├── product_loading_view.dart
│               ├── product_switcher_sheet.dart
│               ├── quantity_and_cart_row.dart
│               └── review_card.dart
└── test/
    ├── models_test.dart
    ├── product_details_cubit_test.dart
    ├── product_details_repository_test.dart
    └── product_details_screen_test.dart
```

## Run Locally

```bash
cd product_details_app
flutter create . --platforms=android,ios
flutter pub get
flutter analyze
flutter test
flutter run
```

> Make sure `android/app/src/main/AndroidManifest.xml` includes:
> `<uses-permission android:name="android.permission.INTERNET"/>`

## Team Integration

Plug `ProductDetailsScreen` into Home (Member 2) or Categories (Member 3) by passing the tapped product's `id`:

```dart
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (_) => BlocProvider(
      create: (_) => ProductDetailsCubit(
        repository: repository,
        initialProductId: productId,
      )..load(),
      child: ProductDetailsScreen(
        onAddToCart: (product, quantity) {
          // Connect to shared CartCubit (Member 5)
        },
        onNavigateTab: (index) {
          // Route to Home / Categories / Cart / Profile
        },
      ),
    ),
  ),
);
```
