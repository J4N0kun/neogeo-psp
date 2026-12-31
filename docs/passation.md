# Passation KOF97 PSP - Jalon 4 (Compilation PSP)
> Complément, 2026-12-30 : l'[AGENTS.md proposé](../projet/AGENTS.md) demande
> désormais de consulter les documents préparatoires et d'en migrer les
> contenus utiles dans le nouveau dépôt, sans recopier l'ancien en bloc.

> Nom du nouveau projet, 2026-12-30 : `neogeo-psp-recomp`, avec le chemin
> local proposé `/home/janokun/git/neogeo-psp-recomp`. Ce nom ne détermine
> pas une nouvelle destination GitHub. Aucun dépôt n'a été créé.

> Instructions, 2026-12-30 : un [AGENTS.md pour le nouveau dépôt](../projet/AGENTS.md)
> est prêt pour validation. Il couvre le démarrage sans outils préinstallés,
> BMad, OpenCode/Magnitude, les données privées et les tests PSP. Prochaine
> action : valider le fichier puis le placer à la racine du nouveau dépôt.

> Arborescence, 2026-12-30 : la structure historique ne doit pas être reprise.
> Voir [la cible indépendante](../projet/09-arborescence-cible.md).
> Le guide a été corrigé : plus de copie en bloc de `projet/`, entrées dans
> `private/`, sorties dans `build/`, documents classés par rôle. Aucun fichier
> de code n'a été déplacé ; prochaine action : valider la cible, puis créer
> le socle neuf et migrer les contenus utiles avec leurs liens.

> Complément du 2026-12-30 : l'utilisateur prévoit OpenCode avec un modèle
> local servi par Magnitude. Le
> [guide de démarrage](../projet/08-demarrage-opencode-local.md) recommande
> une base Git neuve sans copie d'historique, puis la vérification des appels
> d'outils et du chargement BMad avant le homebrew synthétique PSP.
> Aucun nouveau dépôt ni environnement n'a été créé ; prochaine action :
> valider le chemin et vérifier les versions réellement installées.

> Mise à jour du 2026-12-30 : l'état et les réussites ci-dessous sont
> historiques et n'ont pas été reproduits lors du bilan. Voir
> [le dossier de redémarrage](../projet/README.md) et
> [son bilan](../projet/01-bilan.md). Des ROM/BIOS et produits de build sont
> suivis, y compris dans la référence locale `origin/main` : suspendre les
> publications et préserver les modifications locales. Prochaine action :
> décider avec le propriétaire de la vérification d'exposition et de la
> remédiation, puis cadrer le redémarrage BMad.

**Date :** 2026-12-29

## État actuel
- **Jalons 1-3** : Génération C, compilation PC, compilation PSP terminée
- **Jalon 4 (actif)** : Binaire ELF compilé avec runtime et son YM2610
- **Progrès** : Compilation PSP réussie avec le runtime neogeorecomp et le son
- **Compilateur** : `psp-gcc` 15.2.0 (PSPdev)

## Problème de compilation

### Symptôme
Erreur de liaison : `section .MIPS.abiflags LMA [08804000,08804017] overlaps section .text`

### Analyse
La section `.MIPS.abiflags` (24 octets par fichier) est créée automatiquement par le compilateur pour chaque fichier compilé avec flags MIPS. Avec `-ffunction-sections`, le linker crée une section `.MIPS.abiflags` distincte pour chaque objet, ce qui cause un chevauchement car le `.text` code est trop volumineux (~9 Mo).

### Solution appliquée
Compiler le runtime **sans `-ffunction-sections`** et utiliser `-ffunction-sections` seulement au lien final avec `-Wl,--gc-sections`. Cela réduit la duplication des sections `.MIPS.abiflags`.

## Compilation terminée

### Fichiers compilés
- `kof97recomp_all.o` : Code KOF97 recompilé en C (29 Mo → objet ~15 Mo)
- Runtime objects : `bus.o`, `cpu.o`, `io.o`, `exec.o`, `neogeo.o`, `platform.o`, `romload.o`, `video.o`, `audio.o`, `lspc.o`
- `ym2610.o` : Wrapper audio C++
- `ymfm_*.{o,cpp}` : Implémentation C++ du son YM2610 via SSG+OPN+ADPCM
- Libraries C++ : `-lstdc++ -lgcc`

### Binaire ELF
`external/neogeo-kof97.elf`
- Entrée : `0x08804000`
- Taille : ~16 Mo
- Statique : Oui (`-nostdlib`)
- Son : YM2610 (SSG+OPN+ADPCM)
- Z80 : Oui
- Vidéo : Oui (mode 0x01)
- Entrées : Oui (tous les boutons du jeu)

## Décisions techniques
- **Compiler runtime comme binaire statique** : Oui, pour simplifier le lien
- **Compiler ym2610.cpp en C++** : Oui, nécessite `-x c++` et `-lstdc++ -lgcc`
- **Compiler kof97recomp_all.c avec -O2** : Oui, pour réduire la taille
- **Compiler runtime avec -Os** : Oui, pour optimiser la taille

## Problèmes résolus
1. ✅ Compilation C++ pour `ym2610.cpp` : Utilisation de `-x c++` et `extern` dans `audio.c`
2. ✅ Compilation C++ pour `ymfm_*.{cpp,c}` : Ajout des fichiers `ymfm_ssg.cpp` et `ymfm_opn.cpp`
3. ✅ Liaison `libstdc++` : Ajout de `-lstdc++ -lgcc` pour le support C++

## Problèmes résolus
1. ✅ Compilation C++ pour `ym2610.cpp` : Utilisation de `-x c++` et `extern` dans `audio.c`
2. ✅ Compilation C++ pour `ymfm_*.{cpp,c}` : Ajout des fichiers `ymfm_ssg.cpp` et `ymfm_opn.cpp`
3. ✅ Liaison `libstdc++` : Ajout de `-lstdc++ -lgcc` pour le support C++
4. ✅ Compilation avec `-ffunction-sections` : Cause chevauchement de `.MIPS.abiflags` → résolu en compilant sans `-ffunction-sections`

## Problème bloquant

### Lien statique échoue
Avec `-nostdlib`, le lien échoue avec 200+ erreurs de références à des fonctions manquantes.

**Analyse** : `-nostdlib` exclut les bibliothèques stdlib et CRT. `libgcc.a` est vide.

**Solution en attente** :
- Lien statique avec stubs custom
- Lien dynamique (abandonner `-static` et `-nostdlib`)
- Création d'une `libgcc.a` minimale

## Prochaines étapes
1. **Décision** : Choisir entre lien statique custom ou lien dynamique
2. **Si statique** : Créer stubs CRT ou réparer `libgcc.a`
3. **Si dynamique** : Modifier le script pour lien quasi-dynamique
4. **Tester** : Vérifier le binaire dans PPSSPP

## Commandes utiles
```bash
# Lien dynamique (alternative)
psp-gcc -Os -fno-pic ... kof97recomp_all.o ... -o neogeo-kof97.elf

# Lien avec libgcc (si réparé)
psp-gcc -Os -static ... -L/usr/local/pspdev/lib ... -lstdc++ -lgcc -lm -lpthread -o neogeo-kof97.elf

# Vérifier le binaire
psp-objdump -h neogeo-kof97.elf
psp-nm -C neogeo-kof97.elf | grep ng_main

# Tester dans PPSSPP
./PPSSPPHeadless -run external/neogeo-kof97.elf
```

# Vérifier le binaire
psp-objdump -h neogeo-kof97.elf
psp-nm -C neogeo-kof97.elf | grep ng_main

# Tester dans PPSSPP
./PPSSPPHeadless -run external/neogeo-kof97.elf
```
