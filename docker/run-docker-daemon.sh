#!/bin/bash
# Lance le daemon Docker en arrière-plan
# Dans WSL, nous devons utiliser un conteneur root ou docker desktop

# Option 1: Lancer dockerd dans le conteneur via --privileged
# Option 2: Utiliser rootless Docker si installé

# Pour l'instant, vérifions si Docker Desktop backend est disponible
if command -v dockerd &> /dev/null; then
    echo "Docker daemon disponible"
    # Le daemon sera lancé par Docker Desktop ou root
else
    echo "Docker non disponible - installer Docker Desktop"
    exit 1
fi

# Le socket Docker est monté si Docker Desktop est lancé
if [ -S /var/run/docker.sock ]; then
    echo "Socket Docker accessible"
    docker info > /dev/null 2>&1 && {
        echo "Docker opérationnel"
        exit 0
    }
fi

echo "Docker non opérationnel - lancer Docker Desktop"
exit 1
