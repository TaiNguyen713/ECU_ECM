#!/bin/sh
BIN="$1"
die() { echo "  $1"; exit 1; }
out=$(printf '4\n0\n' | timeout 2 "$BIN" 2>&1) || die "chuong trinh khong thoat dung"
for want in "CHAR_BIT=$(getconf CHAR_BIT)" "sizeof(int)=4" "INT_MIN=-2147483648" "INT_MAX=2147483647" "UINT_MAX=4294967295"; do
    printf '%s\n' "$out" | grep -qxF "$want" || die "thieu dong: $want"
done
exit 0
