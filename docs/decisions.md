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
```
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
```
neogeo-psp/
  docker/
    Dockerfile          # Image base pspdev
    docker-compose.yml  # Volumes pour src/generated/config
    build.sh           # Script de build unifié
    docker.md          # Documentation
  external/
    neogeorecomp       # Sous-module recompiler
  roms/                # ROMs sources
  generated/           # Code compilé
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
