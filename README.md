# KoloPay — Achetez petit à petit

Application Flutter de paiement échelonné via Mobile Money à Kinshasa.
Inspiré de Molo Molo Pay (Cameroun) — modèle d'épargne intégrée.

## Comment ça marche
1. Le client choisit un article chez un commerçant partenaire
2. Il réserve le produit et commence à payer petit à petit
3. Une fois le total atteint, il récupère l'article

## Architecture
- Flutter (Material 3, Inter fonts)
- Backend: Supabase (PostgreSQL + RLS)
- Mock data en local (SharedPreferences) pour le mode démo
- Intégration Mobile Money: M-Pesa, Airtel Money, Orange Money

## Structure
```
lib/
  models/      — Data models (Category, Product, Customer, PaymentPlan, etc.)
  services/    — DatabaseService (Supabase + mock fallback)
  screens/     — UI screens (Marketplace, ProductDetail, Payment, MyPlans, etc.)
  utils/       — Theme
```

## Démarrage
```bash
flutter pub get
flutter run
```

## Base de données
Voir `schema.sql` pour le schéma Supabase complet.

## Footer
Inspire by YuuStore — +243 977 555 768
