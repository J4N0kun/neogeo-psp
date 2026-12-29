#!/bin/bash
#
# compile-test.sh - Compile le programme de test pour PSP
#
# Usage : ./compile-test.sh [--dry-run]
#

set -e

SCRIPT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PPSP_TEST="$SCRIPT_ROOT/psp-test"
TEST_C="$PPSP_TEST/test_kof97.c"
TEST_ELF="$PPSP_TEST/test_kof97.elf"
TEST_O="$PPSP_TEST/test_kof97.o"

DRY_RUN=false

# Parse arguments
for arg in "$@"; do
    case $arg in
        --dry-run) DRY_RUN=true ;;
    esac
done

echo "========================================"
echo "  Compile Test Program (PSP)"
echo "========================================"
echo ""

# Check source file
if [ ! -f "$TEST_C" ]; then
    echo "✗ Source file not found: $TEST_C"
    exit 1
fi

echo "[1/2] Source file check..."
echo "  ✓ Found: $TEST_C"
echo "  Size: $(du -h "$TEST_C" | cut -f1)"

# Compile
echo ""
echo "[2/2] Compiling with PSP toolchain..."

cd "$SCRIPT_ROOT"

if [ "$DRY_RUN" = true ]; then
    echo "[DRY-RUN] Commande qui serait lancée :"
    echo "  docker run --rm -v \"$(pwd)\":/workspace pspdev/pspdev:latest \\"
    echo "    gcc -Wall -Wextra -nostartfiles \\"
    echo "      -c \"/workspace/psp-test/test_kof97.c\" \\"
    echo "      -o \"/workspace/psp-test/test_kof97.o\" \\"
    echo "    && gcc \\"
    echo "      \"/workspace/psp-test/test_kof97.o\" \\"
    echo "      -lc -lpspgum -lcglue \\"
    echo "      -o \"/workspace/psp-test/test_kof97.elf\""
    exit 0
else
    # Compile source to object
    docker run --rm -v "$(pwd)":/workspace pspdev/pspdev:latest \
        gcc \
        -Wall -Wextra -nostartfiles \
        -c "/workspace/psp-test/test_kof97.c" \
        -o "/workspace/psp-test/test_kof97.o"
    
    # Link to ELF
    docker run --rm -v "$(pwd)":/workspace pspdev/pspdev:latest \
        gcc \
        "/workspace/psp-test/test_kof97.o" \
        -lc -lpspgum -lcglue \
        -o "/workspace/psp-test/test_kof97.elf"
    
    echo ""
    echo "✓ Test program compiled successfully"
    echo "  Output: $TEST_ELF"
    echo "  Size: $(du -h "$TEST_ELF" | cut -f1)"
fi

echo ""
echo "========================================"
echo "  Compilation completed"
echo "========================================"
