#!/bin/bash
#
# Script de compilation PSP - neogeo-psp
# Compile dans Docker avec la toolchain PSP officielle
#

set -e  # Arrêter en cas d'erreur

# Couleurs
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  neogeo-psp - Compilation PSP${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Vérifier que Docker est installé
if ! command -v docker &> /dev/null; then
    echo -e "${RED}Docker n'est pas installé !${NC}"
    echo "Installez Docker Desktop : https://docs.docker.com/desktop/"
    exit 1
fi

# Vérifier que Docker fonctionne
if ! docker info &> /dev/null; then
    echo -e "${RED}Docker n'est pas accessible !${NC}"
    echo "Assurez-vous que Docker Desktop est en cours d'exécution."
    exit 1
fi

# Charger le sous-module neogeorecomp
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo -e "${YELLOW}[1/3] Initialisation...${NC}"
cd "$PROJECT_ROOT"

if [ -d "external/neogeorecomp" ] && [ -n "$(git -C external/neogeorecomp status -s 2>/dev/null)" ]; then
    echo "Mise à jour de neogeorecomp..."
    git -C external/neogeorecomp pull || true
fi

echo ""
echo -e "${YELLOW}[2/3] Pull de l'image pspdev...${NC}"
docker pull pspdev/pspdev:latest

echo ""
echo -e "${YELLOW}[3/3] Compilation dans Docker...${NC}"
docker run --rm \
    -v "$(pwd):/build" \
    -w /build \
    pspdev/pspdev:latest \
    bash -c "make -j$(nproc) 2>&1"

echo ""
echo -e "${YELLOW}[4/4] Vérification...${NC}"
if [ -f "tests/hello" ]; then
    echo -e "${GREEN}✓ Compilation réussie !${NC}"
    ls -lh tests/hello
    echo ""
    echo -e "${GREEN}Fichiers compilés dans: ${NC}"
    ls -la
else
    echo -e "${YELLOW}⚠️  tests/hello non généré (projet peut être vide)${NC}"
    echo "Fichiers générés:"
    ls -la 2>/dev/null || echo "Aucun fichier"
fi

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Build terminé !${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Commandes disponibles :"
echo "  - ./build.sh          : Compilation PSP"
echo "  - docker compose up build    : Build avec volumes"
echo ""
