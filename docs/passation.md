# Passation de session - neogeo-psp

## Date : 2026-12-28

### État (3 lignes)
1. Projet initialisé avec structure Docker inspirée de psp-jellyfin-client
2. Docker Desktop requis pour WSL2 - build.sh prêt mais Docker non accessible
3. external/neogeorecomp (sous-module) et roms/ à initialiser

### Prochaines actions
- Démarrer Docker Desktop (Windows)
- Exécuter `./docker/build.sh` pour compilation test
- Générer C de KOF97 depuis external/neogeorecomp

### Commandes
```bash
cd /home/janokun/git/neogeo-psp
./docker/build.sh
```

### Choix et raisons
- **Choix** : Utiliser `docker run` simple au lieu de `docker-compose`
- **Raison** : Plus direct pour compilation, moins de dépendances
- **Choix** : Scripts shell au lieu de Makefile
- **Raison** : Portabilité, logs intégrés, vérifications de sortie
