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

Docker Desktop est **requis** pour WSL2 :

```powershell
# PowerShell (Windows)
start /w "" "Docker Desktop Installer.exe" install --user --backend=wsl-2 --accept-license
start Docker Desktop
```

## Utilisation

### Commande simple (recommandé)

```bash
cd /home/janokun/git/neogeo-psp
./docker/build.sh
```

### Commande Docker Compose (pour volumes isolés)

```bash
cd /home/janokun/git/neogeo-psp/docker
docker compose up build --build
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
$ ./docker/build.sh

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
-rwxr-xr-x 1 janokun janokun  52K Dec 28 19:20 tests/hello

========================================
  Build terminé !
========================================
```
