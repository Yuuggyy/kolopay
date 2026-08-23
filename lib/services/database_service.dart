import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class DatabaseService {
  static const _mockKey = 'kolopay_mock_data';
  static Map<String, dynamic>? _mockData;

  static Future<Map<String, dynamic>> _loadMock() async {
    if (_mockData != null) return _mockData!;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mockKey);
    if (raw != null) {
      _mockData = jsonDecode(raw);
    } else {
      _mockData = _seedMockData();
      await prefs.setString(_mockKey, jsonEncode(_mockData));
    }
    return _mockData!;
  }

  static Future<void> _saveMock() async {
    if (_mockData == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_mockKey, jsonEncode(_mockData));
  }

  static Future<List<Category>> getCategories() async {
    final data = await _loadMock();
    final cats = (data['categories'] as List).map((e) => Category.fromJson(e as Map<String,dynamic>)).toList();
    cats.sort((a, b) => a.ordre.compareTo(b.ordre));
    return cats;
  }

  static Future<List<Product>> getProducts({String? categoryId}) async {
    final data = await _loadMock();
    var products = (data['products'] as List).map((e) => Product.fromJson(e as Map<String,dynamic>)).toList();
    if (categoryId != null && categoryId.isNotEmpty) {
      products = products.where((p) => p.categoryId == categoryId).toList();
    }
    return products;
  }

  static Future<Product?> getProduct(String id) async {
    final products = await getProducts();
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  static Future<Customer?> getCurrentCustomer() async {
    final data = await _loadMock();
    final customers = data['customers'] as List;
    if (customers.isEmpty) return null;
    return Customer.fromJson(customers.first as Map<String,dynamic>);
  }

  static Future<Customer> createOrGetCustomer({required String nomComplet, required String telephone}) async {
    final data = await _loadMock();
    final customers = data['customers'] as List;
    for (final c in customers) {
      if (c['telephone'] == telephone) return Customer.fromJson(c as Map<String,dynamic>);
    }
    final newCustomer = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'nom_complet': nomComplet,
      'telephone': telephone,
      'statut_kyc': 'non_verifie',
    };
    customers.add(newCustomer);
    await _saveMock();
    return Customer.fromJson(newCustomer);
  }

  static Future<List<PaymentPlan>> getCustomerPlans(String customerId) async {
    final data = await _loadMock();
    final plans = (data['payment_plans'] as List)
      .where((p) => (p as Map<String,dynamic>)['customer_id'] == customerId)
      .map((e) {
        final plan = Map<String,dynamic>.from(e as Map<String,dynamic>);
        final products = data['products'] as List;
        final merchants = data['merchants'] as List;
        Map<String,dynamic>? product;
        Map<String,dynamic>? merchant;
        for (final p in products) {
          if ((p as Map<String,dynamic>)['id'] == plan['product_id']) { product = p; break; }
        }
        for (final m in merchants) {
          if ((m as Map<String,dynamic>)['id'] == plan['merchant_id']) { merchant = m; break; }
        }
        plan['produit_nom'] = product?['nom'] ?? '';
        plan['produit_image'] = product?['image_url'] ?? '';
        plan['merchant_nom'] = merchant?['nom_boutique'] ?? '';
        final total = (plan['montant_total_usd'] ?? 0).toDouble();
        final paye = (plan['montant_paye_usd'] ?? 0).toDouble();
        plan['reste_usd'] = total - paye;
        plan['pourcentage_complete'] = total > 0 ? (paye / total) * 100 : 0.0;
        return PaymentPlan.fromJson(plan);
      }).toList();
    return plans;
  }

  static Future<PaymentPlan> createPlan({
    required String customerId,
    required String productId,
    required String merchantId,
    required double montantTotalUsd,
    required String frequence,
    required double montantVersementUsd,
    required int nombreVersementsPrevus,
  }) async {
    final data = await _loadMock();
    final plan = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'customer_id': customerId,
      'product_id': productId,
      'merchant_id': merchantId,
      'montant_total_usd': montantTotalUsd,
      'montant_paye_usd': 0.0,
      'frequence': frequence,
      'montant_versement_usd': montantVersementUsd,
      'nombre_versements_prevus': nombreVersementsPrevus,
      'nombre_versements_effectues': 0,
      'statut': 'actif',
      'date_debut': DateTime.now().toIso8601String(),
    };
    (data['payment_plans'] as List).add(plan);
    await _saveMock();
    return PaymentPlan(
      id: plan['id'], customerId: customerId, productId: productId, merchantId: merchantId,
      montantTotalUsd: montantTotalUsd, resteUsd: montantTotalUsd, pourcentage: 0,
      frequence: frequence, montantVersementUsd: montantVersementUsd,
      nombreVersementsPrevus: nombreVersementsPrevus, dateDebut: DateTime.now(),
    );
  }

  static Future<Map<String, dynamic>> makePayment({
    required String planId,
    required double montantUsd,
    String operateur = 'mpesa',
  }) async {
    final data = await _loadMock();
    final plans = data['payment_plans'] as List;
    int planIdx = -1;
    for (int i = 0; i < plans.length; i++) {
      if ((plans[i] as Map<String,dynamic>)['id'] == planId) { planIdx = i; break; }
    }
    if (planIdx == -1) return {'success': false, 'error': 'Plan introuvable'};
    final plan = plans[planIdx] as Map<String,dynamic>;
    final nouveauPaye = (plan['montant_paye_usd'] ?? 0).toDouble() + montantUsd;
    final total = (plan['montant_total_usd'] ?? 0).toDouble();
    final pourcent = total > 0 ? (nouveauPaye / total) * 100 : 0.0;
    final statut = nouveauPaye >= total ? 'complete' : 'actif';
    plan['montant_paye_usd'] = nouveauPaye;
    plan['nombre_versements_effectues'] = (plan['nombre_versements_effectues'] ?? 0) + 1;
    plan['statut'] = statut;

    final payment = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'plan_id': planId,
      'customer_id': plan['customer_id'],
      'merchant_id': plan['merchant_id'],
      'montant_usd': montantUsd,
      'operateur': operateur,
      'statut': 'reussi',
      'created_at': DateTime.now().toIso8601String(),
    };
    (data['payments'] as List).add(payment);

    final notif = {
      'id': DateTime.now().millisecondsSinceEpoch.toString() + 'n',
      'customer_id': plan['customer_id'],
      'type': statut == 'complete' ? 'plan_complete' : 'paiement_recu',
      'titre': statut == 'complete' ? 'Paiement complete!' : 'Versement recu',
      'message': statut == 'complete'
        ? 'Félicitations! Vous avez fini de payer. Récupérez votre article.'
        : 'Versement de $montantUsd USD recu. Total: $nouveauPaye / $total USD',
      'lu': false,
      'created_at': DateTime.now().toIso8601String(),
    };
    (data['notifications'] as List).add(notif);
    await _saveMock();
    return {
      'success': true,
      'montant_paye_total': nouveauPaye,
      'reste': total - nouveauPaye,
      'pourcentage': pourcent,
      'statut_plan': statut,
    };
  }

  static Future<List<AppNotification>> getNotifications(String customerId) async {
    final data = await _loadMock();
    final notifs = (data['notifications'] as List)
      .where((n) => (n as Map<String,dynamic>)['customer_id'] == customerId)
      .map((e) => AppNotification.fromJson(e as Map<String,dynamic>)).toList();
    notifs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return notifs;
  }

  static Map<String, dynamic> _seedMockData() {
    return {
      'categories': [
        {'id': 'c1', 'nom': 'Électroménager', 'emoji': '❄️', 'ordre': 1},
        {'id': 'c2', 'nom': 'Téléphones', 'emoji': '📱', 'ordre': 2},
        {'id': 'c3', 'nom': 'Motos', 'emoji': '🏍️', 'ordre': 3},
        {'id': 'c4', 'nom': 'Électronique', 'emoji': '📺', 'ordre': 5},
        {'id': 'c5', 'nom': 'Groupes Électrogènes', 'emoji': '⚡', 'ordre': 6},
      ],
      'merchants': [
        {'id': 'm1', 'nom_boutique': 'Congo Electra', 'telephone': '+243890000001', 'adresse': 'Av. Kasa Vubu, Ngaba', 'commune': 'Ngaba', 'statut': 'actif', 'commission_pct': 3.0},
        {'id': 'm2', 'nom_boutique': 'TechStore Kin', 'telephone': '+243890000002', 'adresse': 'Blvd. du 30 Juin, Gombe', 'commune': 'Gombe', 'statut': 'actif', 'commission_pct': 4.0},
        {'id': 'm3', 'nom_boutique': 'Moto Plus KIN', 'telephone': '+243890000003', 'adresse': 'Av. Lumumba, Limete', 'commune': 'Limete', 'statut': 'actif', 'commission_pct': 3.5},
        {'id': 'm4', 'nom_boutique': 'Gen Power RDC', 'telephone': '+243890000004', 'adresse': 'Av. de la Justice, Matonge', 'commune': 'Kalamu', 'statut': 'actif', 'commission_pct': 3.0},
      ],
      'products': [
        {'id': 'p1', 'merchant_id': 'm1', 'category_id': 'c1', 'nom': 'Congélateur 200L', 'description': 'Congélateur horizontal 200 litres, idéal pour boissons et conservation', 'prix_usd': 450.0, 'image_url': '', 'stock': 5, 'statut': 'actif', 'duree_max_jours': 180},
        {'id': 'p2', 'merchant_id': 'm1', 'category_id': 'c1', 'nom': 'Cuisinière 4 feux', 'description': 'Cuisinière à gaz 4 feux avec four', 'prix_usd': 320.0, 'image_url': '', 'stock': 3, 'statut': 'actif', 'duree_max_jours': 120},
        {'id': 'p3', 'merchant_id': 'm1', 'category_id': 'c1', 'nom': 'Réfrigérateur 350L', 'description': 'Réfrigérateur combiné 350 litres No Frost', 'prix_usd': 580.0, 'image_url': '', 'stock': 4, 'statut': 'actif', 'duree_max_jours': 365},
        {'id': 'p4', 'merchant_id': 'm2', 'category_id': 'c2', 'nom': 'Tecno Camon 30', 'description': 'Smartphone 8GB RAM, 256GB, 5000mAh', 'prix_usd': 180.0, 'image_url': '', 'stock': 15, 'statut': 'actif', 'duree_max_jours': 90},
        {'id': 'p5', 'merchant_id': 'm2', 'category_id': 'c2', 'nom': 'Samsung A15', 'description': 'Samsung Galaxy A15, 4GB RAM, 128GB', 'prix_usd': 220.0, 'image_url': '', 'stock': 10, 'statut': 'actif', 'duree_max_jours': 90},
        {'id': 'p6', 'merchant_id': 'm2', 'category_id': 'c4', 'nom': 'TV LED 43"', 'description': 'Téléviseur LED 43 pouces Full HD', 'prix_usd': 280.0, 'image_url': '', 'stock': 6, 'statut': 'actif', 'duree_max_jours': 120},
        {'id': 'p7', 'merchant_id': 'm3', 'category_id': 'c3', 'nom': 'Moto Bajaj Boxer 150', 'description': 'Moto Bajaj Boxer 150cc, neuve', 'prix_usd': 1200.0, 'image_url': '', 'stock': 2, 'statut': 'actif', 'duree_max_jours': 365},
        {'id': 'p8', 'merchant_id': 'm3', 'category_id': 'c3', 'nom': 'Moto Jialing 125', 'description': 'Moto Jialing 125cc, neuve', 'prix_usd': 850.0, 'image_url': '', 'stock': 3, 'statut': 'actif', 'duree_max_jours': 365},
        {'id': 'p9', 'merchant_id': 'm4', 'category_id': 'c5', 'nom': 'Groupe Électrogène 2.5kW', 'description': 'Générateur essence 2500W', 'prix_usd': 380.0, 'image_url': '', 'stock': 4, 'statut': 'actif', 'duree_max_jours': 180},
        {'id': 'p10', 'merchant_id': 'm4', 'category_id': 'c5', 'nom': 'Groupe Électrogène 5kW', 'description': 'Générateur essence 5000W, démarrage électrique', 'prix_usd': 650.0, 'image_url': '', 'stock': 2, 'statut': 'actif', 'duree_max_jours': 365},
      ],
      'customers': [],
      'payment_plans': [],
      'payments': [],
      'notifications': [],
    };
  }
}
