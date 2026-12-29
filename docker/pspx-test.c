#include <stdint.h>
#include <pspiopad.h>
#include <pspiofifo.h>
#include <pspkernel.h>
#include <psppower.h>

PSP_MODULE_INFO("Test", 0, 1, 0);
PSP_MAIN_THREAD_ATTR(0);
PSP_HEAP(64MB);

static void test_run(void)
{
    int i;
    
    // Affiche sur le PAD
    sceKernelDelayThread(100000);
    
    // Vérifions si on peut accéder aux périphériques
    uint32_t btns = scePadGetButtons();
    printf("Pad buttons: 0x%x\n", btns);
    
    sceKernelDelayThread(5000000);
}

int main(int argc, char *argv[])
{
    printf("Test PSP start\n");
    test_run();
    return 0;
}
