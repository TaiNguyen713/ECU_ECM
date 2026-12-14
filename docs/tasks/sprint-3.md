# Sprint 3: bus CAN ao va OBD mode 01

## VD-008: Ring buffer khung CAN
**Nhanh:** `feature/VD-008-ringbuf` | **Uoc luong:** 3 gio

**Giao dien:** `include/can.h` (xem de bai) va `include/ringbuf.h` voi `rb_init`, `rb_put`, `rb_get`, `rb_count`. Suc chua 16 khung, khong `malloc`.

**Dau vao / dau ra:** put khi day tra `false`; get khi rong tra `false`; thu tu FIFO; quay vong dung.

## VD-009: Bus CAN ao
**Nhanh:** `feature/VD-009-virtual-bus` | **Uoc luong:** 3 gio

**Yeu cau:** hai dau `tester` va `ecu`, moi dau la mot `can_bus_t` (con tro ham). Khung gui tu dau nay chi den dau kia.

**Test:** gui 3 khung tu tester, ecu nhan du 3 theo thu tu; tester khong nhan lai khung cua minh.

## VD-010: ISO-TP Single Frame
**Nhanh:** `feature/VD-010-isotp-sf` | **Uoc luong:** 3 gio

**Dau vao / dau ra** (DLC luon 8, byte thua dem `00`)
| Dau vao | Dau ra |
|---|---|
| payload `01 0C` | `02 01 0C 00 00 00 00 00` |
| khung `04 41 0C 1A F8 00 00 00` | payload `41 0C 1A F8` |
| payload 0 byte hoac 8 byte | loi |
| khung co do dai 0 hoac lon hon 7, hoac DLC ngan hon do dai | loi |

## VD-011: OBD mode 01 tu dau den cuoi
**Nhanh:** `feature/VD-011-mode01` | **Uoc luong:** 5 gio

**Dau vao / dau ra**
| Menu | Request (ID 7DF) | Response (ID 7E8) | Man hinh |
|---|---|---|---|
| 1 | `02 01 0C` | `04 41 0C xx xx` | `RPM=<so>` |
| 2 | `02 01 0D` | `03 41 0D xx` | `SPEED=<so> km/h` |
| 3 | `02 01 05` | `03 41 05 xx` | `COOLANT=<so> C` |

**Yeu cau:** ECU ho tro them PID 00 (tra `08 18 00 00`). PID khong ho tro thi ECU khong tra loi va tester in `NO DATA`.
