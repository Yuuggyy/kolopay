import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import '../utils/theme.dart';
import 'payment_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final Customer customer;
  const ProductDetailScreen({super.key, required this.product, required this.customer});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String _frequence = 'quotidien';
  int _duree = 30; // jours
  double _prixCdf = 0;

  @override
  void initState() {
    super.initState();
    _prixCdf = widget.product.prixUsd * 2800;
  }

  double get _versement {
    switch (_frequence) {
      case 'quotidien': return widget.product.prixUsd / _duree;
      case 'hebdomadaire': return widget.product.prixUsd / (_duree / 7);
      case 'mensuel': return widget.product.prixUsd / (_duree / 30);
      default: return widget.product.prixUsd / _duree;
    }
  }

  int get _nombreVersements {
    switch (_frequence) {
      case 'quotidien': return _duree;
      case 'hebdomadaire': return (_duree / 7).round();
      case 'mensuel': return (_duree / 30).round();
      default: return _duree;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Scaffold(
      appBar: AppBar(title: const Text('Détails du produit')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Container(
              width: double.infinity,
              height: 220,
              decoration: BoxDecoration(
                color: KoloTheme.bgLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: p.imageUrl.isNotEmpty
                ? ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(p.imageUrl, fit: BoxFit.cover))
                : const Icon(Icons.inventory_2, size: 80, color: KoloTheme.primaryLight),
            ),
            const SizedBox(height: 20),
            // Nom + prix
            Text(p.nom, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${p.prixUsd.toStringAsFixed(0)} \$',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: KoloTheme.primary)),
                const SizedBox(width: 8),
                Text('~${_prixCdf.toStringAsFixed(0)} CDF',
                  style: const TextStyle(fontSize: 14, color: KoloTheme.textGrey)),
              ],
            ),
            if (p.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(p.description, style: TextStyle(fontSize: 14, color: KoloTheme.textGrey, height: 1.4)),
            ],
            const SizedBox(height: 24),
            // Plan calculator
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: KoloTheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: KoloTheme.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Calculez votre plan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: KoloTheme.primary)),
                  const SizedBox(height: 16),
                  // Fréquence
                  const Text('Fréquence de paiement', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _freqChip('Quotidien', 'quotidien'),
                      _freqChip('Hebdomadaire', 'hebdomadaire'),
                      _freqChip('Mensuel', 'mensuel'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Durée slider
                  Text('Durée: $_duree jours', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  Slider(
                    value: _duree.toDouble(),
                    min: 7, max: p.dureeMaxJours.toDouble(),
                    divisions: (p.dureeMaxJours / 7).round(),
                    onChanged: (v) => setState(() => _duree = v.round()),
                    activeColor: KoloTheme.primary,
                  ),
                  const SizedBox(height: 8),
                  // Récap
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Versement:', style: TextStyle(fontSize: 14)),
                      Text('${_versement.toStringAsFixed(2)} \$',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: KoloTheme.primary)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Nombre de versements:', style: TextStyle(fontSize: 14)),
                      Text('$_nombreVersements',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total à payer:', style: TextStyle(fontSize: 14)),
                      Text('${p.prixUsd.toStringAsFixed(0)} \$',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final plan = await DatabaseService.createPlan(
                    customerId: widget.customer.id,
                    productId: p.id,
                    merchantId: p.merchantId,
                    montantTotalUsd: p.prixUsd,
                    frequence: _frequence,
                    montantVersementUsd: _versement,
                    nombreVersementsPrevus: _nombreVersements,
                  );
                  if (!mounted) return;
                  Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => PaymentScreen(plan: plan, product: p)));
                },
                icon: const Icon(Icons.savings),
                label: const Text('Commencer à épargner'),
              ),
            ),
            const SizedBox(height: 16),
            // Info box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange.shade700, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Vous ne recevez l\'article qu\'après avoir payé la totalité. Zéro dette, zéro intérêt.',
                      style: TextStyle(fontSize: 12, color: Colors.orange.shade900)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _freqChip(String label, String value) {
    final selected = _frequence == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _frequence = value),
      selectedColor: KoloTheme.primary,
      labelStyle: TextStyle(color: selected ? Colors.white : KoloTheme.textDark, fontWeight: FontWeight.w600),
    );
  }
}
