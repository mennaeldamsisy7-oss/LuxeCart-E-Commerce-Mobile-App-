import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../modules/cart/features/cart/cubit/cart_cubit.dart';
import 'models/product.dart';

/// Adds to the real (server) cart and reports what actually happened.
Future<void> addToRealCart(BuildContext context, Product product) async {
  final cart = context.read<CartCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final added = await cart.addProduct(product.id);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(added
          ? '${product.name} added to your bag'
          : cart.state.errorMessage ?? 'Could not add this item.'),
    ));
}
