#include <stdint.h>
#include <stdlib.h>

/* Variables internes du runtime - déclarées ici pour le stub */
static int64_t ng_cycles = 0;

/* Stub audio - silences le son pour test vidéo/entrée uniquement */
int audio_init(const uint8_t *m1, size_t m1_size, const uint8_t *sm1,
               const uint8_t *const *vroms, const size_t *vrom_sizes, int nvrom) {
    (void)m1; (void)m1_size; (void)sm1;
    (void)vroms; (void)vrom_sizes; (void)nvrom;
    return 0;
}

void audio_sync(void) {
    (void)ng_cycles;
    /* Stub : rien à faire */
}

size_t audio_take_samples(int16_t *out, size_t max_frames) {
    (void)out; (void)max_frames;
    (void)ng_cycles;
    /* Stub : retourne 0 frames */
    return 0;
}

void audio_shutdown(void) {
    /* Stub */
}

void audio_select_bios_rom(int bios) {
    (void)bios;
}

void audio_reset(void) {
    (void)ng_cycles;
}

uint8_t audio_reply(void) {
    return 0;
}

void audio_command(uint8_t cmd) {
    (void)cmd;
}

void audio_mute(void) {
    /* Stub */
}
