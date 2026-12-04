import 'package:flutter/foundation.dart';

@immutable
class CartItem {
  final String lineId;
  final String productId;
  final String productName;
  final double unitPrice;

  final String? category;
  final String? size;
  final String? color;

  // Original product pictures.
  final String? imageAsset;
  final Uint8List? productImage;

  // Customer personalization.
  final String? printText;
  final Uint8List? printImage;

  final int quantity;

  const CartItem({
    this.lineId = '',
    required this.productId,
    required this.productName,
    required this.unitPrice,
    this.category,
    this.size,
    this.color,
    this.imageAsset,
    this.productImage,
    this.printText,
    this.printImage,
    this.quantity = 1,
  });

  double get subtotal => unitPrice * quantity;

  bool get hasPrintText =>
      printText != null && printText!.trim().isNotEmpty;

  bool get hasPrintImage => printImage != null;

  bool isSameConfiguration(CartItem other) {
    return productId == other.productId &&
        unitPrice == other.unitPrice &&
        size == other.size &&
        color == other.color &&
        _normalized(printText) == _normalized(other.printText) &&
        _sameImage(printImage, other.printImage);
  }

  CartItem copyWith({
    String? lineId,
    int? quantity,
  }) {
    return CartItem(
      lineId: lineId ?? this.lineId,
      productId: productId,
      productName: productName,
      unitPrice: unitPrice,
      category: category,
      size: size,
      color: color,
      imageAsset: imageAsset,
      productImage: productImage,
      printText: printText,
      printImage: printImage,
      quantity: quantity ?? this.quantity,
    );
  }

  static String _normalized(String? text) =>
      (text ?? '').trim();

  static bool _sameImage(Uint8List? a, Uint8List? b) {
    if (a == null || b == null) return a == b;

    return listEquals(a, b);
  }
}