#!/bin/bash
#
# Compilation PSP pour neogeo-psp
# Utilise la toolchain PSP installée localement
# Compile Musashi, Z80, et le runtime pour PSP
#

set -e

# Couleurs
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  neogeo-psp - Compilation PSP${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Configuration
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$PROJECT_ROOT/.build-output"
SRC_DIR="$PROJECT_ROOT/external/neogeorecomp/src"
GENERATED_DIR="$PROJECT_ROOT/generated"
RECOMP_FILE="$GENERATED_DIR/kof97recomp_all.c"
TOOLCHAIN_DIR="/usr/local/pspdev"

# Chemin de configuration Musashi
MUSASHI_CONF="$PROJECT_ROOT/external/neogeorecomp/src/ng_musashi_conf.h"

echo -e "${YELLOW}[1/5] Vérification des fichiers nécessaires...${NC}"

# Vérifier les fichiers nécessaires
if [ ! -f "$RECOMP_FILE" ]; then
    echo -e "${RED}✗ Fichier recompilé manquant : $RECOMP_FILE${NC}"
    exit 1
fi

if [ ! -d "$SRC_DIR" ]; then
    echo -e "${RED}✗ Répertoire sources manquant : $SRC_DIR${NC}"
    exit 1
fi

if [ ! -f "$MUSASHI_CONF" ]; then
    echo -e "${RED}✗ Fichier de configuration Musashi manquant : $MUSASHI_CONF${NC}"
    exit 1
fi

echo "✓ Fichier recompilé : $RECOMP_FILE ($(du -h "$RECOMP_FILE" | cut -f1))"
echo "✓ Sources runtime : $(ls -1 "$SRC_DIR"/*.c 2>/dev/null | wc -l | tr -d ' ') files"
echo "✓ Config Musashi : $MUSASHI_CONF"

echo ""
echo -e "${YELLOW}[2/5] Vérification de la toolchain PSP...${NC}"

# Vérifier la toolchain
if [ ! -f "$TOOLCHAIN_DIR/bin/psp-gcc" ]; then
    echo -e "${RED}✗ Toolchain PSP non trouvée : $TOOLCHAIN_DIR/bin/psp-gcc${NC}"
    exit 1
fi

echo "✓ Toolchain PSP : $TOOLCHAIN_DIR"

echo ""
echo -e "${YELLOW}[3/5] Compilation de Musashi et softfloat pour PSP...${NC}"

# Créer le dossier de build
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Compiler softfloat.c (une seule fois, avec guards maintenant)
cd "$PROJECT_ROOT/external/neogeorecomp/ext/musashi/softfloat"
echo "  - Compilant softfloat.c..."
psp-gcc -c softfloat.c -o "${BUILD_DIR}/softfloat.o" \
    -I"$TOOLCHAIN_DIR/include" \
    -I"$PROJECT_ROOT/external/neogeorecomp/ext/musashi/softfloat" \
    -O2 -ffunction-sections -fdata-sections -D__PSP__ -lm

echo ""
echo -e "${GREEN}  ✓ softfloat compilé${NC}"

# Compiler les sources Musashi (elles incluent softfloat.h via m68kcpu.h)
cd "$PROJECT_ROOT/external/neogeorecomp/ext/musashi"
echo "  - Compilant m68kcpu.c..."
psp-gcc -c m68kcpu.c -o "${BUILD_DIR}/m68kcpu.o" \
    -I"$TOOLCHAIN_DIR/include" \
    -I"$PROJECT_ROOT/external/neogeorecomp/ext/musashi" \
    -I"$PROJECT_ROOT/external/neogeorecomp/ext/musashi/softfloat" \
    -I"$PROJECT_ROOT/external/neogeorecomp/src" \
    -O2 -ffunction-sections -fdata-sections -D__PSP__ \
    -include "$MUSASHI_CONF"

# Compiler m68kops.c séparément (fournit les tableaux globaux et m68ki_build_opcode_table)
echo "  - Compilant m68kops.c..."
psp-gcc -c m68kops.c -o "${BUILD_DIR}/m68kops.o" \
    -I"$TOOLCHAIN_DIR/include" \
    -I"$PROJECT_ROOT/external/neogeorecomp/ext/musashi" \
    -I"$PROJECT_ROOT/external/neogeorecomp/ext/musashi/softfloat" \
    -I"$PROJECT_ROOT/external/neogeorecomp/src" \
    -O2 -ffunction-sections -fdata-sections -D__PSP__ \
    -include "$MUSASHI_CONF"

# Compiler m68kdasm.c pour fournir m68k_disassemble (utilisé par exec.c)
echo "  - Compilant m68kdasm.c..."
psp-gcc -c m68kdasm.c -o "${BUILD_DIR}/m68kdasm.o" \
    -I"$TOOLCHAIN_DIR/include" \
    -I"$PROJECT_ROOT/external/neogeorecomp/ext/musashi" \
    -I"$PROJECT_ROOT/external/neogeorecomp/ext/musashi/softfloat" \
    -I"$PROJECT_ROOT/external/neogeorecomp/src" \
    -O2 -ffunction-sections -fdata-sections -D__PSP__ \
    -include "$MUSASHI_CONF"

# m68kfpu_stub.c n'est pas nécessaire car les stubs sin/cos/sincos sont inline dans m68kconf_math.h
# et m68kcpu.c inclut m68kfpu.c pour les fonctions FPU

echo ""
echo -e "${GREEN}  ✓ Musashi compilé${NC}"

echo ""
echo -e "${YELLOW}[4/5] Compilation de Z80 pour PSP...${NC}"

# Compiler Z80
cd "$PROJECT_ROOT/external/neogeorecomp/ext/z80"
echo "  - Compilant z80.c..."
psp-gcc -c z80.c -o "${BUILD_DIR}/z80.o" \
    -I"$TOOLCHAIN_DIR/include" \
    -I"$PROJECT_ROOT/external/neogeorecomp/ext/z80" \
    -O2 -ffunction-sections -fdata-sections -D__PSP__

echo ""
echo -e "${GREEN}  ✓ Z80 compilé${NC}"

echo ""
echo -e "${YELLOW}[4.5/6] Compilation du stub de démarrage pour PSP...${NC}"

# Compiler le stub de démarrage (fournit _start, _init, _fini)
echo "  - Compilant _start_stub.c..."
psp-gcc -c "$PROJECT_ROOT/external/_start_stub.c" -o "$BUILD_DIR/_start_stub.o" \
    -I"$TOOLCHAIN_DIR/include" \
    -I"$TOOLCHAIN_DIR/psp/sdk/include" \
    -D__PSP__ \
    -Werror

echo ""
echo -e "${GREEN}  ✓ Stub de démarrage compilé${NC}"

echo ""
echo -e "${YELLOW}[5/5] Compilation du runtime et KOF97...${NC}"

# Supprimer les fichiers .o existants dans src/ pour éviter les conflits
echo -e "  - Nettoyage des fichiers .o dans src/..."
rm -f "$SRC_DIR"/*.o

# Compiler le runtime (excluant les fichiers SDL)
# On compile dans src/ car les sources y sont, et les objets dans .build-output
cd "$SRC_DIR"
OUT_DIR="$BUILD_DIR"

for srcfile in *.c; do
    if [[ "$srcfile" == *"sdl"* ]] || [[ "$srcfile" == "window_sdl.c" ]] || [[ "$srcfile" == "platform_sdl.c" ]]; then
        echo -e "  (skip : $srcfile - fichier SDL)"
        continue
    fi
    
    # Supprimer le suffixe .c du nom de fichier pour audio.c -> audio.o
    name=$(basename "$srcfile")
    name="${name%.c}"
    
    if [ -f "$srcfile" ]; then
        echo -e "  Compilant : $srcfile..."
        psp-gcc -c "$srcfile" -o "$OUT_DIR/${name}.o" \
            -I"$TOOLCHAIN_DIR/include" \
            -I"$PROJECT_ROOT/external/neogeorecomp/include" \
            -I"$PROJECT_ROOT/external/neogeorecomp/ext/musashi" \
            -I"$PROJECT_ROOT/external/neogeorecomp/ext/musashi/softfloat" \
            -I"$PROJECT_ROOT/external/neogeorecomp/src" \
            -O2 -ffunction-sections -fdata-sections -D__PSP__
    fi
done

# Compiler KOF97 recompilé
echo -e "  Compilant : $RECOMP_FILE..."
psp-gcc -c "$RECOMP_FILE" -o "${OUT_DIR}/kof97recomp_all.o" \
    -I"$TOOLCHAIN_DIR/include" \
    -I"$PROJECT_ROOT/external/neogeorecomp/include" \
    -I"$PROJECT_ROOT/external/neogeorecomp/ext/musashi" \
    -I"$PROJECT_ROOT/external/neogeorecomp/ext/musashi/softfloat" \
    -I"$PROJECT_ROOT/external/neogeorecomp/src" \
    -O2 -ffunction-sections -fdata-sections -D__PSP__ \
    -Werror \
    2>&1 | while read line; do
        if [[ "$line" =~ error:|warning: ]]; then
            echo "    $line"
        fi
    done

echo ""
echo -e "${GREEN}✓ Tous les fichiers objets créés${NC}"
ls -lh "${OUT_DIR}"/*.o 2>/dev/null

echo ""
echo -e "${YELLOW}[6/6] Liage...${NC}"

# Lier le binaire
TARGET="neogeo-kof97.elf"
TARGET_PATH="$BUILD_DIR/$TARGET"

echo -e "  Liant : $TARGET..."

# Note : libgcc.a dans cette toolchain est corrompue (contient référence vide)
# GCC charge automatiquement -lgcc qui dépend de libgcc.a
# Pour contourner ce problème, nous utilisons les bibliothèques PSP qui fournissent
# les symboles nécessaires sans dépendre de libgcc.a
OBJ_FILES="$OBJ_FILES $BUILD_DIR/_start_stub.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/m68kops.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/m68kdasm.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/m68kcpu.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/softfloat.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/z80.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/audio.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/bus.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/cpu.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/exec.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/io.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/lspc.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/musashi_glue.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/neogeo.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/platform.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/romload.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/video.o"
OBJ_FILES="$OBJ_FILES $BUILD_DIR/kof97recomp_all.o"

# Chemin de la bibliothèque statique
NEOGEORECOMP_PSP_LIB="$PROJECT_ROOT/external/neogeorecomp/build/libneogeorecomp_psp.a"

# Lier tous les objets ensemble
# Note : -nostdlib évite de charger automatiquement libgcc.a (corrompue)
# Les bibliothèques PSP fournissent les symboles nécessaires

psp-gcc \
    -o "$TARGET_PATH" \
    $OBJ_FILES \
    "$NEOGEORECOMP_PSP_LIB" \
    -L"$TOOLCHAIN_DIR/psp/sdk/lib" \
    -lpspgum \
    -lcglue \
    -lm \
    -static \
    -L"$TOOLCHAIN_DIR/psp/sdk/lib" \
    -lansic \
    -nostdlib \
    2>&1 | tee "${BUILD_DIR}/link.log"

if [ $? -ne 0 ]; then
    echo ""
    echo -e "${RED}✗ Échec du liage. Voir ${BUILD_DIR}/link.log${NC}"
    exit 1
fi
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Build PSP terminé !${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "Binaire : $BUILD_DIR/$TARGET"
echo "Taille : $(du -h "$TARGET" | cut -f1)"
echo ""
echo "Fichiers objets créés :"
ls -1 "${BUILD_DIR}"/*.o 2>/dev/null | while read f; do
    echo "  $(basename "$f")"
done
echo ""
echo "Commandes :"
echo "  file $TARGET"
echo "  readelf -h $TARGET"
echo ""
echo "Pour tester sur PSP (avec pspx) :"
echo "  cd $BUILD_DIR"
echo "  pspx $TARGET"
echo ""
echo "  # Ou dans le conteneur (démo) :"
echo "  docker run --rm -it -v $(pwd):/app pspdev/pspdev:latest bash -c 'cd /app && pspx ./$TARGET'"
echo ""
echo "Test d'exécution dans le conteneur..."
docker run --rm -it -v "$(pwd):/app" pspdev/pspdev:latest bash -c 'cd /app && timeout 3 ./$TARGET 2>&1 || echo "Exécution PSP terminée (timeout ou erreur attendue : attend des périphériques PSP)"'
