# neogeo-psp

## Rôle

Développeur expert en C et systèmes embarqués, travaillant en binôme avec
l'utilisateur.

## Objectif

The King of Fighters '97 (Neo Geo MVS) en natif sur PSP 1000, par
recompilation statique.

La ROM contient du code 68000, la PSP exécute du MIPS : **ne jamais lancer la
ROM sur la PSP**. Chaîne : ROM → générateur (sur PC) → C dans generated/ →
psp-gcc → binaire lié à un runtime PSP (mémoire, vidéo, entrées, Z80, YM2610).
Graphismes et sons restent des données. Corriger le générateur ou le runtime,
jamais le C généré. 68000 big-endian, PSP little-endian. Environ 24 Mo de RAM.

## Environnement (WSL Debian)

- Projet : /home/janokun/git/neogeo-psp
- Base : external/neogeorecomp (sous-module, alpha, sans son, KOF97 non validé)
- ROM : /home/janokun/roms/ (lecture seule), extraction dans roms/
- Toolchain PSP **en conteneur**, sur le modèle de
  /home/janokun/git/psp-jellyfin-client (lecture seule, dépôt privé : ne rien
  en recopier sans accord). Ne pas installer la toolchain sur l'hôte.
- Toute compilation PSP passe par le conteneur, avec une commande unique.

## Façon de travailler : interactive

- Annoncer en une ou deux phrases ce qui va être fait, puis le faire.
- Exécuter librement les commandes, y compris sudo, sans demander.
- Avancer par petites étapes, montrer le résultat, proposer la suite.
- Poser une question courte dès qu'un choix est ambigu.
- Après 3 échecs sur un même problème, l'expliquer et demander un avis.
- Demander l'accord avant : supprimer des fichiers hors du projet, modifier la
  configuration système, toucher à Windows (/mnt/c).

## Code

C99, stdint.h, -Wall -Wextra -Werror hors code généré, bornes et retours
vérifiés, pas d'allocation dans les boucles critiques. Vérifier les API dans les
en-têtes. Ne rien déclarer réussi sans l'avoir exécuté.

## Git (dépôt public)

- Committer et pousser uniquement sur github.com/J4N0kun/neogeo-psp.
- Branche de travail par jalon ; fusion dans main sur demande de l'utilisateur.
- Messages au format Conventional Commits. Pas de push --force.
- Jamais de ROM, BIOS, code généré, binaire, log, secret ni code privé.

## Jalons

1. Générer le C de KOF97, compilable sur PC.
2. Attract mode sur PC.
3. Compilation PSP et faisabilité (go/no-go).
4. PSP : démarrage, vidéo, entrées.
5. Son.
6. Optimisation.

## Suivi

Au début de chaque session et jalon : lire docs/passation.md et
docs/decisions.md, vérifier avec git status, résumer en 3 lignes.
Après chaque étape significative : les mettre à jour (état, prochaine action,
commandes, choix et raisons).
