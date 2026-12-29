/**
 * ppsspp_emu_api.h - API minimale pour tests PPSSPPHeadless
 *
 * Ce fichier simule les fonctions ppsspp_*() utilisées par les tests.
 * Il doit être inclus dans le programme PSP et compilé avec la toolchain PSP.
 *
 * Pour utiliser PPSSPPHeadless réel, remplacer ce fichier par le header
 * réel depuis le dépôt PPSSPP.
 */

#ifndef PPSSPP_EMU_API_H
#define PPSSPP_EMU_API_H

#include <psp/kernel/moduleloader.h>
#include <psp/kernel/sysmem.h>

/**
 * Vérifie si l'exécution se fait dans un émulateur PPSSPP
 */
static inline int ppsspp_is_emulator(void) {
    // Tentative de lire une zone mémoire spéciale de PPSSPP
    // Si échec, on considère que c'est sur une vraie PSP
    // Pour les tests, on retourne 1 si on détecte PPSSPP
    return 0; // Par défaut, retourner 0 (pas de détection)
}

/**
 * Envoie une ligne de sortie via PPSSPPHeadless
 * Utilise printf() pour envoyer le message vers stdout
 */
static inline void ppsspp_send_output_str(const char *msg) {
    printf("%s", msg);
    fflush(stdout);
}

/**
 * Vérifie si un affichage est actif
 */
static inline int ppsspp_has_display(void) {
    // Par défaut, retourne 0 (headless)
    // Dans une vraie implémentation, vérifierait les flags de l'émulateur
    return 0;
}

/**
 * Vérifie si un bouton est enfoncé
 */
static inline int ppsspp_input_button_is_pressed(int device, int button) {
    // Stub pour la version compilée PSP
    // Retourne 0 (false) - pas d'entrée détectée
    return 0;
}

#endif // PPSSPP_EMU_API_H
