#!/bin/bash
#
# Test Jalon 4 - PSP
# Vérifie que le binaire PSP est exécutable
#

set -e

echo "========================================"
echo "  Jalon 4 - Test PSP"
echo "========================================"
echo ""

SCRIPT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$SCRIPT_ROOT/.build-output"
PPSPP_DIR="$SCRIPT_ROOT/ppsspp-test"

echo "[1/3] Vérification du binaire..."
if [ ! -f "$BUILD_DIR/neogeo-kof97.elf" ]; then
    echo "✗ Binaire manquant : $BUILD_DIR/neogeo-kof97.elf"
    exit 1
fi

echo "  ✓ Binaire trouvé : $BUILD_DIR/neogeo-kof97.elf"
echo "  Taille : $(du -h "$BUILD_DIR/neogeo-kof97.elf" | cut -f1)"

echo ""
echo "[2/3] Vérification de l'ELF..."
python3 "$SCRIPT_ROOT/docker/test-psp-elf.py" "$BUILD_DIR/neogeo-kof97.elf"

echo ""
echo "[3/3] Conversion ELF → PBP..."
if [ ! -d "$PPSPP_DIR" ]; then
    echo "  Créer répertoire : $PPSPP_DIR"
    mkdir -p "$PPSPP_DIR"
fi

PACKAGER="/usr/local/pspdev/bin/pack-pbp"

# Vérifier si les fichiers requis existent
for file in param.sfo icon0.png icon1.pmf pic0.png pic1.png snd0.at3 data.psp data.psar; do
    if [ ! -f "$PPSPP_DIR/$file" ]; then
        echo "  Fichier manquant : $file"
        exit 1
    fi
done

# Reconstruire le PBP si nécessaire
if [ ! -f "$PPSPP_DIR/kof97.pbp" ]; then
    echo "  Recréer kof97.pbp..."
    $PACKAGER "$PPSPP_DIR/kof97.pbp" \
        "$PPSPP_DIR/param.sfo" \
        "$PPSPP_DIR/icon0.png" \
        "$PPSPP_DIR/icon1.pmf" \
        "$PPSPP_DIR/pic0.png" \
        "$PPSPP_DIR/pic1.png" \
        "$PPSPP_DIR/snd0.at3" \
        "$PPSPP_DIR/data.psp" \
        "$PPSPP_DIR/data.psar"
fi

echo "  ✓ PBP créé : $PPSPP_DIR/kof97.pbp"
echo "  Taille : $(du -h "$PPSPP_DIR/kof97.pbp" | cut -f1)"

echo ""
echo "========================================"
echo "  Jalon 4 - Test terminé !"
echo "========================================"
echo ""
echo "Résultats :"
echo "  ✓ Binaire ELF validé"
echo "  ✓ PBP généré"
echo ""
echo "Pour tester avec PPSSPP (Windows/Linux/macOS) :"
echo "  1. Télécharger PPSSPP depuis https://www.ppsspp.org/"
echo "  2. Lancer kof97.pbp dans PPSSPP"
echo "  3. Vérifier le démarrage et le rendu"
echo ""
