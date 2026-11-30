---
name: product-scoring
description: Score un candidat produit sur demande, marge, concurrence et longevite avec preuves.
---

# Scorer un candidat produit

## Entrees

- Fiche candidat brute (titre, prix fournisseur, images, variations)
- Marches cibles
- Catalogue existant

## Procedure

1. **Demande (35)** : volume de recherche, progression 90 jours, ventes observees, mentions sociales. Deux sources minimum.
2. **Marge (30)** : cout rendu provisoire, prix de vente concurrent le plus bas, frais Stripe, TVA, retour estime. Marge nette cible >= 25 %.
3. **Concurrence (20)** : nombre de boutiques, qualite des fiches, presence d'ads, anciennete. Penaliser si les 5 premiers resultats sont des mastodontes.
4. **Longevite (15)** : tendance stable ou pic viral. Un pic de 2 semaines est un veto si le delai fournisseur est de 3 semaines.
5. Applique les veto : produit interdit, contrefacon, batterie sans certification, cosmétique sans dossier, alimentaire.
6. Ecris le score et les preuves. Si une preuve manque, baisse le score, n'invente pas.

## Sortie

```json
{
  "sku_candidate": "animaux-grooming-glove",
  "score": 78,
  "demand": {"score": 28, "evidence": ["trends +42% 90j", "3 videos > 500k vues"]},
  "margin": {"score": 24, "landed_cost_eur": 4.10, "target_price_eur": 19.90, "net_margin_pct": 31},
  "competition": {"score": 14, "stores": 6, "ads_seen": 2},
  "longevity": {"score": 12, "pattern": "stable"},
  "veto": null,
  "open_questions": ["delai fournisseur vers IT ?", "certificat matiere ?"]
}
```

## Garde-fous

- Jamais de score sans preuve datee.
- Jamais de marge calculee sur le prix fournisseur seul.
- Un veto l'emporte sur le score.
