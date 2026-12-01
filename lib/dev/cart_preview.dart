import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/screens/cart/cart_screen.dart';

// TEMPORARY dev entry point. Lets us run the cart alone without editing the
// shared lib/main.dart. Delete this file once the cart is wired into the app.
//
// Run with:  flutter run -d chrome -t lib/dev/cart_preview.dart

void main() => runApp(const CartPreviewApp());

class CartPreviewApp extends StatelessWidget {
  const CartPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cart preview',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: CartScreen(initialItems: _sampleItems()),
    );
  }
}

/// TEST DATA ONLY. The 1x1 image below is a placeholder, not a real design.
List<CartItem> _sampleItems() {
  final tinyPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  return [
    const CartItem(
      productId: 'tshirt-001',
      productName: 'T-shirt personnalisé',
      unitPrice: 149.0,
      size: 'M',
      color: 'Noir',
      printText: 'Team Boutique 2026',
      quantity: 2,
    ),
    // Same product, different color/size/design: must be its own line.
    CartItem(
      productId: 'tshirt-001',
      productName: 'T-shirt personnalisé',
      unitPrice: 149.0,
      size: 'L',
      color: 'Blanc',
      printImage: tinyPng,
      quantity: 1,
    ),
    const CartItem(
      productId: 'mug-001',
      productName: 'Mug personnalisé',
      unitPrice: 59.5,
      size: 'Standard',
      color: 'Rose',
      quantity: 1,
    ),
  ];
}