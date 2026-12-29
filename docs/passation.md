# Passation de session - neogeo-psp

**Date** : 2026-12-29 13:30

## État (3 lignes)

1. **Compilation PSP réussie** : `neogeo-kof97.elf` (9.5M, ELF 32-bit MIPS, statically linked, 0 symboles non définis)
2. **Musashi compilé pour PSP** : `m68kcpu.o`, `m68kops.o`, `m68kdasm.o` + Z80 `z80.o`
3. **Liage résolu** : Suppression `-lpspkernel` (conflit `strtoul`), ajout `-lc` explicitement

## Contexte de session précédente

### Session du 2026-12-29 12:00
- Résolu les problèmes de compilation (doublons dans platform_sdl.c)
- Déplacement des fonctions `pal_*` de video.c vers io.c
- Déplacement des fonctions `platform_*` de platform_sdl.c vers io.c
- Compilation réussie sur PC (binaire de 8.2 Mo)

## Blocages et problèmes

### Crash segmentation fault au démarrage
- Le crash se produit même en mode `--headless --interp`
- Problème dans l'initialisation du runtime (neogeorecomp)
- Probablement dans `m68k_pulse_reset` ou initialisation du CPU Musashi
- Les registres SP/PC du CPU ne sont pas correctement initialisés avant le reset

## Solutions appliquées (Compilation Musashi)

### Problèmes identifiés
- **Double définition de `m68ki_cycles[]`** : définie dans `m68kops.c` ET `m68k_in.c`
- **`m68ki_instruction_jump_table[]` non définie** : déclarée `extern` mais jamais définie
- **`m68ki_build_opcode_table()` manquante** : fonction d'initialisation des tableaux

### Solutions
1. **Supprimer** les définitions de `m68ki_cycles[]` et `m68ki_instruction_jump_table[]` dans `m68k_in.c`
2. **Compiler** `m68kcpu.c` ET `m68kops.c` dans des objets séparés (le linker regroupe les tableaux)
3. **Ajouter** `m68kdasm.c` au build pour fournir `m68k_disassemble()`
4. **Enlever** `-lpspkernel` (conflit `strtoul` avec `libc.a`)
5. **Ajouter** `-lc` explicitement pour linker libc

**Résultat** : Compilation réussie ! Binaire `neogeo-kof97.elf` (9.5M, ELF MIPS, statically linked, 0 symboles non définis)

## Prochaines actions

### Priorité 1 : Test PSP (jalon actif)
**Objectif** : Exécuter le binaire PSP avec un émulateur

1. **Tester avec pspx** (émulateur PSP open-source)
   - Vérifier le démarrage
   - Vérifier le rendu vidéo
   - Vérifier les entrées

2. **Convertir ELF en PBP** (image PSP)
   - Commande : `pbpmake neogeo-kof97.elf neogeo-kof97.pbp`
   - Tester avec pspx en chargeant le PBP

3. **Optimiser les performances**
   - Vérifier les cycles CPU
   - Profiling si nécessaire

### Priorité 2 : Ajout du son (optionnel - KOF97 original sans son)
Le runtime neogeorecomp ne supporte pas le son. Prioriser le gameplay avant.

### Priorité 3 : Debug du crash PC
Si le temps le permet, investiguer le crash :
- Ajouter du printf dans `m68k_pulse_reset`
- Vérifier l'initialisation des vecteurs du CPU
- Vérifier que le BIOS est correctement chargé dans le bus

## Scripts créés/modifiés

1. **docker/compile-psp.sh** - Script de compilation PSP final
2. **external/neogeorecomp/ext/musashi/m68k_in.c** - Correction des tableaux globaux
3. **docker/Makefile.psp** - Makefile pour compilation PSP

## Fichiers créés

- `.build-output/neogeo-kof97.elf` (9.5M, ELF MIPS, statically linked)
- `.build-output/m68kcpu.o` (62K, 68000 CPU)
- `.build-output/m68kops.o` (823K, handlers d'opcodes + tableaux)
- `.build-output/m68kdasm.o` (204K, désassembleur)
- `.build-output/z80.o` (54K, Z80 CPU)
- 13 autres objets (runtime + kof97recomp_all.o ~14M)

## Commandes

### Compilation PSP (final)
```bash
cd /home/janokun/git/neogeo-psp
./docker/compile-psp.sh
# Sortie : .build-output/neogeo-kof97.elf (9.5M)
```

### Inspection du binaire
```bash
cd /home/janokun/git/neogeo-psp/.build-output
file neogeo-kof97.elf
# Resultat: ELF 32-bit LSB executable, MIPS, MIPS-II version 1 (SYSV), statically linked

nm neogeo-kof97.elf | grep " U "
# Resultat: 0 (aucun symbole non défini)
```

### Compilation PC
```bash
./kof97
./kof97 --headless --interp
./kof97 --headless
```

### Debug
```bash
# Compiler avec debug symbols
make -g
# Ajouter -g dans Makefile.kof97
```
