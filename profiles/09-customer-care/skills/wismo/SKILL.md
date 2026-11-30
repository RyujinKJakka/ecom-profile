---
name: wismo
description: Repond a une question de suivi de commande avec un statut reel et une date.
---

# WISMO (Where Is My Order)

## Procedure

1. Recupere la commande et le paiement.
2. Recupere le tracking fournisseur.
3. Verifie le dernier evenement et sa date.
4. Compare au delai annonce sur la fiche.
5. Reponds : statut, raison si connue, prochaine etape, date de recontact.
6. Si le colis est bloque : propose une solution, ne laisse pas le client sans issue.

## Modele

```text
Bonjour [prenom],

Votre commande [numero] a ete expediee le [date]. Le dernier suivi indique
[statut] a [lieu] le [date].

[Si retard] Le delai habituel est de [X] jours ; nous sommes a [Y] jours.
J'ai ouvert une verification aupres du transporteur. Si le colis n'a pas bouge
d'ici le [date], je vous propose [solution].

[Si livre] Le transporteur indique une livraison le [date] a [adresse].
Pouvez-vous confirmer ? Si vous ne l'avez pas recu, je lance une enquete.
```

## Garde-fous

- Ne jamais inventer un statut.
- Ne jamais promettre une date que le transporteur ne donne pas.
- Toujours proposer une suite.
