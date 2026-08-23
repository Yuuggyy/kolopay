import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import '../utils/theme.dart';

class PaymentScreen extends StatefulWidget {
  final PaymentPlan plan;
  final Product product;
  const PaymentScreen({super.key, required this.plan, required this.product});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _operateur = 'mpesa';
  double _montant = 0;
  bool _processing = false;
  bool _success = false;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _montant = widget.plan.montantVersementUsd > 0 ? widget.plan.montantVersementUsd : widget.product.prixUsd / 30;
  }

  Future<void> _pay() async {
    setState(() => _processing = true);
    await Future.delayed(const Duration(seconds: 2)); // simulate Mobile Money
    final result = await DatabaseService.makePayment(
      planId: widget.plan.id,
      montantUsd: _montant,
      operateur: _operateur,
    );
    setState(() {
      _result = result;
      _success = result['success'] == true;
      _processing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reste = (widget.plan.montantTotalUsd - widget.plan.montantPayeUsd);
    final pourcent = widget.plan.montantTotalUsd > 0
      ? (widget.plan.montantPayeUsd / widget.plan.montantTotalUsd) * 100 : 0.0;
    return Scaffold(
      appBar: AppBar(title: const Text('Versement')),
      body: _success && _result != null
        ? _successScreen()
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)],
                  ),
                  child: Column(
                    children: [
                      Text(widget.product.nom, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: pourcent / 100,
                        backgroundColor: Colors.grey.shade200,
                        color: KoloTheme.primary,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${widget.plan.montantPayeUsd.toStringAsFixed(0)} \$ payé',
                            style: TextStyle(fontSize: 12, color: KoloTheme.primary, fontWeight: FontWeight.w600)),
                          Text('${reste.toStringAsFixed(0)} \$ restant',
                            style: const TextStyle(fontSize: 12, color: KoloTheme.textGrey)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${pourcent.toStringAsFixed(1)}% complété',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: KoloTheme.primary)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Montant
                const Text('Montant du versement', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    prefixText: '\$ ',
                    suffixText: 'USD',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  controller: TextEditingController(text: _montant.toStringAsFixed(2)),
                  onChanged: (v) => _montant = double.tryParse(v) ?? _montant,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton(onPressed: () => setState(() => _montant = widget.plan.montantVersementUsd), child: Text('Versement suggéré: ${widget.plan.montantVersementUsd.toStringAsFixed(2)} \$')),
                  ],
                ),
                const SizedBox(height: 16),
                // Opérateur
                const Text('Méthode de paiement', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                ...[
                  ('mpesa', 'M-Pesa (Vodacom)', Icons.phone_iphone, Colors.red),
                  ('airtel_money', 'Airtel Money', Icons.phone_iphone, Colors.red.shade400),
                  ('orange_money', 'Orange Money', Icons.phone_iphone, Colors.orange),
                ].map((o) => RadioListTile<String>(
                  value: o.$1,
                  groupValue: _operateur,
                  onChanged: (v) => setState(() => _operateur = v!),
                  title: Text(o.$2),
                  leading: Icon(o.$3, color: o.$4),
                )),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _processing ? null : _pay,
                    icon: _processing
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.payment),
                    label: Text(_processing ? 'Traitement...' : 'Payer ${_montant.toStringAsFixed(2)} \$'),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _successScreen() {
    final complete = _result?['statut_plan'] == 'complete';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(complete ? Icons.celebration : Icons.check_circle,
              size: 80, color: complete ? Colors.orange : KoloTheme.success),
            const SizedBox(height: 16),
            Text(complete ? 'Paiement complet!' : 'Versement réussi!',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              complete
                ? 'Félicitations! Vous avez fini de payer. Récupérez votre article chez ${widget.plan.merchantNom}.'
                : 'Vous avez payé ${_result?['montant_paye_total']} \$ sur ${widget.plan.montantTotalUsd.toStringAsFixed(0)} \$',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: KoloTheme.textGrey),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                child: const Text('Retour à l\'accueil'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
