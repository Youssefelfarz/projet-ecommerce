import 'package:flutter/foundation.dart';
import 'package:projet_ecommerce/models/cart_item.dart';

class OrderStatus {
  static const String pending = 'En attente';
  static const String preparing = 'En préparation';
  static const String shipped = 'Expédiée';
  static const String delivered = 'Livrée';
  static const String cancelled = 'Annulée';

  static const List<String> values = [
    pending,
    preparing,
    shipped,
    delivered,
    cancelled,
  ];
}

@immutable
class ShopOrder {
  final String id;

  // ID of the customer who placed the order.
  final String? userId;

  final String client;
  final String telephone;
  final String adresse;
  final DateTime date;
  final String statut;
  final List<CartItem> items;

  ShopOrder({
    required this.id,
    this.userId,
    required this.client,
    required this.telephone,
    required this.adresse,
    required this.date,
    this.statut = OrderStatus.pending,
    required List<CartItem> items,
  }) : items = List<CartItem>.unmodifiable(items.map(_snapshot));

  double get total => items.fold(0.0, (sum, item) => sum + item.subtotal);

  int get unitCount => items.fold(0, (sum, item) => sum + item.quantity);

  bool get isCancelled => statut == OrderStatus.cancelled;

  bool get isDelivered => statut == OrderStatus.delivered;

  // Preserve ownership and other information
  // when modifying the order status.
  ShopOrder copyWith({String? statut}) {
    return ShopOrder(
      id: id,
      userId: userId,
      client: client,
      telephone: telephone,
      adresse: adresse,
      date: date,
      statut: statut ?? this.statut,
      items: items,
    );
  }

  // Preserve the original product and personalization.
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
          : Uint8List.fromList(item.productImage!).asUnmodifiableView(),

      printText: item.printText,

      printImage: item.printImage == null
          ? null
          : Uint8List.fromList(item.printImage!).asUnmodifiableView(),

      quantity: item.quantity,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'client': client,
      'telephone': telephone,
      'adresse': adresse,
      'date': date,
      'statut': statut,
      'total': total,
      'quantiteTotale': unitCount,

      'lignes': items.map((item) {
        return <String, dynamic>{
          'produitId': item.productId,
          'produit': item.productName,
          'categorie': item.category,
          'taille': item.size,
          'couleur': item.color,
          'texte': item.printText,
          'image': item.printImage,
          'imageAsset': item.imageAsset,
          'imageProduit': item.productImage,
          'prix': item.unitPrice,
          'quantite': item.quantity,
          'total': item.subtotal,
        };
      }).toList(),
    };
  }
}
