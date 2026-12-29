# Mission : tester un binaire PSP avec PPSSPPHeadless

## Contexte
Tester le programme PSP de ce projet depuis le terminal uniquement (Linux/WSL),
sans fenêtre ni affichage, avec PPSSPPHeadless.

## 1. Préparer l'émulateur (une seule fois)
Vérifier d'abord si PPSSPPHeadless est déjà compilé. Sinon, le compiler hors du
dépôt du projet :

    sudo apt install build-essential cmake git libsdl2-dev libgl1-mesa-dev libglew-dev libfontconfig1-dev
    git clone --recursive https://github.com/hrydgard/ppsspp.git
    cd ppsspp
    cmake -S . -B build -DHEADLESS=ON -DCMAKE_BUILD_TYPE=Release
    cmake --build build --target PPSSPPHeadless -j$(nproc)

Lancer ensuite `./build/PPSSPPHeadless --help` et se fier aux options affichées.
Ne jamais committer ni pousser dans le dépôt PPSSPP.

## 2. Instrumenter le programme
L'écran n'est pas visible : `pspDebugScreenPrintf` ne sert à rien pour les tests.

- Copier `ppsspp_emu_api.h` (présent dans le dépôt PPSSPP) dans le projet.
- Envoyer les résultats avec `ppsspp_send_output_str()`, après avoir vérifié
  `ppsspp_is_emulator()`.
- Ignorer affichage et attentes de vblank si `ppsspp_has_display()` est faux.
- Afficher une ligne par vérification : `[OK] nom` ou `[FAIL] nom : attendu X, obtenu Y`.
- Terminer par `TEST_RESULT: PASS` ou `TEST_RESULT: FAIL`, puis appeler
  `sceKernelExitGame()`.
- Garder le programme utilisable sur une vraie PSP.

## 3. Exécuter
Recompiler l'EBOOT avec la toolchain du projet, puis :

    ./build/PPSSPPHeadless --timeout=30 -l chemin/vers/EBOOT.PBP 2>&1 | tee test.log
    grep -q "TEST_RESULT: PASS" test.log

## 4. Interpréter
- Succès uniquement si `TEST_RESULT: PASS` figure dans le log.
- Ne pas se fier au code de retour de l'émulateur, qui peut valoir 0 après un timeout.
- Marqueur absent : considérer le test en échec (crash, blocage ou timeout),
  puis analyser `test.log`.
- Au premier essai, vérifier que les messages du programme apparaissent bien
  dans le log.

## 5. Limites
- Un test réussi dans PPSSPP ne valide pas le comportement sur PSP 1000.
- Le code personnalisé pour le Media Engine ou le VME doit être testé sur la
  console réelle.
- Ne pas mesurer les performances avec l'émulateur.

## 6. Compte rendu
Indiquer la commande lancée, les lignes utiles du log, le résultat, et ce qui
n'a pas pu être vérifié. Ne jamais annoncer un succès sans l'avoir constaté
dans le log.