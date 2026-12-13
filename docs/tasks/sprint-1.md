# Sprint 1: nen mong CLI

Muc tieu: mot chuong trinh menu khong the bi lam hong bang ban phim.

---

## VD-001: Lap menu va doc lua chon an toan
**Nhanh:** `feature/VD-001-menu-loop` | **Uoc luong:** 3 gio

**Yeu cau**
- R1. Hien menu, doc mot dong, xu ly, lap lai den khi chon `0`.
- R2. Doc bang `fgets`, chuyen so bang `strtol`. Khong dung `scanf`.
- R3. Viet ham `static bool read_choice(int *out)` hoac thiet ke tuong duong, phan biet duoc "nhap sai" va "het dau vao".
- R4. Dong dai hon bo dem chi bao loi **mot lan**.

**Dau vao / dau ra**
| Dau vao | Dau ra | Sau do |
|---|---|---|
| `1`, `2`, `3` | `chua lam` | Hien lai menu |
| `0` | (khong) | Thoat ma 0 |
| `abc`, `1abc`, dong trong, `9`, `-1`, so qua lon | `Lua chon khong hop le` | Hien lai menu |
| Ctrl+D | (khong) | Thoat ma 0 |

**Xong khi:** them `VD-001` vao `tests/enabled.txt`, `make test` va `make asan` qua.

---

## VD-002: Tach module menu
**Nhanh:** `feature/VD-002-menu-module` | **Uoc luong:** 2 gio | **Phu thuoc:** VD-001

**Yeu cau**
- `menu.h` co header guard va chi khai bao nhung gi `main.c` can.
- Lua chon menu la `enum`, khong dung so tran trong `switch`.
- Ham noi bo cua `menu.c` la `static`.

**Dau vao / dau ra:** hanh vi giong het VD-001.

**Xong khi:** `VD-001` va `VD-002` cung qua.

---

## VD-003: In thong tin kieu du lieu
**Nhanh:** `feature/VD-003-sysinfo` | **Uoc luong:** 2 gio | **Phu thuoc:** VD-002

**Yeu cau:** them muc `4. Thong tin he thong`. Lay gia tri tu `sizeof` va `<limits.h>`, khong go so cung.

**Dau ra** (moi dong dung dang `ten=gia_tri`, khong co khoang trang)
```
CHAR_BIT=8
sizeof(char)=1
sizeof(short)=2
sizeof(int)=4
sizeof(long)=8
INT_MIN=-2147483648
INT_MAX=2147483647
UINT_MAX=4294967295
```

**Cau hoi review:** dung format nao cho `sizeof` va vi sao? `sizeof(long)` tren Windows co giong khong?

---

## VD-004: Luu do menu
**Nhanh:** `feature/VD-004-flowchart` | **Uoc luong:** 1 gio

**Dau ra:** `docs/luu_do.md` co luu do (Mermaid) cho vong lap menu, gom ca nhanh nhap sai va EOF.
