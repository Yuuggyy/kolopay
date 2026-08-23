import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import '../utils/theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final c = await DatabaseService.createOrGetCustomer(
      nomComplet: _nomCtrl.text.trim(),
      telephone: _telCtrl.text.trim(),
    );
    setState(() => _loading = false);
    if (mounted) Navigator.pop(context, c);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Column(
                  children: [
                    Icon(Icons.savings, size: 64, color: KoloTheme.primary),
                    const SizedBox(height: 12),
                    const Text('KoloPay', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: KoloTheme.primary)),
                    Text('Achetez petit à petit', style: TextStyle(fontSize: 14, color: KoloTheme.textGrey)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _nomCtrl,
                decoration: const InputDecoration(labelText: 'Nom complet', prefixIcon: Icon(Icons.person_outline)),
                validator: (v) => v == null || v.isEmpty ? 'Entrez votre nom' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Numéro de téléphone', prefixIcon: Icon(Icons.phone_outlined), hintText: '+243...'),
                validator: (v) => v == null || v.isEmpty ? 'Entrez votre numéro' : null,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Commencer'),
                ),
              ),
              const SizedBox(height: 16),
              Text('En continuant, vous acceptez de payer petit à petit. Zéro dette, zéro intérêt.',
                style: TextStyle(fontSize: 12, color: KoloTheme.textGrey)),
            ],
          ),
        ),
      ),
    );
  }
}
