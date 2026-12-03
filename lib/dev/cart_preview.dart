import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/screens/cart/cart_screen.dart';
import 'package:projet_ecommerce/state/cart_controller.dart';

void main() => runApp(const CartPreviewApp());

class CartPreviewApp extends StatelessWidget {
  const CartPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cart preview',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const CartTestPage(),
    );
  }
}

// Temporary screen for testing the shared cart.
class CartTestPage extends StatelessWidget {
  const CartTestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartController.instance;

    final tinyPng = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Test du panier')),
      body: Center(
        child: ListenableBuilder(
          listenable: cart,
          builder: (context, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${cart.unitCount} article(s)',
                    style: const TextStyle(fontSize: 24),
                  ),

                  Text(
                    formatPrice(cart.total),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 25),

                  ElevatedButton(
                    onPressed: () {
                      cart.add(
                        const CartItem(
                          productId: 'tshirt-001',
                          productName: 'T-shirt personnalisé',
                          unitPrice: 149.0,
                          size: 'M',
                          color: 'Noir',
                          printText: 'Team Boutique 2026',
                        ),
                      );
                    },
                    child: const Text('Ajouter T-shirt noir M'),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: () {
                      cart.add(
                        CartItem(
                          productId: 'tshirt-001',
                          productName: 'T-shirt personnalisé',
                          unitPrice: 149.0,
                          size: 'L',
                          color: 'Blanc',
                          printImage: tinyPng,
                        ),
                      );
                    },
                    child: const Text('Ajouter T-shirt blanc L'),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: () {
                      cart.add(
                        const CartItem(
                          productId: 'mug-001',
                          productName: 'Mug personnalisé',
                          unitPrice: 59.5,
                          color: 'Rose',
                          printText: 'Mon mug',
                        ),
                      );
                    },
                    child: const Text('Ajouter un mug'),
                  ),

                  const SizedBox(height: 25),

                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CartScreen(controller: cart),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('Ouvrir le panier'),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton(
                    onPressed: cart.clear,
                    child: const Text('Vider le panier'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
