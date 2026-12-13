#!/bin/sh
BIN="$1"
run() { printf '%b' "$1" | timeout 2 "$BIN" 2>&1; }
count() { printf '%s\n' "$1" | grep -c "$2"; }
die() { echo "  $1"; exit 1; }

out=$(run '1\n0\n') || die "nhap 1 roi 0: phai thoat ma 0"
[ "$(count "$out" 'chua lam')" -eq 1 ] || die "nhap 1: thieu 'chua lam'"
[ "$(count "$out" '=== vDiag ===')" -eq 2 ] || die "menu phai hien lai dung 1 lan"

for bad in 'abc' '1abc' '' '9' '-1' '99999999999999999999' '1111111111111111111111111111111111111111111111111111111111111111111111111111111111111111'; do
    out=$(run "$bad\n0\n") || die "nhap '$bad': chuong trinh khong thoat dung"
    [ "$(count "$out" 'Lua chon khong hop le')" -eq 1 ] || die "nhap '$bad': phai bao loi dung 1 lan"
done

out=$(run '') || die "Ctrl+D: phai thoat ma 0, khong lap vo han"
exit 0
