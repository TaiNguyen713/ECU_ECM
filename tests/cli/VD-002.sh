#!/bin/sh
die() { echo "  $1"; exit 1; }
[ -f src/pc/menu.c ] || die "thieu src/pc/menu.c"
[ -f src/pc/menu.h ] || die "thieu src/pc/menu.h"
grep -q '#ifndef' src/pc/menu.h || die "menu.h thieu header guard"
grep -q 'print_menu *(.*)' src/pc/main.c && grep -q 'static.*print_menu' src/pc/main.c && die "print_menu van nam trong main.c"
exit 0
