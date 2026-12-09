import 'package:flutter/material.dart';

const Color beige = Color(0xFFFBF4F1);
const Color purple = Color(0xFF493653);
const Color darkPurple = Color(0xFF493653);
const Color buttonPurple = Color(0xFF5E2750);

class HomePage extends StatelessWidget {
  static const List<String> productImages = [
    'assets/images/whiteshirt.png',
    'assets/images/whitemug.png',
    'assets/images/pinktop.png',
    'assets/images/bag.png',
    'assets/images/blackbag.png',
    'assets/images/blacktshirt.png',
    'assets/images/longsleeves.png',
    'assets/images/brownmug.png',
  ];

  static const List<String> productNames = [
    'T-shirt classique blanc',
    'Mug blanc',
    'T-shirt ajusté rose',
    'Sac beige',
    'Sac noir',
    'T-shirt oversize noir',
    'T-shirt manches longues blanc',
    'Mug marron',
  ];

  static const List<String> productPrices = [
    '99.00 MAD',
    '49.00 MAD',
    '99.00 MAD',
    '149.00 MAD',
    '149.00 MAD',
    '119.00 MAD',
    '129.00 MAD',
    '49.00 MAD',
  ];

  const HomePage({super.key});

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
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {},
          ),

          IconButton(icon: const Icon(Icons.person_outline), onPressed: () {}),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            TextField(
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
                  categoryItem('All'),
                  categoryItem('T-shirts'),
                  categoryItem('Mugs'),
                  categoryItem('Bags'),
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

            GridView.builder(
              shrinkWrap: true,

              physics: const NeverScrollableScrollPhysics(),

              itemCount: productImages.length,

              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.7,
              ),

              itemBuilder: (context, index) {
                return productCard(
                  productImages[index],
                  productNames[index],
                  productPrices[index],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget categoryItem(String name) {
    return Container(
      margin: const EdgeInsets.only(right: 10),

      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        name,
        style: const TextStyle(color: darkPurple, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget productCard(String imagePath, String productName, String price) {
    return Container(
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

                child: Image.asset(
                  imagePath,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),

            child: Text(
              productName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: darkPurple,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),

            child: Text(
              price,
              style: const TextStyle(
                color: buttonPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
