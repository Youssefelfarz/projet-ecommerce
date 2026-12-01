import 'package:flutter/foundation.dart';

/// PROVISIONAL MODEL (Youssef's module).
///
/// Not yet a shared contract. The field names and types must be agreed with
/// Hala (what "Ajouter au panier" sends) and Yasmine (what her order
/// management reads) before other modules depend on it.
///
/// Conventions for now: prices are `double` in MAD; the customer's print
/// image is `Uint8List` held in memory. A backend will probably want a URL
/// or an uploaded-file reference instead.
@immutable
class CartItem {
  /// Provisional: Hala's screen has no product ID yet.
  final String productId;
  final String productName;

  /// Unit price in MAD.
  final double unitPrice;

  final String size;
  final String color;

  /// Customer's text to print (null or empty = no text).
  final String? printText;

  /// Customer's uploaded printing image (NOT the product's own image).
  final Uint8List? printImage;

  final int quantity;

  const CartItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.size,
    required this.color,
    this.printText,
    this.printImage,
    this.quantity = 1,
  });

  /// Price of this line: unit price x quantity.
  double get subtotal => unitPrice * quantity;

  bool get hasPrintText => printText != null && printText!.trim().isNotEmpty;

  bool get hasPrintImage => printImage != null;

  /// Two items are the same configuration when everything except the
  /// quantity matches. When Hala's button adds an item that is the same
  /// configuration as an existing line, we increase that line's quantity;
  /// otherwise a new line is created.
  bool isSameConfiguration(CartItem other) {
    return productId == other.productId &&
        size == other.size &&
        color == other.color &&
        _normalized(printText) == _normalized(other.printText) &&
        _sameImage(printImage, other.printImage);
  }

  CartItem copyWith({int? quantity}) {
    return CartItem(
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
    if (a == null || b == null) return a == b; // both null -> true
    return listEquals(a, b); // compares byte by byte
  }
}