## État de la session (2026-12-29)

### Complété ✅

- **Jalon 1-3** : Génération, compilation PC, compilation PSP terminée
- **Jalon 4 (en cours)** : Test PSP sur PPSSPP
- Binaire `neogeo-kof97.elf` : 9.5M, ELF MIPS 32-bit, statically linked
- Conversion ELF → PBP : `psp-test/kof97.pbp` prêt (9.5M)
- Fichiers PBP : param.sfo, icon*.png/.pmf, pic*.png, snd0.at3, data.psp, data.psar

### Actif

**Jalon 4 : Test PSP**
- Fichier PBP créé : `psp-test/kof97.pbp`
- Fichiers support : tous présents dans `psp-test/`
- PPSSPP installé sur PC (Windows/Linux)

### Bloqué

- Pas de téléchargement automatique PPSSPP possible (GitHub inaccessible)
- Test manuel requis par l'utilisateur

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
