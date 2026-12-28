# Dockerfile pour le build de neogeo-psp
FROM pspdev/pspdev:latest

# Définir le répertoire de travail
WORKDIR /build

# Installer des outils supplémentaires si nécessaire
RUN apt-get update && apt-get install -y \
    make \
    git \
    file \
    && rm -rf /var/lib/apt/lists/*

# Commande de build par défaut (à remplacer par le script approprié)
CMD ["make"]
