#include <stdio.h>
#include <stdlib.h>

static void print_menu(void)
{
    puts("=== vDiag ===");
    puts("1. Doc RPM");
    puts("2. Doc toc do");
    puts("3. Doc nhiet do nuoc");
    puts("0. Thoat");
}

int main(void)
{
    print_menu();
    return EXIT_SUCCESS;
}
