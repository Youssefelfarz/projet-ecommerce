import 'package:flutter/material.dart';
import '../../services/api_client.dart';
import 'detail_commande.dart';
import 'form_product.dart' show aubergine;
import '../../models/shop_order.dart';
import '../../state/order_controller.dart';

class ListeCommandes extends StatefulWidget {
  final OrderController? controller;

  const ListeCommandes({super.key, this.controller});

  @override
  State<ListeCommandes> createState() => _ListeCommandesState();
}

class _ListeCommandesState extends State<ListeCommandes> {
  OrderController get _controller =>
      widget.controller ?? OrderController.instance;
  @override
  void initState() {
    super.initState();
    _controller.loadFromServer(admin: true).catchError((_) {});
  }

  static const List<String> _filtres = ['Toutes', ...OrderStatus.values];

  String _filtre = 'Toutes';

  List<ShopOrder> get _visibles => _controller.ordersByStatus(_filtre);

  int _compte(String filtre) {
    return _controller.countByStatus(filtre);
  }

  Future<void> _ouvrir(ShopOrder commande) async {
    final maj = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailCommande(commande: commande.toMap()),
      ),
    );

    if (maj == null || !mounted) return;

    try {
      await _controller.updateStatusRemote(
        commande.id,
        maj['statut'] as String,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Statut mis à jour')));
    } on ApiException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Widget _carte(ShopOrder c) {
    const gras = TextStyle(fontWeight: FontWeight.bold, fontSize: 16);

    const gris = TextStyle(color: Colors.grey);

    final statut = c.statut;
    final total = c.total;

    final details = c.items
        .map((article) {
          return [
            article.productName,
            if (article.size != null) article.size!,
            if (article.color != null) article.color!,
            if (article.quantity > 1) 'x${article.quantity}',
          ].join(' • ');
        })
        .join('\n');

    return InkWell(
      onTap: () => _ouvrir(c),
      borderRadius: BorderRadius.circular(14),

      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    '${c.id} • ${c.client}',
                    style: gras,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  Text(details, style: gris),

                  const SizedBox(height: 2),

                  Text(formaterDate(c.date), style: gris),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,

              children: [
                Text(
                  '${total.toStringAsFixed(2)} MAD',
                  style: gras.copyWith(color: aubergine),
                ),

                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),

                  decoration: BoxDecoration(
                    color: couleurStatut(statut).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    statut,
                    style: TextStyle(
                      color: couleurStatut(statut),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Commandes')),

      body: ListenableBuilder(
        listenable: _controller,

        builder: (context, child) {
          final liste = _visibles;

          return Column(
            children: [
              SizedBox(
                height: 56,

                child: ListView(
                  scrollDirection: Axis.horizontal,

                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),

                  children: _filtres.map((f) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),

                      child: ChoiceChip(
                        label: Text('$f (${_compte(f)})'),

                        selected: _filtre == f,

                        selectedColor: aubergine.withValues(alpha: 0.2),

                        onSelected: (_) {
                          setState(() {
                            _filtre = f;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),

              Expanded(
                child: liste.isEmpty
                    ? const Center(child: Text('Aucune commande'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),

                        itemCount: liste.length,

                        itemBuilder: (context, i) {
                          return _carte(liste[i]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
