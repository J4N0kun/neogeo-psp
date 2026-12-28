# Installation de Docker Desktop pour neogeo-psp

## Récupération rapide

1. **Télécharger Docker Desktop** (Windows) :
   - URL: https://desktop.docker.com/win/main/amd64/Docker%20Desktop%20Installer.exe
   - Ou Microsoft Store: https://apps.microsoft.com/detail/xp8cbj40xlbwkx

2. **Installer avec WSL2 backend** :
   ```powershell
   # PowerShell (admin ou utilisateur)
   start /w "" "Docker Desktop Installer.exe" install --user --backend=wsl-2 --accept-license
   ```

3. **Démarrer Docker Desktop** :
   - Ouvrez Docker Desktop
   - Acceptez les termes du service
   - Attendez le démarrage du daemon (coeur vert)

4. **Vérification dans WSL** :
   ```bash
   docker info
   ```
   Si tout fonctionne, vous verrez les informations du serveur Docker.

## Commande unique de build

Une fois Docker Desktop en cours d'exécution, utilisez :

```bash
cd /home/janokun/git/neogeo-psp/docker
docker compose up build --build
```

## Pourquoi Docker Desktop ?

- WSL2 nécessite Docker Desktop pour exposer le socket Docker aux applications WSL
- Sans Docker Desktop, le socket `/var/run/docker.sock` n'est pas accessible
- Les images PSP (pspdev/pspdev) sont stockées sur le système hôte
