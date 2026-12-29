# Architecture Decisions - neogeo-psp

## Décision 001 : Docker pour compilation PSP

**Date** : 2026-12-28

**Contexte** :

- Toolchain PSP (gcc-mips-psp) ne peut pas être installée sur l'hôte
- WSL2 limite l'accès au système pour les outils compilateurs
- Reproductibilité et isolation requises

**Option 1** : Installer gcc-mips-psp sur l'hôte

- ✅ Rapide, pas de réseau
- ❌ Pollue l'environnement, version fixe

**Option 2** : Docker avec image pspdev/pspdev

- ✅ Isolation complète, outil officiel
- ✅ Commande unique, portable
- ✅ Pas de pollution locale

**Décision** : Option 2

**Impact** :

- Docker Desktop requis pour WSL2
- Build via `docker run --rm -v $(pwd):/build pspdev/pspdev:latest make`
- Compilation ~2x plus lente que locale (mais isolée)

---

## Décision 002 : Flux de recompilation

**Date** : 2026-12-28

**Contexte** :

- ROM Neo Geo 68000 → C MIPS pour PSP
- Code généré dans `generated/`
- Binaire final pour PSP

**Flux** :

```text
ROM → Recompileur (external/neogeorecomp)
     ↓
C dans generated/
     ↓
psp-gcc → linked binary
     ↓
EBOOT.PBP pour pspx
```

**Règles** :

1. Jamais lancer la ROM 68000 sur PSP
2. Corriger le générateur ou le runtime PSP, jamais le C généré
3. Big-endian (68000) → Little-endian (PSP) en conversion

---

## Décision 003 : Structure du projet

**Date** : 2026-12-28

**Structure** :

```text
neogeo-psp/
  docker/
    Dockerfile          # Image base pspdev
    docker-compose.yml  # Volumes pour src/generated/config
    build.sh            # Script de build unifié
    docker.md           # Documentation
  external/
    neogeorecomp        # Sous-module recompiler
  roms/                 # ROMs sources
  generated/            # Code compilé
  .src/.generated/.config/  # Volumes Docker
```

**Volumes Docker** :

- `.src/` : Sources externes (neogeorecomp)
- `.generated/` : Code compilé par le recompiler
- `.config/` : Configurations de build
- `.build-output/` : Binaires PSP

---

## Décision 004 : C99 strict

**Date** : 2026-12-28

**Contraintes** :

- `stdint.h` pour types fixes
- `-Wall -Wextra -Werror` hors code généré
- Bornes vérifiées, pas d'allocation dans boucles critiques
- Vérification des API dans en-têtes

**Raison** : Fiabilité sur système embarqué avec 24 Mo de RAM

---

## Décision 005 : Compilation Musashi statique

**Date** : 2026-12-28

**Contexte** :

- Library Musashi (m68k emulator) requise pour interpréter le code C généré
- Fichiers `.o` de Musashi pré-compilés nécessaires

**Solution** :

- `m68kops.c` et `m68kops.h` générés par `m68kmake`
- Compilation manuelle des objets Musashi (make ne déclenche pas les dépendances)
- Ordre critique : `m68kops.o` compilé en premier
- Retirer `m68kmake.c` de `MUSASHI_SOURCES` (outils de compilation non nécessaires)

**Impact** :

- Ajout de règles de dépendance explicites pour chaque objet
- Compilation séquentielle manuelle des fichiers `.c` → `.o`
- Lien final avec tous les objets Musashi

---

## Décision 006 : Compilation KOF97 recompilée

**Date** : 2026-12-28

**Contexte** :

- Code KOF97 recompilé dans `generated/kof97recomp_*.c`
- 12 516 routines extraites de la ROM 68000
- Fichiers `.c` doivent être compilés manuellement

**Solution** :

- Compilation de `generated/kof97recomp_00.c` à `_09.c`
- Vérification des symboles avec `nm`
- Lien final incluant tous les objets KOF97

**Impact** :

- Fichiers `.o` KOF97 créés dans `generated/`
- Symboles `kof97r_XXXXXX` définis et disponibles
- Lien final possible avec tous les objets nécessaires

---

## Décision 007 : Gestion des ROMs et crash initial

**Date** : 2026-12-29

**Contexte** :
- Le runtime neogeorecomp charge les ROMs via `ng_load_prom()` et `ng_load_bios()`
- Par défaut, il cherche `sp-s2.sp1`, `sfix.sfix`, `sm1.sm1`, `000-lo.lo`
- KOF97 n'a que `232-m1.m1`, `232-s1.s1`, `232-v1.v1`, `232-v2.v2`
- Le crash était causé par `video_render_line()` qui accédait à des pointeurs NULL
- `slot()` a été corrigée pour mapper `$C125D0` vers la CROM au lieu de la BIOS

**Solution** :
- Copier `232-m1.m1` avec les noms attendus par le runtime :
  - `sp-s2.sp1` (BIOS principal, 128KB)
  - `sfix.sfix` (fix BIOS, 128KB)
  - `sm1.sm1` (M ROM, 128KB)
  - `000-lo.lo` (L0 ROM, 128KB)
- Ajouter vérification NULL dans `video_load()` pour éviter les crashs
- Ajouter `bios_addr` et `crom_addr` dans `ng_game_t`
- Modifier `slot()` dans `exec.c` pour utiliser ces adresses

**Impact** :
- ✅ Programme s'exécute sans crash (mais sans vidéo/son)
- ✅ ROMs compatibles avec les attentes du runtime
- ✅ Stub pour la vidéo et le son (implémentation future)

**Runtime neogeorecomp** :
- Version alpha, sans son
- KOF97 non validé
- Compilation du code C possible mais execution non garantie

**Choix alternatif** : Modifier le runtime pour ne charger que les ROMs nécessaires
- ❌ Plus complexe, risque de casser d'autres jeux

---

## Décision 008 : Compilation PSP PSP

**Date** : 2026-12-29

**Contexte** :
- Le code KOF97 a été compilé et s'exécute sur PC
- Il faut maintenant compiler pour la PSP
- Toolchain PSP doit être dans un conteneur

**Solution** :
- Compiler avec `docker run --rm -v $(pwd):/build pspdev/pspdev:latest make`
- Compiler `generated/main.c` avec les objets PSP

**Impact** :
- Binaire PSP dans `generated/`
- Vérification de faisabilité (go/no-go)

---

## Décision 009 : Compilation Musashi et Z80 pour PSP

**Date** : 2026-12-29

**Contexte** :
- Library Musashi (m68k emulator) et Z80 CPU requis pour le runtime
- Musashi suppose un fichier unique compilé, mais les tableaux globaux créent des conflits
- `m68kops.c` définit les tableaux, `m68kcpu.c` les utilise
- Liage échouait avec `multiple definition` de `m68ki_cycles[]` et `m68ki_instruction_jump_table[]`

**Problèmes identifiés** :
1. Double définition de `m68ki_cycles[]` : dans `m68kops.c` ET `m68k_in.c`
2. `m68ki_instruction_jump_table[]` non définie (déclarée `extern` jamais définie)
3. `m68ki_build_opcode_table()` manquante
4. Liage échouait avec `-lpspkernel` (conflit `strtoul` avec `libc.a`)

**Solution** :
1. **Supprimer** les définitions de `m68ki_cycles[]` et `m68ki_instruction_jump_table[]` dans `m68k_in.c` (utilisent `extern`)
2. **Compiler** `m68kcpu.c` ET `m68kops.c` dans des objets séparés : `m68kcpu.o` et `m68kops.o`
3. **Ajouter** `m68kdasm.c` au build pour fournir `m68k_disassemble()` (utilisé par `exec.c`)
4. **Enlever** `-lpspkernel` du liage (code ne l'utilise pas)
5. **Ajouter** `-lc` explicitement pour linker libc

**Impact** :
- ✅ Compilation Musashi réussie pour PSP
- ✅ Liage réussi avec 0 symboles non définis
- ✅ Binaire `neogeo-kof97.elf` : 9.5M, ELF 32-bit MIPS, statically linked
- ✅ Sections `.sceStub.text` créées par `libpspgum` et `libpspkernel.a`
- ✅ Tous les symboles (`m68ki_cycles`, `m68ki_instruction_jump_table`, `m68ki_build_opcode_table`, `m68k_disassemble`) disponibles

**Fichiers compilés** :
- `m68kcpu.o` (62K) - CPU 68000 (m68kcpu.c)
- `m68kops.o` (823K) - Handlers + tableaux globaux (m68kops.c)
- `m68kdasm.o` (204K) - Désassembleur (m68kdasm.c)
- `z80.o` (54K) - CPU Z80 (z80.c)
- `softfloat.o` (103K) - Float (softfloat.c)

---

## Décision 010 : Liage PSP sans libpspkernel

**Date** : 2026-12-29

**Contexte** :
- La toolchain PSP inclut `libpspkernel.a` avec un stub `strtoul`
- `libc.a` définit aussi `strtoul`
- Liage échouait : `multiple definition of strtoul`

**Solution** :
- Le code runtime ne utilise **aucune fonction kernel PSP** (`sceKernel*`)
- Enlever `-lpspkernel` du liage
- Ajouter `-lc` explicitement (pour que le linker utilise libc plutôt que le stub kernel)

**Impact** :
- ✅ Liage réussi avec `-lc -lpspgum -lcglue`
- ✅ Binaire 9.5M complètement lié statiquement
- ✅ Pas de dépendances runtime externe

---

## Décision 011 : Test PSP avec PBP et PPSSPP

**Date** : 2026-12-29

**Contexte** :
- Le binaire `neogeo-kof97.elf` est compilé et valide
- Pour le tester, il faut une image PSP au format `.pbp`
- PPSSPP (émulateur PSP) requis pour exécuter le jeu

**Conversion ELF → PBP** :
- Utiliser `pack-pbp` fourni par la toolchain PSP
- Fichiers requis : `param.sfo`, `icon0.png`, `icon1.pmf`, `pic0.png`, `pic1.png`, `snd0.at3`, `data.psp`, `data.psar`
- Commande : `pack-pbp <output.pbp> <param.sfo> <icon0.png> <icon1.pmf> <pic0.png> <pic1.png> <snd0.at3> <data.psp> <data.psar>`

**Script de test** :
- `docker/test-jalon4.sh` - Script de vérification Jalon 4
- `docker/test-psp-elf.py` - Vérification de validité ELF

**Fichiers créés** :
- `.build-output/neogeo-kof97.elf` (9.5M)
- `psp-test/kof97.pbp` (9.5M, PBP ready)
- `psp-test/` - Fichiers support du PBP

**Status** :
- ✅ Conversion ELF → PBP réussie
- ⏳ Test avec PPSSPP en attente
- À faire : Télécharger PPSSPP et lancer `kof97.pbp`

**Impact** :
- Binaire PSP prêt pour le test sur PPSSPP
- Structure PBP minimale valide

