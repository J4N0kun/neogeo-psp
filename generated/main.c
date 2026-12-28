/* Wrapper d'exécution pour KOF97 recompilé. */
#include <stdio.h>
#include <stdlib.h>
#include <neogeorecomp/neogeo.h>

/* Prototypes des routines recompilées */
#include "kof97recomp_table.c"

/* Configuration du jeu KOF97 */
static const ng_rom_part_t kof97_prom[NG_MAX_PARTS] = {
    [0] = { .file = "/tmp/kof97-prog.bin", .file_offset = 0,       .dest_offset = 0,     .length = 0x400000, .swap = 1 },
};

static const ng_game_t kof97_game = {
    .name    = "kof97",
    .title   = "The King of Fighters '97",
    .prom_size = 0x1000000,
    .prom = kof97_prom,
    .crom_size = 0,
    .crom_pairs = NULL,
    .srom = NULL,
    .m1 = NULL,
    .vrom = NULL,
};

/* Tableau de fonctions - généré automatiquement depuis kof97recomp_table.c */
static const ng_func_entry_t kof97_funcs[] = GENERATED_FUNCTIONS_TABLE;

int main(int argc, char **argv) {
    /* Charger la ROM */
    if (ng_load(&kof97_game) != 0) {
        fprintf(stderr, "Erreur de chargement de la ROM\n");
        return 1;
    }

    printf("KOF97 compilé et prêt à l'usage.\n");
    return ng_main(argc, argv, &kof97_game, kof97_funcs, sizeof(kof97_funcs)/sizeof(kof97_funcs[0]));
}
