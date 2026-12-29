#!/bin/bash
#
# Installer Docker Engine natif dans WSL2
# Plus stable et automatisable que Docker Desktop
#

set -e

# Couleurs
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Installation Docker Engine natif${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Vérifier si Docker est déjà installé
if command -v docker &> /dev/null && docker info &> /dev/null 2>&1; then
    echo -e "${YELLOW}Docker est déjà accessible !${NC}"
    echo ""
    echo "Vérification..."
    docker info 2>&1 | head -20
    exit 0
fi

echo -e "${YELLOW}Docker n'est pas installé ou inaccessible.${NC}"
echo ""

# Vérifier les dépendances nécessaires
echo -e "${YELLOW}[1/4] Vérification des dépendances...${NC}"

# Vérifier que WSL2 est installé
if ! command -v wsl &> /dev/null; then
    echo -e "${RED}WSL n'est pas installé !${NC}"
    exit 1
fi
echo "✓ WSL est installé"

# Vérifier apt (pour Debian/Ubuntu)
if ! command -v apt &> /dev/null; then
    echo -e "${RED}apt non trouvé !${NC}"
    exit 1
fi
echo "✓ apt est installé"

# Vérifier wget ou curl
if ! command -v wget &> /dev/null && ! command -v curl &> /dev/null; then
    echo -e "${RED}wget ni curl non trouvés !${NC}"
    exit 1
fi
echo "✓ wget ou curl est installé"

# Vérifier que nous sommes dans WSL2
if ! grep -qi microsoft /proc/version; then
    echo -e "${RED}Ceci ne semble pas être WSL2 !${NC}"
    exit 1
fi
echo "✓ Nous sommes dans WSL2"

# Vérifier les packages de sécurité
echo ""
echo -e "${YELLOW}[2/4] Installation des dépendances...${NC}"

# Mettre à jour les packages
apt-get update -qq

# Installer les dépendances
apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    > /dev/null 2>&1

echo "✓ Dépendances installées"

# Ajouter la clé GPG Docker
echo ""
echo -e "${YELLOW}[3/4] Ajout de la clé GPG Docker...${NC}"

if command -v wget &> /dev/null; then
    wget -qO - https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
elif command -v curl &> /dev/null; then
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
fi
echo "✓ Clé GPG ajoutée"

# Ajouter le repo Docker
echo ""
echo -e "${YELLOW}[4/4] Ajout du repo Docker...${NC}"

echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
    > /etc/apt/sources.list.d/docker.list

# Mettre à jour et installer Docker
apt-get update -qq > /dev/null 2>&1
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin > /dev/null 2>&1

echo "✓ Docker Engine installé"

# Ajouter l'utilisateur au groupe docker
echo ""
echo -e "${YELLOW}[5/5] Ajout au groupe docker...${NC}"

if ! groups $(whoami) | grep -q docker; then
    usermod -aG docker $(whoami)
    echo -e "${YELLOW}Attention : Il faut se reconnecter pour que le changement de groupe prenne effet.${NC}"
else
    echo "✓ Vous êtes déjà dans le groupe docker"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Installation terminée !${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Commandes pour tester Docker :"
echo "  sudo systemctl start docker"
echo "  sudo systemctl enable docker"
echo "  docker --version"
echo "  docker info"
echo ""
echo "Pour utiliser Docker sans sudo, vous devez vous reconnecter :"
echo "  exit"
echo "  # Ou recharger les groupes :"
echo "  newgrp docker"
echo ""

# Tester Docker
echo -e "${YELLOW}Test de Docker...${NC}"

# Redémarrer Docker
systemctl daemon-reload
systemctl start docker

# Tester
if docker info &> /dev/null; then
    echo ""
    echo -e "${GREEN}✓ Docker est fonctionnel !${NC}"
    echo ""
    echo "Taille du daemon :"
    docker system df 2>&1 | head -10
    exit 0
else
    echo ""
    echo -e "${RED}✗ Docker ne répond pas encore !${NC}"
    echo ""
    echo "Essayez de redémarrer le service :"
    echo "  sudo systemctl restart docker"
    echo ""
    echo "Puis testez :"
    echo "  docker info"
    exit 1
fi
