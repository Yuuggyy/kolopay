// ═══════════════════════════════════════════════
// KOLOPAY — Models
// ═══════════════════════════════════════════════

class Category {
  final String id;
  final String nom;
  final String emoji;
  final int ordre;
  Category({required this.id, required this.nom, this.emoji = '📦', this.ordre = 0});
  factory Category.fromJson(Map<String, dynamic> j) => Category(
    id: j['id'] ?? '', nom: j['nom'] ?? '', emoji: j['emoji'] ?? '📦', ordre: j['ordre'] ?? 0,
  );
}

class Product {
  final String id;
  final String merchantId;
  final String categoryId;
  final String nom;
  final String description;
  final double prixUsd;
  final double prixCdf;
  final String imageUrl;
  final int stock;
  final int dureeMaxJours;
  final String statut;
  final String? merchantNom;
  Product({required this.id, required this.merchantId, this.categoryId = '', required this.nom,
    this.description = '', required this.prixUsd, this.prixCdf = 0, this.imageUrl = '',
    this.stock = 1, this.dureeMaxJours = 365, this.statut = 'actif', this.merchantNom});
  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'] ?? '', merchantId: j['merchant_id'] ?? '', categoryId: j['category_id'] ?? '',
    nom: j['nom'] ?? '', description: j['description'] ?? '', prixUsd: (j['prix_usd'] ?? 0).toDouble(),
    prixCdf: (j['prix_cdf'] ?? 0).toDouble(), imageUrl: j['image_url'] ?? '',
    stock: j['stock'] ?? 1, dureeMaxJours: j['duree_max_jours'] ?? 365,
    statut: j['statut'] ?? 'actif', merchantNom: j['merchant_nom'],
  );
}

class Customer {
  final String id;
  final String nomComplet;
  final String telephone;
  final String pieceIdentite;
  final String typePiece;
  final String adresse;
  final String commune;
  final String statutKyc;
  Customer({required this.id, required this.nomComplet, required this.telephone,
    this.pieceIdentite = '', this.typePiece = 'carte_identite',
    this.adresse = '', this.commune = '', this.statutKyc = 'non_verifie'});
  factory Customer.fromJson(Map<String, dynamic> j) => Customer(
    id: j['id'] ?? '', nomComplet: j['nom_complet'] ?? '', telephone: j['telephone'] ?? '',
    pieceIdentite: j['piece_identite'] ?? '', typePiece: j['type_piece'] ?? 'carte_identite',
    adresse: j['adresse'] ?? '', commune: j['commune'] ?? '', statutKyc: j['statut_kyc'] ?? 'non_verifie',
  );
}

class PaymentPlan {
  final String id;
  final String customerId;
  final String productId;
  final String merchantId;
  final double montantTotalUsd;
  final double montantPayeUsd;
  final double resteUsd;
  final double pourcentage;
  final int nombreVersementsPrevus;
  final int nombreVersementsEffectues;
  final String frequence;
  final double montantVersementUsd;
  final String statut;
  final DateTime dateDebut;
  final DateTime? dateFinPrevue;
  final String produitNom;
  final String produitImage;
  final String merchantNom;
  PaymentPlan({required this.id, required this.customerId, required this.productId,
    required this.merchantId, required this.montantTotalUsd, this.montantPayeUsd = 0,
    this.resteUsd = 0, this.pourcentage = 0, this.nombreVersementsPrevus = 0,
    this.nombreVersementsEffectues = 0, this.frequence = 'quotidien',
    this.montantVersementUsd = 0, this.statut = 'actif', required this.dateDebut,
    this.dateFinPrevue, this.produitNom = '', this.produitImage = '', this.merchantNom = ''});
  factory PaymentPlan.fromJson(Map<String, dynamic> j) => PaymentPlan(
    id: j['id'] ?? '', customerId: j['customer_id'] ?? '', productId: j['product_id'] ?? '',
    merchantId: j['merchant_id'] ?? '', montantTotalUsd: (j['montant_total_usd'] ?? 0).toDouble(),
    montantPayeUsd: (j['montant_paye_usd'] ?? 0).toDouble(),
    resteUsd: (j['reste_usd'] ?? (j['montant_total_usd'] ?? 0).toDouble() - (j['montant_paye_usd'] ?? 0).toDouble()).toDouble(),
    pourcentage: (j['pourcentage_complete'] ?? 0).toDouble(),
    nombreVersementsPrevus: j['nombre_versements_prevus'] ?? 0,
    nombreVersementsEffectues: j['nombre_versements_effectues'] ?? 0,
    frequence: j['frequence'] ?? 'quotidien',
    montantVersementUsd: (j['montant_versement_usd'] ?? 0).toDouble(),
    statut: j['statut'] ?? 'actif',
    dateDebut: DateTime.tryParse(j['date_debut'] ?? '') ?? DateTime.now(),
    dateFinPrevue: DateTime.tryParse(j['date_fin_prevue'] ?? ''),
    produitNom: j['produit_nom'] ?? '', produitImage: j['produit_image'] ?? '',
    merchantNom: j['merchant_nom'] ?? '',
  );
}

class Payment {
  final String id;
  final String planId;
  final String customerId;
  final String merchantId;
  final double montantUsd;
  final String methode;
  final String operateur;
  final String referenceTransaction;
  final String statut;
  final DateTime createdAt;
  Payment({required this.id, required this.planId, required this.customerId,
    required this.merchantId, required this.montantUsd, this.methode = 'mobile_money',
    this.operateur = '', this.referenceTransaction = '', this.statut = 'reussi',
    required this.createdAt});
  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
    id: j['id'] ?? '', planId: j['plan_id'] ?? '', customerId: j['customer_id'] ?? '',
    merchantId: j['merchant_id'] ?? '', montantUsd: (j['montant_usd'] ?? 0).toDouble(),
    methode: j['methode'] ?? 'mobile_money', operateur: j['operateur'] ?? '',
    referenceTransaction: j['reference_transaction'] ?? '', statut: j['statut'] ?? 'reussi',
    createdAt: DateTime.tryParse(j['created_at'] ?? '') ?? DateTime.now(),
  );
}

class Merchant {
  final String id;
  final String nomBoutique;
  final String proprietaire;
  final String telephone;
  final String adresse;
  final String commune;
  final String logoUrl;
  final String statut;
  final double commissionPct;
  Merchant({required this.id, required this.nomBoutique, this.proprietaire = '',
    required this.telephone, this.adresse = '', this.commune = '',
    this.logoUrl = '', this.statut = 'en_attente', this.commissionPct = 3.0});
  factory Merchant.fromJson(Map<String, dynamic> j) => Merchant(
    id: j['id'] ?? '', nomBoutique: j['nom_boutique'] ?? '', proprietaire: j['proprietaire'] ?? '',
    telephone: j['telephone'] ?? '', adresse: j['adresse'] ?? '', commune: j['commune'] ?? '',
    logoUrl: j['logo_url'] ?? '', statut: j['statut'] ?? 'en_attente',
    commissionPct: (j['commission_pct'] ?? 3.0).toDouble(),
  );
}

class AppNotification {
  final String id;
  final String type;
  final String titre;
  final String message;
  final bool lu;
  final DateTime createdAt;
  AppNotification({required this.id, required this.type, required this.titre,
    required this.message, this.lu = false, required this.createdAt});
  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: j['id'] ?? '', type: j['type'] ?? '', titre: j['titre'] ?? '',
    message: j['message'] ?? '', lu: j['lu'] ?? false,
    createdAt: DateTime.tryParse(j['created_at'] ?? '') ?? DateTime.now(),
  );
}
