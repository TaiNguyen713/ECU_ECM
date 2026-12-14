# Sprint 2: du lieu va so hoc an toan

Code sprint nay nam trong `src/core/` va `include/`: khong `printf`, khong `malloc`.
Unit test dat trong `tests/unit/test_*.c`, `make test` tu dong chay.

## VD-005: Macro test `CHECK`
**Nhanh:** `feature/VD-005-test-macro` | **Uoc luong:** 2 gio

**Yeu cau:** `tests/unit/check.h` co `CHECK(cond)` va `CHECK_EQ(a, b)`; in `__FILE__`, `__LINE__`; dem so loi; `main` tra khac 0 neu co loi. Macro an toan khi dung trong `if/else` khong co ngoac.

**Dau vao / dau ra:** dieu kien dung thi im lang; sai thi in `ten_file:dong: CHECK failed: <bieu thuc>`.

## VD-006: Ma hoa va giai ma PID
**Nhanh:** `feature/VD-006-pid-codec` | **Uoc luong:** 4 gio

**Giao dien** (`include/obd.h`)
```c
bool obd_encode(uint8_t pid, int32_t value, uint8_t out[], size_t out_size, size_t *out_len);
bool obd_decode(uint8_t pid, const uint8_t in[], size_t in_len, int32_t *value);
```

**Quy tac**
| PID | Ten | So byte | Khoang | Cong thuc giai ma |
|---|---|---|---|---|
| 0x05 | Nhiet do nuoc (C) | 1 | -40..215 | A - 40 |
| 0x0C | RPM | 2 | 0..16383 | (256*A + B) / 4 |
| 0x0D | Toc do (km/h) | 1 | 0..255 | A |

**Vi du**
| Dau vao | Dau ra |
|---|---|
| encode(0x0C, 1726) | `1A F8`, len 2 |
| decode(0x05, `7B`) | 83 |
| decode(0x0D, `3C`) | 60 |
| encode(0x0D, 256) | `false`, khong ghi `out` |
| PID la, bo dem thieu, `NULL` | `false` |

## VD-007: Sensor gia lap
**Nhanh:** `feature/VD-007-sensor` | **Uoc luong:** 3 gio

**Giao dien** (`include/sensor.h`)
```c
typedef struct { int32_t rpm; int32_t speed_kmh; int32_t coolant_c; } sensor_data_t;
void sensor_init(sensor_data_t *s);
void sensor_step(sensor_data_t *s, uint32_t tick);
```

**Yeu cau:** khoi tao 800 rpm, 0 km/h, 25 C. Moi buoc thay doi theo `tick` (khong dung `rand`, de test lap lai duoc). Gia tri luon nam trong khoang cua VD-006.

**Test:** chay 100000 buoc, ke ca `tick` gan `UINT32_MAX`, khong gia tri nao ra ngoai khoang.
