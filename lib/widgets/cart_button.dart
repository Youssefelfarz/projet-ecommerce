import 'package:flutter/material.dart';
import 'package:projet_ecommerce/state/cart_controller.dart';
import 'package:projet_ecommerce/screens/cart/cart_screen.dart';

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartController.instance;

    return ListenableBuilder(
      listenable: cart,
      builder: (context, child) {
        return IconButton(
          tooltip: 'Mon panier',
          icon: Badge(
            isLabelVisible: cart.unitCount > 0,
            label: Text(
              cart.unitCount > 99 ? '99+' : '${cart.unitCount}',
            ),
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CartScreen(controller: cart),
              ),
            );
          },
        );
      },
    );
  }
}