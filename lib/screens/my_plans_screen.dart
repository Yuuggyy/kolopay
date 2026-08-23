import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import '../utils/theme.dart';
import 'auth_screen.dart';
import 'payment_screen.dart';

class MyPlansScreen extends StatefulWidget {
  final Customer? customer;
  final Function(Customer) onCustomerCreated;
  const MyPlansScreen({super.key, this.customer, required this.onCustomerCreated});
  @override
  State<MyPlansScreen> createState() => _MyPlansScreenState();
}

class _MyPlansScreenState extends State<MyPlansScreen> {
  List<PaymentPlan> _plans = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPlans();
  }

  Future<void> _loadPlans() async {
    if (widget.customer == null) { setState(() => _loading = false); return; }
    final plans = await DatabaseService.getCustomerPlans(widget.customer!.id);
    setState(() { _plans = plans; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes plans')),
      body: widget.customer == null
        ? _authPrompt()
        : _loading
          ? const Center(child: CircularProgressIndicator())
          : _plans.isEmpty
            ? _emptyState()
            : RefreshIndicator(
                onRefresh: _loadPlans,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _plans.length,
                  itemBuilder: (ctx, i) => _planCard(_plans[i]),
                ),
              ),
    );
  }

  Widget _authPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.savings_outlined, size: 64, color: KoloTheme.primaryLight),
            const SizedBox(height: 16),
            const Text('Connectez-vous pour voir vos plans', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                final c = await Navigator.push<Customer>(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
                if (c != null) { widget.onCustomerCreated(c); setState(() => _loading = true); _loadPlans(); }
              },
              child: const Text('Se connecter'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.savings_outlined, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Aucun plan actif', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            const Text('Allez dans la boutique pour commencer à épargner', style: TextStyle(fontSize: 13, color: KoloTheme.textGrey)),
          ],
        ),
      ),
    );
  }

  Widget _planCard(PaymentPlan p) {
    final reste = p.montantTotalUsd - p.montantPayeUsd;
    final isComplete = p.statut == 'complete';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(p.produitNom, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isComplete ? KoloTheme.success.withValues(alpha: 0.1) : KoloTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isComplete ? 'Complet' : '${p.pourcentage.toStringAsFixed(0)}%',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                      color: isComplete ? KoloTheme.success : KoloTheme.primary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(p.merchantNom, style: TextStyle(fontSize: 12, color: KoloTheme.textGrey)),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: p.pourcentage / 100,
              backgroundColor: Colors.grey.shade200,
              color: isComplete ? KoloTheme.success : KoloTheme.primary,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${p.montantPayeUsd.toStringAsFixed(0)} \$ / ${p.montantTotalUsd.toStringAsFixed(0)} \$',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                Text('Reste: ${reste.toStringAsFixed(0)} \$', style: TextStyle(fontSize: 12, color: KoloTheme.textGrey)),
              ],
            ),
            const SizedBox(height: 4),
            Text('${p.nombreVersementsEffectues}/${p.nombreVersementsPrevus} versements',
              style: TextStyle(fontSize: 12, color: KoloTheme.textGrey)),
            if (!isComplete) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final product = await DatabaseService.getProduct(p.productId);
                    if (!mounted || product == null) return;
                    Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen(plan: p, product: product)))
                      .then((_) => _loadPlans());
                  },
                  icon: const Icon(Icons.payment),
                  label: const Text('Faire un versement'),
                ),
              ),
            ],
            if (isComplete) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: KoloTheme.success.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: KoloTheme.success, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Récupérez votre article chez ${p.merchantNom}',
                      style: TextStyle(fontSize: 12, color: KoloTheme.success, fontWeight: FontWeight.w600))),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
