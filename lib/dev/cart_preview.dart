import 'package:flutter/material.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/screens/cart/cart_screen.dart';
import 'package:projet_ecommerce/state/cart_controller.dart';
import 'package:projet_ecommerce/widgets/cart_button.dart';

void main() => runApp(const CartPreviewApp());

class CartPreviewApp extends StatelessWidget {
  const CartPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cart preview',
      theme: ThemeData(
        scaffoldBackgroundColor: cartBeige,
        colorScheme: ColorScheme.fromSeed(seedColor: cartAubergine),
        appBarTheme: const AppBarTheme(
          backgroundColor: cartBeige,
          foregroundColor: cartDarkPurple,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: cartAubergine,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      home: const CartTestPage(),
    );
  }
}

class CartTestPage extends StatelessWidget {
  const CartTestPage({super.key});

  // Temporary test data using Yasmine's actual products.
  static const List<CartItem> products = [
    CartItem(
      productId: 'preview-tshirt-classique',
      productName: 'T-shirt Classique',
      category: 'T-shirts',
      unitPrice: 99.0,
      size: 'M',
      color: 'Noir',
      imageAsset: 'assets/images/produits/T-shirt_classique.png',
      printText: 'Team Boutique',
    ),

    CartItem(
      productId: 'preview-tshirt-oversize',
      productName: 'T-shirt Oversize',
      category: 'T-shirts',
      unitPrice: 119.0,
      size: 'L',
      color: 'Lavande',
      imageAsset: 'assets/images/produits/T-shirt_oversize.png',
      printText: 'My Design',
    ),

    CartItem(
      productId: 'preview-mug-lavande',
      productName: 'Mug Lavande',
      category: 'Mugs',
      unitPrice: 49.0,
      color: 'Lavande',
      imageAsset: 'assets/images/produits/Mug_Lavande.webp',
      printText: 'Mon mug',
    ),

    CartItem(
      productId: 'preview-sac-noir',
      productName: 'Sac Noir',
      category: 'Sacs',
      unitPrice: 149.0,
      color: 'Noir',
      imageAsset: 'assets/images/produits/Sac_Noir.webp',
      printText: 'My Bag',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cart = CartController.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Test du panier',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [CartButton()],
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Nos produits',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: cartDarkPurple,
                ),
              ),

              const SizedBox(height: 16),

              ...products.map(
                (product) => Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          padding: const EdgeInsets.all(6),
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: cartBeige,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Image.asset(
                            product.imageAsset!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                                  Icons.image_outlined,
                                  color: cartDarkPurple,
                                ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.productName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: cartDarkPurple,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                product.category!,
                                style: const TextStyle(color: Colors.grey),
                              ),

                              if (product.size != null)
                                Text('Taille : ${product.size}'),

                              if (product.color != null)
                                Text('Couleur : ${product.color}'),

                              const SizedBox(height: 4),

                              Text(
                                formatPrice(product.unitPrice),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: cartAubergine,
                                ),
                              ),

                              const SizedBox(height: 8),

                              ElevatedButton(
                                onPressed: () {
                                  cart.add(product);

                                  ScaffoldMessenger.of(context)
                                      .hideCurrentSnackBar();

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      backgroundColor: cartAubergine,
                                      content: Text(
                                        '${product.productName} ajouté au panier',
                                      ),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                },
                                child: const Text('Ajouter au panier'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
