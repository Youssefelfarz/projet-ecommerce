import 'package:flutter/foundation.dart';
import 'package:projet_ecommerce/models/cart_item.dart';

// One order can contain several personalized product configurations.
@immutable
class ShopOrder {
  final String id;
  final String client;
  final String telephone;
  final String adresse;
  final DateTime date;
  final String statut;
  final List<CartItem> items;

  ShopOrder({
    required this.id,
    required this.client,
    required this.telephone,
    required this.adresse,
    required this.date,
    this.statut = 'En attente',
    required List<CartItem> items,
  }) : items = List<CartItem>.unmodifiable(items.map(_snapshot));

  double get total => items.fold(0.0, (sum, item) => sum + item.subtotal);

  int get unitCount => items.fold(0, (sum, item) => sum + item.quantity);

  // Copy the cart data, including image bytes, at order creation.
  static CartItem _snapshot(CartItem item) {
    return CartItem(
      lineId: item.lineId,
      productId: item.productId,
      productName: item.productName,
      unitPrice: item.unitPrice,
      category: item.category,
      size: item.size,
      color: item.color,
      imageAsset: item.imageAsset,
      productImage: item.productImage == null
          ? null
          : Uint8List.fromList(item.productImage!),
      printText: item.printText,
      printImage: item.printImage == null
          ? null
          : Uint8List.fromList(item.printImage!),
      quantity: item.quantity,
    );
  }

  // Proposed shared in-memory format; not yet a JSON/API payload.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'client': client,
      'telephone': telephone,
      'adresse': adresse,
      'date': date,
      'statut': statut,
      'total': total,
      'lignes': items
          .map(
            (item) => <String, dynamic>{
              'produitId': item.productId,
              'produit': item.productName,
              'categorie': item.category,
              'taille': item.size,
              'couleur': item.color,
              'texte': item.printText,
              // Yasmine's 'image' field is the customer's printing image.
              'image': item.printImage,
              'imageAsset': item.imageAsset,
              'imageProduit': item.productImage,
              'prix': item.unitPrice,
              'quantite': item.quantity,
              'total': item.subtotal,
            },
          )
          .toList(),
    };
  }
}
