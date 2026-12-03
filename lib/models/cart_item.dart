import 'package:flutter/foundation.dart';

// Provisional cart model.
@immutable
class CartItem {
  final String lineId;
  final String productId;
  final String productName;
  final double unitPrice;

  final String? size;
  final String? color;

  final String? printText;
  final Uint8List? printImage;

  final int quantity;

  const CartItem({
    this.lineId = '',
    required this.productId,
    required this.productName,
    required this.unitPrice,
    this.size,
    this.color,
    this.printText,
    this.printImage,
    this.quantity = 1,
  });

  double get subtotal => unitPrice * quantity;

  bool get hasPrintText => printText != null && printText!.trim().isNotEmpty;

  bool get hasPrintImage => printImage != null;

  bool isSameConfiguration(CartItem other) {
    return productId == other.productId &&
        unitPrice == other.unitPrice &&
        size == other.size &&
        color == other.color &&
        _normalized(printText) == _normalized(other.printText) &&
        _sameImage(printImage, other.printImage);
  }

  CartItem copyWith({String? lineId, int? quantity}) {
    return CartItem(
      lineId: lineId ?? this.lineId,
      productId: productId,
      productName: productName,
      unitPrice: unitPrice,
      size: size,
      color: color,
      printText: printText,
      printImage: printImage,
      quantity: quantity ?? this.quantity,
    );
  }

  static String _normalized(String? text) => (text ?? '').trim();

  static bool _sameImage(Uint8List? a, Uint8List? b) {
    if (a == null || b == null) return a == b;
    return listEquals(a, b);
  }
}
