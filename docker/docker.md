# Docker pour neogeo-psp

## Résumé de l'approche

Inspirée de [psp-jellyfin-client](https://github.com/janokun/psp-jellyfin-client), cette approche utilise :

1. **Image officielle** : `pspdev/pspdev:latest`
2. **Volume mounting** : Accès direct au projet depuis l'hôte
3. **Commande unique** : `docker run --rm -v $(pwd):/build pspdev/pspdev:latest make`

## Pourquoi ?

- ✅ Toolchain PSP officielle (gcc-mips-psp)
- ✅ Pas de pollution locale (gcc, make ne sont pas installés)
- ✅ Reproductible et portable
- ✅ Commande unique pour compilation

## Installation préalable

Deux options pour Docker :

### Option 1 : Docker Engine natif (recommandé)
**Plus stable et automatisable**, idéal pour WSL2.

```bash
cd /home/janokun/git/neogeo-psp/docker
./install-docker-engine.sh
```

Cette option :
- 📦 Installe docker.io directement dans WSL2
- ✅ Pas besoin de redémarrer Windows
- ✅ Accessible sans Docker Desktop
- ✅ Stable et automatisable

Après installation, redémarrez le shell :
```bash
exit
bash
```

### Option 2 : Docker Desktop
Utilisez Docker Desktop si vous préférez l'interface graphique.

```powershell
# PowerShell (Windows)
start /w "" "Docker Desktop Installer.exe" install --user --backend=wsl-2 --accept-license
start Docker Desktop
```

---

**Note :** Docker Engine natif est recommandé pour l'automatisation et la stabilité dans WSL2.

## Utilisation

### Prérequis

1. **Installation Docker** (si non installé) :
   ```bash
   cd /home/janokun/git/neogeo-psp/docker
   ./install-docker-engine.sh
   ```

2. **Vérification** :
   ```bash
   docker info
   ```

### Commande simple (recommandée)

```bash
cd /home/janokun/git/neogeo-psp
./docker/compile-psp.sh
```

### Commande Docker Compose (pour volumes isolés)

```bash
cd /home/janokun/git/neogeo-psp/docker
docker compose up build --build
```

### Commande manuelle

```bash
cd /home/janokun/git/neogeo-psp
docker run --rm \
    -v "$(pwd):/build" \
    -w /build \
    pspdev/pspdev:latest \
    make -f docker/Makefile.psp
```

## Structure des volumes

```
.docker/
  .src/        → Sources (neogeorecomp)
  .generated/  → Code généré par recompiler
  .config/     → Configurations
  .build-output/ → Fichiers de build
```

## Flux de travail

```
1. Git clone neogeorecomp → external/
2. Extraction ROM → roms/
3. Génération C → generated/
4. Compilation PSP → .build-output/
5. Test PSP → pspx EBOOT.PBP
```

## Exemple de session

```bash
$ cd /home/janokun/git/neogeo-psp
$ ./docker/compile-psp.sh

========================================
  neogeo-psp - Compilation PSP
========================================

[1/3] Initialisation...
[2/3] Pull de l'image pspdev...
[3/3] Compilation dans Docker...
gcc -march=mips1 -mabi=...
make[1]: Leaving directory '/build'

[4/4] Vérification...
✓ Compilation réussie !
-rwxr-xr-x 1 janokun janokun 52K Dec 28 19:20 .build-output/neogeo-kof97.elf

========================================
  Build PSP terminé avec succès !
========================================

Fichier ELF : .build-output/neogeo-kof97.elf
Fichier PBP : .build-output/.build-output/EBOOT.PBP

Commandes disponibles :
  - ./compile-psp.sh         : Compilation PSP
  - docker run ...           : Compilation manuelle

```

## Fichiers du dossier docker/

- **install-docker-engine.sh** : Installation Docker Engine natif
- **compile-psp.sh** : Compilation PSP dans Docker
- **build.sh** : Compilation pour PC (dans Docker)
- **Makefile.psp** : Makefile pour compilation PSP
- **Dockerfile** : Définition de l'image de build
- **docker-compose.yml** : Configuration Docker Compose

## Commandes rapides

```bash
# Compilation PSP complète
./docker/compile-psp.sh

# Compilation manuelle dans Docker
docker run --rm -v "$(pwd):/build" -w /build pspdev/pspdev:latest make -f docker/Makefile.psp

# Vérifier Docker
docker info

# Tester l'ELF sur PSP (nécessite pspx)
cd .build-output
pspx ../.build-output/EBOOT.PBP
```
