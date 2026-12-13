import 'package:flutter/foundation.dart';
import 'package:projet_ecommerce/models/app_user.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/models/produit.dart';
import 'package:projet_ecommerce/models/shop_order.dart';
import 'package:projet_ecommerce/services/api_client.dart';

final Map<String, Uint8List> _imageCache = {};

bool _isUploadedPath(String? path) {
  return path != null && path.startsWith('/uploads/');
}

Future<Uint8List?> _loadImage(String? path) async {
  if (!_isUploadedPath(path)) {
    return null;
  }

  final cached = _imageCache[path!];

  if (cached != null) {
    return cached;
  }

  final bytes = await ApiClient.instance.downloadBytes(path);

  if (bytes != null) {
    _imageCache[path] = bytes;
  }

  return bytes;
}

AppUser userFromJson(Map<String, dynamic> json) {
  return AppUser(
    id: json['id'] as String,
    nom: json['nom'] as String,
    email: json['email'] as String,
    role: json['role'] as String,
    telephone: json['telephone'] as String? ?? '',
    adresse: json['adresse'] as String? ?? '',
  );
}

Future<Produit> produitFromJson(Map<String, dynamic> json) async {
  final imageAsset = json['imageAsset'] as String?;
  final uploaded = _isUploadedPath(imageAsset);

  return Produit.fromMap({
    'nom': json['nom'],
    'categorie': json['categorie'],
    'description': json['description'],
    'prix': json['prix'],
    'stock': json['stock'],
    'disponible': json['disponible'],
    'coupe': json['coupe'],
    'couleur': json['couleur'],
    'matiere': json['matiere'],
    'couleurs': json['couleurs'],
    'tailles': json['tailles'],
    'imageAsset': uploaded ? null : imageAsset,
    'image': uploaded ? await _loadImage(imageAsset) : null,
  }, id: json['id'] as int);
}

Future<CartItem> _lineFromJson(Map<String, dynamic> json) async {
  final imageAsset = json['imageAsset'] as String?;
  final printImage = json['printImage'] as String?;

  return CartItem(
    lineId: json['lineId'] as String,
    productId: json['productId'] as String,
    productName: json['productName'] as String,
    unitPrice: (json['unitPrice'] as num).toDouble(),
    category: json['category'] as String?,
    size: json['size'] as String?,
    color: json['color'] as String?,
    imageAsset: _isUploadedPath(imageAsset) ? null : imageAsset,
    productImage: await _loadImage(imageAsset),
    printText: json['printText'] as String?,
    printImage: await _loadImage(printImage),
    quantity: json['quantity'] as int,
  );
}

Future<ShopOrder> orderFromJson(Map<String, dynamic> json) async {
  final lines = (json['items'] as List).cast<Map<String, dynamic>>();
  final items = await Future.wait(lines.map(_lineFromJson));

  return ShopOrder(
    id: json['id'] as String,
    userId: json['userId'] as String?,
    client: json['client'] as String,
    telephone: json['telephone'] as String,
    adresse: json['adresse'] as String,
    date: DateTime.parse(json['date'] as String).toLocal(),
    statut: json['statut'] as String,
    items: items,
  );
}