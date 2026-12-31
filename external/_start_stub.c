/*
 * Stub de démarrage pour lien statique PRX PSP
 * Ce fichier fournit les symboles CRT attendus par les specs
 * Note : ne définit PAS _start car c'est géré par le CRT
 */

/* Déclarations manuelles pour éviter d'inclure psplib.h */
#include <stddef.h>
#include <stdint.h>

typedef uint32_t SceSize;
typedef int32_t SceUID;

/* Prototype minimal de la fonction main du runtime */
extern void exec_main(void);

/* Point d'entrée PRX - appelé par le système PSP */
/* Note : le CRT fourni par pspdev définit _start, donc nous ne le définissons pas ici */
extern void _start(void);

/* Initialisation propre */
extern void _init(void);

/* Finalisation propre */
extern void _fini(void);
