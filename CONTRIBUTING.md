# Quy trinh lam viec

## Vai tro
- **Dev (ban):** nhan ticket, viet code, viet test, mo PR.
- **Reviewer (Claude trong chat):** review branch, yeu cau sua, duyet.

## Nhanh
| Nhanh | Y nghia |
|---|---|
| `main` | Ban phat hanh, chi nhan merge tu `develop` khi xong sprint |
| `develop` | Nhanh tich hop |
| `feature/VD-xxx-ten-ngan` | Moi ticket mot nhanh, tach tu `develop` |
| `fix/VD-xxx-ten-ngan` | Sua loi |

## Mot vong ticket
```bash
git switch develop && git pull
git switch -c feature/VD-001-menu-loop
# code, test
make test && make asan
git add -p && git commit -m "VD-001: lap menu va doc lua chon an toan"
git push -u origin feature/VD-001-menu-loop
```
1. Mo Pull Request vao `develop`.
2. Nhan cho reviewer: "review VD-001" (kem ten nhanh hoac link PR).
3. Sua theo nhan xet, commit them, push lai.
4. Duoc duyet va CI xanh thi **Squash and merge**, xoa nhanh.

## Commit
`VD-xxx: mo ta ngan bat dau bang dong tu`

## Muc nhan xet khi review
- **[blocker]** sai chuc nang, UB, loi bo nho: phai sua.
- **[major]** thiet ke, thieu kiem tra loi: phai sua.
- **[minor]** dat ten, de doc: nen sua.
- **[question]** can ban giai thich.

## Definition of Done
Dat moi tieu chi trong ticket, `make test` va `make asan` qua, CI xanh, khong con blocker/major.

## Ket thuc sprint
Merge `develop` vao `main` qua PR, gan tag `v0.<sprint>`.
