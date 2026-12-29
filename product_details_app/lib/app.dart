import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/product_details/cubit/product_details_cubit.dart';
import 'features/product_details/data/datasources/product_details_remote_datasource.dart';
import 'features/product_details/data/repositories/product_details_repository.dart';
import 'features/product_details/presentation/screens/product_details_screen.dart';

/// Root widget wiring the DummyJSON repository and [ProductDetailsCubit].
class EcomoProductDetailsApp extends StatefulWidget {
  const EcomoProductDetailsApp({
    super.key,
    this.repository,
    this.initialProductId,
  });

  final ProductDetailsRepository? repository;
  final int? initialProductId;

  @override
  State<EcomoProductDetailsApp> createState() => _EcomoProductDetailsAppState();
}

class _EcomoProductDetailsAppState extends State<EcomoProductDetailsApp> {
  ApiClient? _apiClient;
  late final ProductDetailsRepository _repository;

  @override
  void initState() {
    super.initState();
    if (widget.repository != null) {
      _repository = widget.repository!;
    } else {
      final client = ApiClient();
      _apiClient = client;
      _repository = DummyJsonProductDetailsRepository(
        remoteDatasource: ProductDetailsRemoteDatasource(apiClient: client),
      );
    }
  }

  @override
  void dispose() {
    _apiClient?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ProductDetailsRepository>.value(
      value: _repository,
      child: MaterialApp(
        title: 'E-COMO.',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: BlocProvider(
          create: (context) => ProductDetailsCubit(
            repository: context.read<ProductDetailsRepository>(),
            initialProductId: widget.initialProductId,
          )..load(),
          child: const ProductDetailsScreen(),
        ),
      ),
    );
  }
}
