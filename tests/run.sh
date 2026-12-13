#!/bin/sh
# Chay cac test CLI co ten trong tests/enabled.txt, sau do chay unit test.
BIN="$1"
fail=0

for name in $(grep -v '^#' tests/enabled.txt); do
    if sh "tests/cli/$name.sh" "$BIN"; then
        echo "PASS $name"
    else
        echo "FAIL $name"
        fail=1
    fi
done

for src in tests/unit/test_*.c; do
    [ -e "$src" ] || continue
    exe="build/$(basename "$src" .c)"
    # shellcheck disable=SC2086
    if $CC $CFLAGS "$src" $(ls src/core/*.c 2>/dev/null) -o "$exe" && "$exe"; then
        echo "PASS $src"
    else
        echo "FAIL $src"
        fail=1
    fi
done

exit $fail
