-- ═══════════════════════════════════════════════
-- KOLOPAY — Schema pour paiement échelonné (Kinshasa)
-- Modèle: épargne intégrée (inspiré de Molo Molo Pay)
-- ═══════════════════════════════════════════════

-- Categories de produits
CREATE TABLE IF NOT EXISTS categories (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  nom TEXT NOT NULL,
  emoji TEXT DEFAULT '📦',
  icone TEXT,
  ordre INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Commerçants / Fournisseurs
CREATE TABLE IF NOT EXISTS merchants (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  nom_boutique TEXT NOT NULL,
  proprietaire TEXT,
  telephone TEXT NOT NULL,
  email TEXT,
  adresse TEXT,
  commune TEXT,
  ville TEXT DEFAULT 'Kinshasa',
  logo_url TEXT,
  statut TEXT DEFAULT 'en_attente', -- en_attente, actif, suspendu
  commission_pct DECIMAL(5,2) DEFAULT 3.00, -- % commission KoloPay
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Produits disponibles
CREATE TABLE IF NOT EXISTS products (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  merchant_id UUID REFERENCES merchants(id) ON DELETE CASCADE,
  category_id UUID REFERENCES categories(id),
  nom TEXT NOT NULL,
  description TEXT,
  prix_usd DECIMAL(10,2) NOT NULL,
  prix_cdf DECIMAL(12,2),
  image_url TEXT,
  stock INT DEFAULT 1,
  duree_max_jours INT DEFAULT 365, -- nombre max de versements
  statut TEXT DEFAULT 'actif', -- actif, rupture, archive
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Clients (acheteurs)
CREATE TABLE IF NOT EXISTS customers (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  nom_complet TEXT NOT NULL,
  telephone TEXT NOT NULL UNIQUE,
  piece_identite TEXT, -- numéro carte d'identité / passeport
  type_piece TEXT DEFAULT 'carte_identite', -- carte_identite, passeport, permis
  adresse TEXT,
  commune TEXT,
  ville TEXT DEFAULT 'Kinshasa',
  statut_kyc TEXT DEFAULT 'non_verifie', -- non_verifie, verifie, rejete
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Plans de paiement (réservation d'un produit)
CREATE TABLE IF NOT EXISTS payment_plans (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  customer_id UUID REFERENCES customers(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id),
  merchant_id UUID REFERENCES merchants(id),
  montant_total_usd DECIMAL(10,2) NOT NULL,
  montant_total_cdf DECIMAL(12,2),
  montant_paye_usd DECIMAL(10,2) DEFAULT 0,
  montant_paye_cdf DECIMAL(12,2) DEFAULT 0,
  frequence TEXT DEFAULT 'quotidien', -- quotidien, hebdomadaire, mensuel, libre
  montant_versement_usd DECIMAL(10,2), -- montant par versement
  nombre_versements_prevus INT, -- nombre total de versements
  nombre_versements_effectues INT DEFAULT 0,
  date_debut TIMESTAMPTZ DEFAULT now(),
  date_fin_prevue TIMESTAMPTZ,
  statut TEXT DEFAULT 'actif', -- actif, complete, annule, en_retard
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Versements individuels
CREATE TABLE IF NOT EXISTS payments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  plan_id UUID REFERENCES payment_plans(id) ON DELETE CASCADE,
  customer_id UUID REFERENCES customers(id),
  merchant_id UUID REFERENCES merchants(id),
  montant_usd DECIMAL(10,2) NOT NULL,
  montant_cdf DECIMAL(12,2),
  methode TEXT DEFAULT 'mobile_money', -- mobile_money, espece, virement
  operateur TEXT, -- mpesa, airtel_money, orange_money
  reference_transaction TEXT, -- référence de la transaction Mobile Money
  statut TEXT DEFAULT 'reussi', -- en_attente, reussi, echoue, rembourse
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Notifications
CREATE TABLE IF NOT EXISTS notifications (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  customer_id UUID REFERENCES customers(id),
  merchant_id UUID REFERENCES merchants(id),
  type TEXT NOT NULL, -- paiement_recu, plan_complete, rappel, livraison
  titre TEXT,
  message TEXT,
  lu BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Configuration des opérateurs Mobile Money
CREATE TABLE IF NOT EXISTS mobile_money_config (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  operateur TEXT NOT NULL, -- mpesa, airtel_money, orange_money
  nom_affichage TEXT,
  code_ussd TEXT,
  numero_marchand TEXT,
  api_url TEXT,
  api_key TEXT,
  statut TEXT DEFAULT 'actif',
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Taux de change
CREATE TABLE IF NOT EXISTS exchange_rates (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  devise TEXT DEFAULT 'USD_CDF',
  taux DECIMAL(10,2) NOT NULL, -- 1 USD = X CDF
  source TEXT DEFAULT 'bcc', -- bcc, marche
  date_enregistrement TIMESTAMPTZ DEFAULT now()
);

-- ═══════════════════════════════════════════════
-- RLS (Row Level Security)
-- ═══════════════════════════════════════════════

ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE payment_plans ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE merchants ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;

-- Lecture publique: categories et produits actifs
CREATE POLICY "public_read_categories" ON categories FOR SELECT USING (true);
CREATE POLICY "public_read_products" ON products FOR SELECT USING (statut = 'actif');
CREATE POLICY "public_read_merchants" ON merchants FOR SELECT USING (statut = 'actif');

-- ═══════════════════════════════════════════════
-- DONNÉES INITIALES
-- ═══════════════════════════════════════════════

INSERT INTO categories (nom, emoji, ordre) VALUES
  ('Électroménager', '❄️', 1),
  ('Téléphones', '📱', 2),
  ('Motos', '🏍️', 3),
  ('Mobilier', '🪑', 4),
  ('Électronique', '📺', 5),
  ('Groupes Électrogènes', '⚡', 6),
  ('Autres', '📦', 99)
ON CONFLICT DO NOTHING;

INSERT INTO mobile_money_config (operateur, nom_affichage, code_ussd, statut) VALUES
  ('mpesa', 'M-Pesa (Vodacom)', '*112#', 'actif'),
  ('airtel_money', 'Airtel Money', '*185#', 'actif'),
  ('orange_money', 'Orange Money', '*144#', 'actif')
ON CONFLICT DO NOTHING;

INSERT INTO exchange_rates (devise, taux, source) VALUES
  ('USD_CDF', 2800.00, 'bcc')
ON CONFLICT DO NOTHING;

-- ═══════════════════════════════════════════════
-- VUES UTILES
-- ═══════════════════════════════════════════════

-- Vue: plans avec progression
CREATE OR REPLACE VIEW v_plans_progress AS
SELECT
  pp.id, pp.customer_id, pp.product_id, pp.merchant_id,
  pp.montant_total_usd, pp.montant_paye_usd,
  (pp.montant_total_usd - pp.montant_paye_usd) AS reste_usd,
  CASE WHEN pp.montant_total_usd > 0
    THEN ROUND((pp.montant_paye_usd / pp.montant_total_usd) * 100, 1)
    ELSE 0 END AS pourcentage_complete,
  pp.nombre_versements_prevus, pp.nombre_versements_effectues,
  pp.statut, pp.date_debut, pp.date_fin_prevue,
  p.nom AS produit_nom, p.image_url AS produit_image,
  m.nom_boutique AS merchant_nom
FROM payment_plans pp
JOIN products p ON pp.product_id = p.id
JOIN merchants m ON pp.merchant_id = m.id;

-- ═══════════════════════════════════════════════
-- FONCTION: enregistrer un paiement + mettre à jour le plan
-- ═══════════════════════════════════════════════

CREATE OR REPLACE FUNCTION enregistrer_paiement(
  p_plan_id UUID,
  p_montant_usd DECIMAL,
  p_operateur TEXT DEFAULT 'mobile_money',
  p_reference TEXT DEFAULT NULL
)
RETURNS JSON AS $$
DECLARE
  v_plan RECORD;
  v_nouveau_paye DECIMAL(10,2);
  v_nouveau_pourcent DECIMAL(5,2);
  v_plan_statut TEXT;
  v_payment_id UUID;
  v_customer_id UUID;
  v_merchant_id UUID;
BEGIN
  SELECT * INTO v_plan FROM payment_plans WHERE id = p_plan_id FOR UPDATE;
  IF NOT FOUND THEN
    RETURN json_build_object('success', false, 'error', 'Plan introuvable');
  END IF;

  v_nouveau_paye := v_plan.montant_paye_usd + p_montant_usd;
  v_nouveau_pourcent := (v_nouveau_paye / v_plan.montant_total_usd) * 100;

  IF v_nouveau_paye >= v_plan.montant_total_usd THEN
    v_plan_statut := 'complete';
  ELSE
    v_plan_statut := 'actif';
  END IF;

  -- Insérer le paiement
  INSERT INTO payments (plan_id, customer_id, merchant_id, montant_usd, operateur, reference_transaction, statut)
  VALUES (p_plan_id, v_plan.customer_id, v_plan.merchant_id, p_montant_usd, p_operateur, p_reference, 'reussi')
  RETURNING id INTO v_payment_id;

  -- Mettre à jour le plan
  UPDATE payment_plans
  SET montant_paye_usd = v_nouveau_paye,
      nombre_versements_effectues = nombre_versements_effectues + 1,
      statut = v_plan_statut,
      date_fin_prevue = CASE WHEN v_plan_statut = 'complete' THEN now() ELSE date_fin_prevue END
  WHERE id = p_plan_id;

  -- Notification
  INSERT INTO notifications (customer_id, type, titre, message)
  VALUES (
    v_plan.customer_id,
    CASE WHEN v_plan_statut = 'complete' THEN 'plan_complete' ELSE 'paiement_recu' END,
    CASE WHEN v_plan_statut = 'complete' THEN 'Paiement complete!' ELSE 'Versement recu' END,
    CASE WHEN v_plan_statut = 'complete'
      THEN 'Félicitations! Vous avez fini de payer. Vous pouvez récupérer votre article.'
      ELSE 'Versement de ' || p_montant_usd || ' USD bien recu. Total: ' || v_nouveau_paye || ' / ' || v_plan.montant_total_usd || ' USD'
    END
  );

  RETURN json_build_object(
    'success', true,
    'payment_id', v_payment_id,
    'montant_paye_total', v_nouveau_paye,
    'reste', v_plan.montant_total_usd - v_nouveau_paye,
    'pourcentage', v_nouveau_pourcent,
    'statut_plan', v_plan_statut
  );
END;
$$ LANGUAGE plpgsql;
