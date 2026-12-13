import 'package:flutter/material.dart';
import 'package:projet_ecommerce/models/cart_item.dart';
import 'package:projet_ecommerce/models/shop_order.dart';
import 'package:projet_ecommerce/state/cart_controller.dart';
import 'package:projet_ecommerce/state/order_controller.dart';
import 'package:projet_ecommerce/theme/shop_theme.dart';
import 'package:projet_ecommerce/state/auth_controller.dart';
import 'package:projet_ecommerce/services/api_client.dart';

class CheckoutScreen extends StatefulWidget {
  final CartController controller;
  final OrderController? orderController;

  const CheckoutScreen({
    super.key,
    required this.controller,
    this.orderController,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  ShopOrder? _confirmedOrder;
  bool _submitting = false;

  CartController get _cart => widget.controller;
  OrderController get _orders =>
      widget.orderController ?? OrderController.instance;
  @override
  void initState() {
    super.initState();

    final user = AuthController.instance.currentUser;

    if (user != null && user.isClient) {
      _nameController.text = user.nom;
      _phoneController.text = user.telephone;
      _addressController.text = user.adresse;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String? _requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ce champ est obligatoire';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final requiredError = _requiredField(value);
    if (requiredError != null) return requiredError;

    final phone = value!.trim().replaceAll(RegExp(r'[\s().-]'), '');
    if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(phone)) {
      return 'Entrez un numéro de téléphone valide';
    }
    return null;
  }

  Future<void> _confirmOrder() async {
    if (_submitting || _confirmedOrder != null || _cart.isEmpty) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final user = AuthController.instance.currentUser;

    if (user == null || !user.isClient) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez vous connecter avec un compte client.'),
        ),
      );

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _submitting = true);

    try {
      final order = await _orders.placeOrderRemote(
        client: _nameController.text,
        telephone: _phoneController.text,
        adresse: _addressController.text,
        items: _cart.items,
      );

      if (!mounted) return;

      setState(() => _confirmedOrder = order);

      _cart.clear();
    } on ApiException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  InputDecoration _decoration(String label, IconData icon, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: cartDarkPurple),
      filled: true,
      fillColor: cartBeige,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0D6DB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: cartAubergine, width: 1.5),
      ),
      floatingLabelStyle: const TextStyle(color: cartAubergine),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: cartDarkPurple,
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _primaryButton(String label, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: cartAubergine,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = _confirmedOrder;
    return Scaffold(
      backgroundColor: cartBeige,
      appBar: AppBar(
        backgroundColor: cartBeige,
        foregroundColor: cartDarkPurple,
        elevation: 0,
        title: Text(
          order == null ? 'Validation de commande' : 'Commande confirmée',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: order != null
                ? _buildConfirmation(order)
                : ListenableBuilder(
                    listenable: _cart,
                    builder: (context, child) {
                      if (_cart.isEmpty) {
                        return const Center(
                          child: Text('Votre panier est vide'),
                        );
                      }
                      return _buildCheckout();
                    },
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckout() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('Informations de livraison', [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: _decoration(
                'Nom complet',
                Icons.person_outline,
                'Votre nom et prénom',
              ),
              validator: _requiredField,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: _decoration(
                'Téléphone',
                Icons.phone_outlined,
                '06 12 34 56 78',
              ),
              validator: _validatePhone,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _addressController,
              keyboardType: TextInputType.streetAddress,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 3,
              autofillHints: const [AutofillHints.fullStreetAddress],
              decoration: _decoration(
                'Adresse de livraison',
                Icons.location_on_outlined,
                'Rue, quartier, ville',
              ),
              validator: _requiredField,
            ),
          ]),
          const SizedBox(height: 16),
          _section('Récapitulatif de la commande', [
            for (final item in _cart.items) ...[
              _CheckoutItem(item: item),
              const Divider(height: 24),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Total (${_cart.unitCount} article(s))',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: cartDarkPurple,
                    ),
                  ),
                ),
                Text(
                  formatPrice(_cart.total),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: cartAubergine,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _primaryButton('Confirmer la commande', _confirmOrder),
          ]),
        ],
      ),
    );
  }

  Widget _buildConfirmation(ShopOrder order) {
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(16),
      children: [
        _section('Merci pour votre commande !', [
          const Center(
            child: Icon(
              Icons.check_circle_outline,
              size: 72,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 16),
          Text('Référence : ${order.id}'),
          const SizedBox(height: 8),
          Text('Client : ${order.client}'),
          const SizedBox(height: 8),
          Text(
            'Statut : ${order.statut}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: cartAubergine,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Total : ${formatPrice(order.total)}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: cartAubergine,
            ),
          ),
          const SizedBox(height: 12),
          const Text('Commande enregistrée pour cette session de test.'),
          const SizedBox(height: 20),
          _primaryButton(
            'Continuer mes achats',
            () => Navigator.pop(context, true),
          ),
        ]),
      ],
    );
  }
}

class _CheckoutItem extends StatelessWidget {
  final CartItem item;
  const _CheckoutItem({required this.item});

  Widget _picture() {
    const fallback = Icon(Icons.image_outlined, color: cartDarkPurple);
    Widget assetPicture() {
      final path = item.imageAsset;
      if (path == null || path.isEmpty) return fallback;
      return Image.asset(
        path,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }

    final bytes = item.productImage;
    return bytes == null
        ? assetPicture()
        : Image.memory(
            bytes,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => assetPicture(),
          );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 80,
          height: 80,
          padding: const EdgeInsets.all(5),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: cartBeige,
            borderRadius: BorderRadius.circular(12),
          ),
          child: _picture(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.productName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: cartDarkPurple,
                ),
              ),
              if (item.category != null) Text(item.category!),
              if (item.size != null) Text('Taille : ${item.size}'),
              if (item.color != null) Text('Couleur : ${item.color}'),
              if (item.hasPrintText) Text('Texte : ${item.printText!.trim()}'),
              if (item.hasPrintImage) ...[
                const SizedBox(height: 4),
                const Text('Image à imprimer :'),
                Image.memory(
                  item.printImage!,
                  width: 50,
                  height: 50,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image_outlined),
                ),
              ],
              const SizedBox(height: 4),
              Text('${item.quantity} × ${formatPrice(item.unitPrice)}'),
              Text(
                formatPrice(item.subtotal),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: cartAubergine,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
