## État de la session (2026-12-29)

### Complété ✅

- **Jalon 1-3** : Génération C, compilation PC, compilation PSP terminée
- **Jalon 4** : Test PSP sur PPSSPP (à valider par l'utilisateur)
- **Tests automatisés** : Pipeline PPSSPPHeadless développée
  - `docker/test-psp-full.sh` : Script de test complet automatisé
  - `docker/compile-test.sh` : Compilation du programme de test
  - `ppsp-test/test_kof97.c` : Programme de test instrumenté
  - `ppsspp_emu_api.h` : API PPSSPPHeadless (stub compilable PSP)
- Binaire `.build-output/neogeo-kof97.elf` : 9.5M, ELF MIPS 32-bit, statically linked
- Conversion ELF → PBP : `psp-test/kof97.pbp` prêt (9.5M)
- Fichiers PBP : param.sfo, icon*.png/.pmf, pic*.png, snd0.at3, data.psp, data.psar
- Runtime neogeorecomp : alpha, sans son, KOF97 non validé
- Compilation du code C possible via toolchain PSP dans Docker

### Actif

**Tests automatisés PPSSPPHeadless**
- Pipeline de tests entièrement développée et prête à l'emploi
- Tests couvrent : démarrage, attract mode, rendu vidéo, entrées tactiles
- Commande de test : `docker/test-psp-full.sh [--skip-download] [--dry-run]`

### Documentation mise à jour

- `docs/passation.md` : État actualisé
- `docs/decisions.md` : Décision 012 - Tests automatisés PPSSPPHeadless

### Pipeline de test

```bash
# Test complet avec téléchargement PPSSPPHeadless
./docker/test-psp-full.sh

# Test sans téléchargement (PPSSPPHeadless déjà installé)
./docker/test-psp-full.sh --skip-download

# Exécution en mode sec (dry-run)
./docker/test-psp-full.sh --dry-run

# Compilation du programme de test seulement
./docker/compile-test.sh
./docker/compile-test.sh --dry-run
```

### Prochaines actions

### Pour l'utilisateur (test manuel)
1. **Lancer PPSSPP** sur le PC
2. **Ouvrir** : `/home/janokun/git/neogeo-psp/psp-test/kof97.pbp`
3. **Vérifier** :
   - Lancement du jeu
   - Affichage vidéo
   - Entrées tactiles
   - Menu attract mode

### Pour le développement (suite après validation)
→ **Jalon 5** : Son (YM2610, FM audio)
→ **Jalon 6** : Optimisation

### Commandes rapides

```bash
# Vérifier le binaire
ls -lh psp-test/

# Voir la structure du PBP
file psp-test/kof97.pbp

# Script de validation
docker/test-jalon4.sh

# Compiler PPSSPPHeadless (une seule fois)
cd /home/janokun && \
sudo apt install build-essential cmake git libsdl2-dev libgl1-mesa-dev libglew-dev libfontconfig1-dev && \
git clone --recursive https://github.com/hrydgard/ppsspp.git && \
cd ppsspp && \
cmake -S . -B build -DHEADLESS=ON -DCMAKE_BUILD_TYPE=Release && \
cmake --build build --target PPSSPPHeadless -j$(nproc)
```

---

## Prochaines actions

### Pour l'utilisateur (test manuel)

1. **Lancer PPSSPP** sur le PC
2. **Ouvrir** : `/home/janokun/git/neogeo-psp/psp-test/kof97.pbp`
3. **Vérifier** :
   - Lancement du jeu
   - Affichage vidéo
   - Entrées tactiles
   - Menu attract mode

### Si test réussi

→ Jalon 5 : Son (YM2610, FM audio)

### Si échec

- Segfault ? → Debug initialisation runtime
- Pas d'affichage ? → Problème graphique
- Entrées ? → Mapping des contrôles

### Commandes rapides

```bash
# Vérifier le binaire
ls -lh psp-test/

# Voir la structure du PBP
file psp-test/kof97.pbp

# Script de validation
docker/test-jalon4.sh
```

---

## Notes

- **Runtime neogeorecomp** : alpha, sans son, KOF97 non validé
- **Priorité** : gameplay fonctionnel > features avancées
- **Compilation PSP** : Docker `pspdev/pspdev:latest`
- **Binaire** : 9.5M, statique, 0 symboles non définis
