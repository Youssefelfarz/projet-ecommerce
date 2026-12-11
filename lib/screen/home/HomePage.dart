import 'package:flutter/material.dart';
import 'package:projet_ecommerce/models/produit.dart';
import 'package:projet_ecommerce/state/product_controller.dart';
import 'package:projet_ecommerce/pages/details_produits.dart';
import 'package:projet_ecommerce/pages/profil_utilisateur.dart';
import 'package:projet_ecommerce/widgets/cart_button.dart';
import 'package:projet_ecommerce/theme/shop_theme.dart';

const Color beige = Color(0xFFFBF4F1);
const Color purple = Color(0xFF493653);
const Color darkPurple = Color(0xFF493653);
const Color buttonPurple = Color(0xFF5E2750);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ProductController _controller = ProductController.instance;

  String _categorie = 'Tout';
  String _recherche = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,

      appBar: AppBar(
        backgroundColor: beige,
        foregroundColor: darkPurple,
        elevation: 0,

        title: const Text(
          'Home',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          const CartButton(),

          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfilUtilisateur(),
                ),
              );
            },
          ),
        ],
      ),

      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, child) {
          final produits = _controller.filterProducts(
            categorie: _categorie,
            recherche: _recherche,
            availableOnly: true,
          );

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                TextField(
                  onChanged: (value) {
                    setState(() {
                      _recherche = value;
                    });
                  },

                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search, color: purple),

                    filled: true,
                    fillColor: Colors.white,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),

                  decoration: BoxDecoration(
                    color: buttonPurple,
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        'Discover our products',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      SizedBox(height: 8),

                      Text(
                        'Find something you love.',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),

                const SizedBox(height: 15),

                SizedBox(
                  height: 45,

                  child: ListView(
                    scrollDirection: Axis.horizontal,

                    children: [
                      categoryItem('All', 'Tout'),
                      categoryItem('T-shirts', 'T-shirts'),
                      categoryItem('Mugs', 'Mugs'),
                      categoryItem('Bags', 'Sacs'),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Popular Products',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: darkPurple,
                  ),
                ),

                const SizedBox(height: 15),

                if (produits.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(
                      child: Text(
                        'No products found.',
                        style: TextStyle(color: darkPurple),
                      ),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,

                    physics: const NeverScrollableScrollPhysics(),

                    itemCount: produits.length,

                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.7,
                        ),

                    itemBuilder: (context, index) {
                      return productCard(produits[index]);
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget categoryItem(String name, String categorie) {
    final selected = _categorie == categorie;

    return GestureDetector(
      onTap: () {
        setState(() {
          _categorie = categorie;
        });
      },

      child: Container(
        margin: const EdgeInsets.only(right: 10),

        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),

        decoration: BoxDecoration(
          color: selected ? buttonPurple : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),

        child: Text(
          name,
          style: TextStyle(
            color: selected ? Colors.white : darkPurple,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget productImage(Produit produit) {
    const fallback = Center(
      child: Icon(Icons.image_outlined, size: 40, color: darkPurple),
    );

    Widget assetImage() {
      if (produit.image.isEmpty) {
        return fallback;
      }

      return Image.asset(
        produit.image,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }

    if (produit.imageBytes != null) {
      return Image.memory(
        produit.imageBytes!,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => assetImage(),
      );
    }

    return assetImage();
  }

  Widget productCard(Produit produit) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailsProduits(produit: produit),
          ),
        );
      },

      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Expanded(
              child: Container(
                width: double.infinity,

                margin: const EdgeInsets.all(8),

                decoration: BoxDecoration(
                  color: beige,
                  borderRadius: BorderRadius.circular(12),
                ),

                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),

                  child: productImage(produit),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),

              child: Text(
                produit.nom,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: darkPurple,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),

              child: Text(
                formatPrice(produit.prix),
                style: const TextStyle(
                  color: buttonPurple,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
