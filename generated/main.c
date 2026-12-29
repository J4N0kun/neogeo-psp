#include <stdio.h>
#include <neogeorecomp/neogeo.h>
#include "kof97_funcs_generated.c"

void kof97(int argc, char **argv);

int main(int argc, char **argv) {
    kof97(argc, argv);
    return 0;
}

/* ---- kof97: entry point that initializes the game and calls ng_main ---- */

static const ng_game_t kof97_game = {
    .name = "kof97",
    .title = "The King of Fighters '97",
    .prom_size = 0x100000,  /* 1 MB P ROM - 232-p1.p1 is exactly 1MB */
    .prom = {
        /* KOF97 P ROM layout - single 1MB block */
        {"232-p1.p1", 0x000000, 0x000000, 0x100000, 1},  /* file_offset, dest_offset, length, swap */
    },
    .crom_size = 0x2000000,  /* 32 MB C ROM interleaved - 232-c1..c4 = 4x8MB */
    .crom_pairs = {
        {"232-c1.c1", "232-c2.c2"},
        {"232-c3.c3", "232-c4.c4"},
    },
    .srom = "232-s1.s1",
    .m1 = "232-m1.m1",
    .vrom = {"232-v1.v1", "232-v2.v2"},
    /* KOF97 layout: CROM starts at 0xC00000, BIOS is at different location */
    .bios_addr = 0xC00000,  /* Default location for BIOS vectors */
    .crom_addr = 0xC00000,  /* CROM starts at 0xC00000, overwriting BIOS location */
};

void kof97(int argc, char **argv) {
    const ng_func_entry_t *funcs = kof97_funcs;
    size_t nfuncs = sizeof(kof97_funcs) / sizeof(kof97_funcs[0]);
    
    printf("[neogeo-psp] Starting KOF97 with %zu recompiled entry points\n", nfuncs);
    
    if (ng_main(argc, argv, &kof97_game, funcs, nfuncs) != 0) {
        printf("[neogeo-psp] ng_main returned error\n");
    }
}
