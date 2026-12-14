# vDiag: danh sách task chi tiết

Đánh số theo `docs/backlog.md` trong repo `ECU_ECM`. Làm theo thứ tự.

**Mỗi ticket:** tách nhánh `feature/VD-xxx-ten` từ `develop`, code, test, mở PR, nhắn "review VD-xxx".
**Xong khi:** đạt mục *Nghiệm thu*, `make test` và `make asan` qua.
**Quy tắc chung:** `src/core/` không `printf`, không `malloc`. Kiểm tra mọi giá trị trả về.

Test tự động đã có cho VD-001, 002, 003. Các ticket sau bạn tự viết test trong `tests/unit/test_*.c` hoặc `tests/cli/`.

---

## Sprint 1: CLI

### [ ] VD-001: Vòng lặp menu và đọc lựa chọn an toàn (3 giờ)
Nhánh `feature/VD-001-menu-loop`

**Việc cần làm**
1. Bọc menu trong vòng lặp.
2. Viết hàm đọc một dòng bằng `fgets`, đổi số bằng `strtol`.
3. `switch` theo lựa chọn. Xử lý dòng dài hơn bộ đệm và EOF.
4. Thêm `VD-001` vào `tests/enabled.txt`.

| Đầu vào | Đầu ra |
|---|---|
| `1`, `2`, `3` | `chua lam`, hiện lại menu |
| `0`, Ctrl+D | Thoát, mã 0 |
| `abc`, `1abc`, dòng trống, `9`, `-1`, số quá lớn | `Lua chon khong hop le` |

**Nghiệm thu:** dòng rất dài chỉ báo lỗi một lần.

### [ ] VD-002: Tách module menu (2 giờ)
Nhánh `feature/VD-002-menu-module`, sau VD-001

**Việc cần làm**
1. Tạo `src/pc/menu.h` (header guard) và `src/pc/menu.c`.
2. Đổi số lựa chọn thành `enum`.
3. Hàm nội bộ khai báo `static`; `main.c` chỉ còn điều phối.

**Đầu vào/ra:** giống hệt VD-001.
**Nghiệm thu:** VD-001 và VD-002 cùng PASS.

### [ ] VD-003: Thông tin hệ thống (2 giờ)
Nhánh `feature/VD-003-sysinfo`, sau VD-002

**Việc cần làm:** thêm mục `4. Thong tin he thong`, lấy giá trị từ `sizeof` và `<limits.h>`.

**Đầu vào:** `4`. **Đầu ra** (mỗi dòng `ten=gia_tri`, ví dụ trên Linux 64 bit):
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
**Nghiệm thu:** dùng `%zu` cho `sizeof`; không gõ số cứng.

### [ ] VD-004: Lưu đồ menu (1 giờ)
Nhánh `feature/VD-004-flowchart`

**Việc cần làm:** vẽ lưu đồ Mermaid trong `docs/luu_do.md`.
**Nghiệm thu:** có đủ nhánh hợp lệ, nhập sai, dòng quá dài, EOF.

---

## Sprint 2: dữ liệu và số học an toàn

### [ ] VD-005: Macro test `CHECK` (2 giờ)
**Việc cần làm:** viết `tests/unit/check.h` với `CHECK(cond)`, `CHECK_EQ(a, b)`, bộ đếm lỗi.

| Đầu vào | Đầu ra |
|---|---|
| Điều kiện đúng | Không in gì |
| Điều kiện sai | `file:dong: CHECK failed: <bieu thuc>`, chương trình trả mã khác 0 |

**Nghiệm thu:** dùng được trong `if/else` không ngoặc; hiểu vì sao cần `do { } while (0)`.

### [ ] VD-006: Mã hóa và giải mã PID (4 giờ)
**Việc cần làm:** `include/obd.h`, `src/core/obd.c`, `tests/unit/test_obd.c`.
```c
bool obd_encode(uint8_t pid, int32_t value, uint8_t out[], size_t out_size, size_t *out_len);
bool obd_decode(uint8_t pid, const uint8_t in[], size_t in_len, int32_t *value);
```
| PID | Ý nghĩa | Byte | Khoảng | Giải mã |
|---|---|---|---|---|
| 0x05 | Nhiệt độ nước °C | 1 | −40..215 | A − 40 |
| 0x0C | RPM | 2 | 0..16383 | (256·A + B) / 4 |
| 0x0D | km/h | 1 | 0..255 | A |

| Đầu vào | Đầu ra |
|---|---|
| encode(0x0C, 1726) | `1A F8`, len 2 |
| decode(0x05, `7B`) | 83 |
| encode(0x0D, 256) | `false`, không ghi `out` |
| PID lạ, bộ đệm thiếu, `NULL` | `false` |

**Nghiệm thu:** test đủ giá trị nhỏ nhất, lớn nhất, ngoài khoảng.

### [ ] VD-007: Sensor giả lập (3 giờ)
**Việc cần làm:** `include/sensor.h`, `src/core/sensor.c`, test.
```c
typedef struct { int32_t rpm; int32_t speed_kmh; int32_t coolant_c; } sensor_data_t;
void sensor_init(sensor_data_t *s);
void sensor_step(sensor_data_t *s, uint32_t tick);
```
**Đầu vào:** `tick`. **Đầu ra:** giá trị mới trong `s`. Khởi tạo 800 rpm, 0 km/h, 25 °C. Không dùng `rand`.
**Nghiệm thu:** 100000 bước, kể cả `tick` gần `UINT32_MAX`, không ra ngoài khoảng.

---

## Sprint 3: bus CAN ảo và OBD mode 01

### [ ] VD-008: Ring buffer khung CAN (3 giờ)
**Việc cần làm:** `include/can.h` (`can_frame_t`: `id`, `dlc`, `data[8]`), `include/ringbuf.h`, `src/core/ringbuf.c` với `rb_init`, `rb_put`, `rb_get`, `rb_count`. Sức chứa 16.

| Đầu vào | Đầu ra |
|---|---|
| put khi đầy | `false`, dữ liệu cũ giữ nguyên |
| get khi rỗng | `false` |
| put A, B; get, get | A rồi B |

**Nghiệm thu:** test quay vòng ít nhất 3 lần.

### [ ] VD-009: Bus CAN ảo (3 giờ)
**Việc cần làm:** `can_bus_t` gồm `send`, `receive`, `ctx`; `src/pc/bus_virtual.c` nối hai đầu tester và ECU bằng hai ring buffer.
**Đầu vào:** khung gửi từ một đầu. **Đầu ra:** chỉ đầu kia nhận được.
**Nghiệm thu:** 3 khung đến đúng thứ tự; không nhận lại khung của mình; `dlc > 8` bị từ chối.

### [ ] VD-010: ISO-TP Single Frame (3 giờ)
**Việc cần làm:** `include/isotp.h`, `src/core/isotp.c`: đóng và mở single frame. DLC 8, đệm `00`.

| Đầu vào | Đầu ra |
|---|---|
| `01 0C` | `02 01 0C 00 00 00 00 00` |
| khung `04 41 0C 1A F8 00 00 00` | `41 0C 1A F8` |
| payload 0 hoặc 8 byte | lỗi |
| khung độ dài 0, lớn hơn 7, hoặc DLC thiếu | lỗi |

**Nghiệm thu:** mỗi dòng trong bảng là một test.

### [ ] VD-011: OBD mode 01 đầu cuối (5 giờ)
**Việc cần làm:** ECU nhận request ID `7DF`, trả ID `7E8`; menu 1-3 đi qua bus.

| Menu | Request | Response | Màn hình |
|---|---|---|---|
| 1 | `02 01 0C` | `04 41 0C A B` | `RPM=...` |
| 2 | `02 01 0D` | `03 41 0D A` | `SPEED=... km/h` |
| 3 | `02 01 05` | `03 41 05 A` | `COOLANT=... C` |
| (PID 00) | `02 01 00` | `06 41 00 08 18 00 00` | |

**Nghiệm thu:** PID lạ thì ECU im lặng, tester in `NO DATA` sau số vòng cố định.

---

## Sprint 4: nhiều khung, VIN, DTC

### [ ] VD-012: ISO-TP gửi nhiều khung (5 giờ)
**Việc cần làm:** state machine phía gửi: `IDLE → WAIT_FC → SENDING_CF → DONE/ERROR`.
**Đầu vào:** payload 8..4095 byte. **Đầu ra:**
- First Frame: byte 0 = `0x10 | (len >> 8)`, byte 1 = `len & 0xFF`, rồi 6 byte dữ liệu.
- Chờ Flow Control `30 00 00` (chỉ hỗ trợ BS=0, STmin=0).
- Consecutive Frame: `0x20 | SN`, 7 byte. SN từ 1, sau 15 về 0.

**Nghiệm thu:** 20 byte cho FF `10 14`, CF `21`, CF `22`; không có FC sau 1000 tick thì `ERROR`.

### [ ] VD-013: ISO-TP nhận, Flow Control, timeout (5 giờ)
**Việc cần làm:** phía nhận: gom FF và CF vào bộ đệm do người gọi cấp; gửi FC sau FF.
**Đầu vào:** các khung CAN. **Đầu ra:** payload hoàn chỉnh hoặc mã lỗi (`enum`).

| Tình huống | Đầu ra |
|---|---|
| Đủ khung | payload đúng từng byte |
| Sai SN, mất một CF | lỗi, hủy phiên |
| Quá 1000 tick giữa hai khung | timeout |
| Payload lớn hơn bộ đệm | gửi FC overflow `32`, báo lỗi |

**Nghiệm thu:** vòng gửi/nhận khớp với độ dài 8, 20, 128, 4095.

### [ ] VD-014: Mode 09 PID 02, VIN (3 giờ)
**Đầu vào:** `09 02`. **Đầu ra:** `49 02 01` + 17 byte VIN ASCII (tổng 20 byte, 3 khung).
**Việc cần làm:** ECU trả VIN; tester ghép khung, kiểm tra VIN đủ 17 ký tự, chỉ chữ và số, không có I, O, Q.
**Nghiệm thu:** in `VIN=...`; VIN sai định dạng thì báo lỗi. FC của tester gửi trên ID `7E0`.

### [ ] VD-015: Kho DTC (4 giờ)
**Việc cần làm:** `include/dtc.h`, `src/core/dtc.c`: `dtc_add`, `dtc_clear`, `dtc_count`, `dtc_get`. Mảng tĩnh tối đa 32 mã.

| Đầu vào | Đầu ra |
|---|---|
| `"P0301"` | 2 byte `03 01` |
| `03 01` | `"P0301"` |
| Thêm mã trùng | không tăng số lượng |
| Thêm mã thứ 33, mã sai định dạng | `false` |

**Nghiệm thu:** test đủ 4 nhóm P, C, B, U.

### [ ] VD-016: Mode 03 và 04 (3 giờ)

| Đầu vào | Đầu ra |
|---|---|
| `03` (không có mã) | `43 00` |
| `03` (P0301, P0420) | `43 02 03 01 04 20` |
| `04` | `44` |

**Nghiệm thu:** 0, 2, 5 mã đều đúng (5 mã phải đi nhiều khung); sau `04`, `03` trả `43 00`.

---

## Sprint 5: UDS (request `7E0`, response `7E8`, lỗi `7F SID NRC`)

### [ ] VD-017: Session và Tester Present (4 giờ)
**Việc cần làm:** `src/core/uds.c` với bảng `{sid, con trỏ hàm}`.

| Đầu vào | Đầu ra |
|---|---|
| `10 01`, `10 03` | `50 01` / `50 03` + `00 32 01 F4` |
| `3E 00` | `7E 00` |
| SID lạ | `7F SID 11` |
| Sub-function lạ | `7F SID 12` |
| Sai độ dài | `7F SID 13` |

**Nghiệm thu:** extended session tự về default sau 5000 tick không có request.

### [ ] VD-018: Đọc và ghi DID (4 giờ)
**Việc cần làm:** bảng DID: `F190` (VIN, chỉ đọc), `0200` (2 byte, đọc/ghi).

| Đầu vào | Đầu ra |
|---|---|
| `22 F1 90` | `62 F1 90` + VIN |
| `2E 02 00 12 34` (extended, đã mở khóa) | `6E 02 00` |
| DID lạ | NRC 31 |
| Ghi ở default session | NRC 7F |
| Ghi khi chưa mở khóa | NRC 33 |

**Nghiệm thu:** đọc lại đúng giá trị vừa ghi. Phần mở khóa giả lập bằng cờ cho tới VD-019.

### [ ] VD-019: Security Access (4 giờ)
**Việc cần làm:** `27 01` xin seed, `27 02` gửi key. `key = rotl16(seed, 3) ^ 0xA5C3`. Chỉ để học, không an toàn cho sản phẩm thật.

| Đầu vào | Đầu ra |
|---|---|
| `27 01` | `67 01` + 2 byte seed |
| `27 02` + key đúng (seed `12 34` → `34 63`) | `67 02` |
| Key sai | NRC 35 |
| Sai lần thứ 3 | NRC 36, khóa đến khi khởi động lại |
| `27 02` khi chưa xin seed | NRC 24 |

**Nghiệm thu:** về default session thì khóa lại.

### [ ] VD-020: Đọc và xóa DTC qua UDS (3 giờ)

| Đầu vào | Đầu ra |
|---|---|
| `19 02 mask` | `59 02 FF` + mỗi DTC 4 byte (`03 01 00 status`) |
| Không mã nào khớp mask | `59 02 FF` |
| `14 FF FF FF` | `54` |

**Nghiệm thu:** dùng chung kho DTC với VD-015; lọc đúng theo `status & mask`.

---

## Sprint 6: file, log, báo cáo

### [ ] VD-021: Đọc `ecu.cfg` (3 giờ)
**Đầu vào:** file `data/ecu.cfg`, mỗi dòng `key=value` (`vin`, `rpm_idle`, `coolant_start`), `#` là chú thích.
**Đầu ra:** struct cấu hình; lỗi in ra `stderr` dạng `ecu.cfg:<dong>: <ly do>`.
**Nghiệm thu:** file thiếu, rỗng, dòng quá dài, key lạ, số tràn đều không crash; dùng giá trị mặc định.

### [ ] VD-022: Đọc `dtc.csv` (3 giờ)
**Đầu vào:** `code,status,mo_ta`. **Đầu ra:** bảng DTC trong `malloc`/`realloc`, sắp xếp bằng `qsort`, tra bằng `bsearch`.
**Nghiệm thu:** bỏ qua và đếm dòng hỏng; không rò bộ nhớ (ASan).

### [ ] VD-023: Logger (5 giờ)
**Đầu vào:** khung CAN và tick.
**Đầu ra:**
- Text: `(12) 7DF#02010C0000000000`
- Nhị phân: tick (4 byte LE), id (4 byte LE), dlc (1 byte), data (dlc byte)

**Nghiệm thu:** vượt kích thước giới hạn thì đổi tên file cũ và mở file mới; không `fwrite` nguyên struct; kiểm tra cả `fclose`.

### [ ] VD-024: Replay và hexdump (4 giờ)
**Đầu vào:** `--replay <log>`, `--hexdump <file>`.
**Đầu ra:** replay đưa các request cho ECU và so response với log; hexdump in offset, 16 byte hex, cột ASCII.
**Nghiệm thu:** replay log vừa ghi với cùng cấu hình cho 0 sai khác; file cụt báo lỗi rõ.

### [ ] VD-025: Báo cáo thống kê (3 giờ)
**Đầu vào:** ma trận `[3][N]` mẫu RPM, tốc độ, nhiệt độ.
**Đầu ra:** `report.txt` (UTF-8, tiếng Việt) có min, max, trung bình, trung vị.
**Nghiệm thu:** đúng với N = 0, 1, chẵn, lẻ; ghi qua file tạm rồi `rename`.

---

## Sprint 7-8: hoàn thiện

### [ ] VD-026: Kiểu mờ và thư viện tĩnh (4 giờ)
**Việc cần làm:** đổi ring buffer và kho DTC thành kiểu mờ (người gọi cấp bộ nhớ, ví dụ qua pool tĩnh); thêm target `make lib`.
**Đầu ra:** `build/libvdiag_core.a`.
**Nghiệm thu:** `nm -u build/libvdiag_core.a` không có `printf`, `malloc`, `free`.

### [ ] VD-027: Phân tích tĩnh và GDB (4 giờ)
**Việc cần làm:** chạy `gcc -fanalyzer` và `cppcheck`; dùng GDB đặt breakpoint, `watch`, `x/16xb`, `backtrace`.
**Đầu ra:** `docs/debug.md` ghi từng cảnh báo, cách sửa, và một phiên GDB.
**Nghiệm thu:** không còn cảnh báo thật.

### [ ] VD-028: Tài liệu và phát hành (4 giờ)
**Việc cần làm:** README, lưu đồ ISO-TP, `docs/hanh_vi.md` (hành vi undefined, unspecified, implementation-defined), bảng phủ kiến thức trong `docs/de-bai.md` ghi rõ file và hàm.
**Đầu ra:** PR `develop` vào `main`, tag `v1.0`.
**Nghiệm thu:** clone mới rồi `make && make test && make asan` qua.
