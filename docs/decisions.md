# Décisions Techniques - KOF97 PSP

## 2026-12-30 - Nom du nouveau projet

L'utilisateur choisit `neogeo-psp-recomp` pour le nouveau projet et son
dossier local. Le choix du nom ne modifie pas les autorisations de publication.

## 2026-12-30 - Proposition d'instructions pour le nouveau dépôt

Préparer un fichier [AGENTS.md](../projet/AGENTS.md) directement utilisable à
la racine du futur dépôt, avec des règles de bootstrap quand les documents ou
outils manquent. Proposition à valider ; l'AGENTS.md racine de l'ancien dépôt
n'a pas été remplacé.

## 2026-12-30 - Proposition d'arborescence indépendante

Séparer les sources maintenues, les documents, les personnalisations IA,
les dépendances et les sorties locales. Réserver `private/` aux entrées à
préserver et `build/` à tous les produits d'outils ; choisir des destinations
documentaires par rôle, avec ADR et passation distinctes. Ne pas reproduire
`projet/` dans le nouveau dépôt ni dupliquer les skills. Proposition à valider,
sans migration effectuée : [contrat complet](../projet/09-arborescence-cible.md).

## 2026-12-30 - Proposition de redémarrage OpenCode/Magnitude

Recommander un dépôt Git neuf sans reprise d'historique pour éviter de
transférer les données suivies et les produits de build. La remédiation de
l'ancien dépôt reste distincte. Vérifier OpenCode, l'inférence locale et les
appels d'outils avant installation BMad et première story PSP synthétique.
Cette proposition n'est pas une création de dépôt ni une installation ;
voir [le guide](../projet/08-demarrage-opencode-local.md).

> Mise à jour du 2026-12-30 : la décision historique ci-dessous est suspendue,
> non validée. Elle confond une adresse 68000 avec l'adresse MIPS d'une
> fonction du runtime ; ne pas l'appliquer. Reprendre le diagnostic à partir
> d'observations reproductibles. Voir
> [le bilan de redémarrage](../projet/01-bilan.md).

## 2026-12-29 - Problème PC initial invalide

### Analyse
- Le runtime neogeorecomp est compilé dans le binaire PSP
- `exec_reset()` initialise le PC avec `ng_cpu.pc = ng_r32(4)`
- `ng_r32(4)` lit le vecteur reset de la PROM (offset 0x04)
- KOF97 a un vecteur reset invalide : `0x03f84350`
- Le PC saute à cette adresse → instruction MIPS invalide `0x446d8de6`

### Points d'entrée valides dans le code recompilé
- `0x0880403c` - début de `.text` section
- `0x08816f4c` - `bus_init()` (initialise mémoire)
- `0x08804604` - `ng_main()` (runtime main)

### Solution choisie
**Modifier `exec_reset()`** pour :
1. Lire le vecteur reset comme habituellement
2. Vérifier si l'adresse est valide (dans le code recompilé)
3. Si invalide, utiliser `0x08816f4c` (bus_init) comme point de démarrage

### Code à modifier
Dans `external/neogeorecomp/src/exec.c`, ligne 375-381 :

```c
void exec_reset(void) {
    memset(&ng_cpu, 0, sizeof(ng_cpu));
    ng_cpu.s = 1;
    ng_cpu.ipl = 7;
    ng_cpu.a[7] = ng_r32(0);
    
    // Original: ng_cpu.pc = ng_r32(4);
    // Nouveau code :
    uint32_t reset_addr = ng_r32(4);
    
    // Vérifier si l'adresse est dans le code recompilé
    // Code recompilé KOF97: 0x08804000 - 0x09000000 (environ)
    // Si l'adresse est dans cette plage, l'utiliser
    if (reset_addr >= 0x08804000 && reset_addr <= 0x09000000) {
        ng_cpu.pc = reset_addr;
    } else {
        // Vecteur reset invalide, utiliser bus_init
        fprintf(stderr, "[runtime] Invalid reset vector 0x%x, using bus_init\n", reset_addr);
        ng_cpu.pc = 0x08816f4c;  // bus_init
    }
}
```

### Alternative
Compiler le runtime comme librairie statique et créer un bootstrap qui appelle `ng_main()` avec les bons paramètres.

### Pourquoi cette solution ?
- Plus simple à implémenter
- Ne brise pas la logique du runtime pour d'autres jeux
- Permet de continuer avec la compilation actuelle
- Testable rapidement

### Prochaines étapes (suspendu)
1. Copier et modifier `exec.c` dans le conteneur de compilation
2. Recompiler KOF97 avec le runtime modifié
3. Tester avec PPSSPPHeadless
4. Si ça marche, optimiser et finaliser

## 2026-12-30 - Problème de liaison statique avec -nostdlib

### Analyse
Le lien statique échoue avec 200+ erreurs de références à des fonctions manquantes :
- **stdlib** : `printf`, `sprintf`, `fprintf`, `malloc`, `free`, `realloc`, `setjmp`, `longjmp`
- **math** : `__udivdi3`, `__floatsidf`, `__truncdfsf2`
- **C++** : `std::unique_ptr`, opérateurs de comparaison, constructeur de `std::cout`
- **CRT** : `_impure_ptr`

Le flag `-nostdlib` exclut les bibliothèques stdlib et CRT nécessaires.

### Solution explorée
Essayer un lien statique **sans** `-nostdlib`, en reliant explicitement les bibliothèques :
```bash
psp-gcc -Os -static ... -L/usr/local/pspdev/lib ... -lstdc++ -lgcc -lm -lpthread ...
```

### Résultat
Le problème persiste : `libgcc.a` est vide (contient une référence à `libgcc_stripped.a` qui n'existe pas). Le lien avec `libgcc.a` échoue avec "no such file".

### Options
1. Créer une `libgcc.a` minimale avec les fonctions nécessaires
2. Implémenter des stubs simples dans un fichier CRT custom
3. Modifier le script de compilation PSP pour utiliser un lien dynamique (non statique)
4. Utiliser un conteneur PSPdev différent avec une toolchain complète

### Décision en attente
L'utilisateur doit choisir une approche :
- **A** : Lien statique avec stubs custom (travail manuel, code critique)
- **B** : Lien quasi-statique (relier `libgcc.a` une fois réparé, mais moins statique)
- **C** : Lien dynamique (complètement non statique, abandon du `-static` et `-nostdlib`)

### Prochaines étapes
En attente de décision de l'utilisateur.
