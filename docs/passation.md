# Passation de session - neogeo-psp

**Date** : 2026-12-29 01:15

## État (3 lignes)

1. Binaire `kof97` compilé et exécuté sans crash (segmentation fault corrigé)
2. Vidéo et son sont des stubs : "video_load: loaded CROM (33MB), SROM (128KB)"
3. ROMs copiés dans `roms/` (PROM, CROM pairs, S/M/V ROM + BIOS stubs)

## Prochaines actions

1. Implémenter le chargement des tiles CROM/SROM dans `video_load()`
2. Implémenter le rendu des tiles dans `video_render_line()`
3. Gérer les sprites LSPC (381 sprites/frame)
4. Adapter les entrées (clavier/souris pour PC)
5. Compiler PSP toolchain dans un conteneur

## Commandes

```bash
# Exécution headless (fonctionne maintenant)
./kof97 --headless
```

## Choix et raisons

- **Choix** : Ajouter vérification NULL dans `video_load()`
- **Raison** : Le crash était causé par des pointeurs NULL dans `video_render_line()`
- **Choix** : Compiler avec -lstdc++
- **Raison** : `ym2610.cpp` utilise le C++ standard pour la gestion de la mémoire
