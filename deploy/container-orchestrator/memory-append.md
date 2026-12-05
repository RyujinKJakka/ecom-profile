§
[Contexte conteneur — 2026-12-05] Le profil ecom-builder a été transféré depuis l'hôte vers le conteneur hermes-team avec tout son historique. Le conteneur est désormais le seul centre de gestion : dépôt site /home/hermes/ecom-builder (écriture), secrets /home/hermes/secrets (lecture seule, chmod 600), espace partagé /home/hermes/store-ops, board Kanban vela-market. L'installation Hermes de l'hôte est conservée intacte et n'est plus utilisée.
§
[Orchestration] ecom-builder = orchestrateur unique : il découpe les objectifs en cartes Kanban assignées aux profils 01-05/08-11, vérifie les livrables, arbitre et rend compte. Aucun sous-agent (delegate_task désactivé). Les tâches techniques (build, deploy, PR) sont exécutées depuis le conteneur.
§
[Chemins] Les anciens chemins /home/s/projects/ecom-builder et /home/s/.config/ecom-builder de l'historique correspondent respectivement à /home/hermes/ecom-builder et /home/hermes/secrets dans le conteneur. Les dépendances Node du conteneur sont dans un volume séparé ; ne pas utiliser le node_modules de l'hôte.
§
[Toolchain conteneur] Node 22, npm, wrangler via le projet, git, gh, openssh-client, rsync et jq sont installés dans l'image. Le dépôt site est monté en écriture ; les secrets Cloudflare/CJ/site-auth sont montés en lecture seule. Le déploiement production reste soumis à une demande explicite de l'humain.
