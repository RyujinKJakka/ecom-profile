---
name: gpsr-audit
description: Audite une fiche produit contre les 4 blocs de l'article 19 du GPSR.
---

# Audit GPSR d'une fiche

## Les 4 blocs obligatoires

1. **Fabricant** : nom ou raison sociale ou marque deposee, adresse postale, adresse electronique.
2. **Personne responsable UE** : si le fabricant est hors UE, nom, adresse postale, email.
3. **Identification produit** : image, type, et tout identifiant utile (modele, lot, reference).
4. **Securite** : avertissements et informations requis, dans la langue du marche.

## Procedure

1. Ouvre la fiche draft, pas la fiche fournisseur.
2. Remplis un tableau : bloc, present, correct, preuve.
3. Verifie que l'image correspond au produit reellement expedie.
4. Verifie la coherence entre la fiche et l'emballage annonce.
5. Verifie la langue des avertissements.
6. Ecris le record avec statut `approved` ou `blocked`.

## Sortie

```json
{
  "sku": "animaux-grooming-glove",
  "status": "blocked",
  "manufacturer": {"name": "X", "address": "...", "email": "..."},
  "eu_responsible": null,
  "product_id": {"image": true, "type": "gant de toilettage", "identifier": "REF-123"},
  "safety": {"warnings_present": true, "language": "it", "expected": ["fr", "it"]},
  "missing": ["personne responsable UE", "avertissement FR"],
  "legal_basis": ["GPSR art. 19", "GPSR art. 16"],
  "next_action": "fournisseur doit designer un mandataire UE"
}
```

## Garde-fous

- Une capture d'ecran de la fiche fournisseur ne remplace pas la fiche publiee.
- Un logo de marque sans adresse ne satisfait pas le bloc fabricant.
- Un avertissement en anglais n'est pas conforme pour FR/IT.
