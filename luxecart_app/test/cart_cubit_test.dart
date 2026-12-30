import 'package:flutter_test/flutter_test.dart';
import 'package:luxecart/modules/cart/core/network/api_exception.dart';
import 'package:luxecart/modules/cart/features/cart/cubit/cart_cubit.dart';
import 'package:luxecart/modules/cart/features/cart/cubit/cart_state.dart';

import 'fakes/fake_cart_repository.dart';

void main() {
  group('CartCubit.loadCart', () {
    test('loads the server cart and reports success', () async {
      final repository = FakeCartRepository(items: [buildItem()]);
      final cubit = CartCubit(repository);

      await cubit.loadCart();

      expect(cubit.state.status, CartStatus.success);
      expect(cubit.state.cart.items, hasLength(1));
      expect(cubit.state.cart.itemCount, 1);
    });

    test('an empty cart becomes the empty status, not an error', () async {
      final cubit = CartCubit(FakeCartRepository());

      await cubit.loadCart();

      expect(cubit.state.status, CartStatus.empty);
      expect(cubit.state.cart.isEmpty, isTrue);
    });

    test('a failing request surfaces the message and the failure status',
        () async {
      final repository = FakeCartRepository()
        ..failure = const ApiException('Network down');
      final cubit = CartCubit(repository);

      await cubit.loadCart();

      expect(cubit.state.status, CartStatus.failure);
      expect(cubit.state.errorMessage, 'Network down');
    });
  });

  group('CartCubit mutations', () {
    test('increase raises the quantity through updateQuantity', () async {
      final repository = FakeCartRepository(items: [buildItem(quantity: 2)]);
      final cubit = CartCubit(repository);
      await cubit.loadCart();

      await cubit.increase('item-1');

      expect(repository.updateQuantityCalls, 1);
      expect(cubit.state.cart.items.single.quantity, 3);
      expect(cubit.state.busyItemId, isNull);
    });

    test('decrease on a single unit removes the line instead of reaching 0',
        () async {
      final repository = FakeCartRepository(items: [buildItem(quantity: 1)]);
      final cubit = CartCubit(repository);
      await cubit.loadCart();

      await cubit.decrease('item-1');

      expect(repository.removeCalls, 1);
      expect(repository.decrementCalls, 0);
      expect(cubit.state.status, CartStatus.empty);
    });

    test('remove drops the line and recomputes the total', () async {
      final repository = FakeCartRepository(
        items: [
          buildItem(),
          buildItem(itemId: 'item-2', productId: 'product-2', finalPrice: 50),
        ],
      );
      final cubit = CartCubit(repository);
      await cubit.loadCart();
      expect(cubit.state.cart.total, 150);

      await cubit.remove('item-2');

      expect(cubit.state.cart.total, 100);
    });

    test('addProduct refreshes the cart and returns true', () async {
      final repository = FakeCartRepository();
      final cubit = CartCubit(repository);

      final added = await cubit.addProduct('product-9', quantity: 2);

      expect(added, isTrue);
      expect(cubit.state.cart.itemCount, 2);
    });

    test('addProduct returns false and keeps the message on failure', () async {
      final repository = FakeCartRepository()
        ..failure = const ApiException('Out of stock');
      final cubit = CartCubit(repository);

      final added = await cubit.addProduct('product-9');

      expect(added, isFalse);
      expect(cubit.state.errorMessage, 'Out of stock');
    });
  });

  group('CartCubit.applyCoupon', () {
    test('stores the totals the server returns', () async {
      final repository = FakeCartRepository(items: [buildItem(quantity: 2)]);
      final cubit = CartCubit(repository);
      await cubit.loadCart();

      await cubit.applyCoupon('LUXE10');

      expect(cubit.state.coupon, isNotNull);
      expect(cubit.state.coupon!.finalTotal, 180);
      expect(cubit.state.coupon!.couponCode, 'LUXE10');
      expect(cubit.state.isApplyingCoupon, isFalse);
    });

    test('an empty code does nothing', () async {
      final cubit = CartCubit(FakeCartRepository(items: [buildItem()]));

      await cubit.applyCoupon('   ');

      expect(cubit.state.coupon, isNull);
    });
  });
}
