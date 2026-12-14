# Bài tập lớn: vDiag, ECU ảo và máy chẩn đoán trên laptop

Áp dụng kiến thức của hai sách:

- **[GT]** *Giáo trình Ngôn ngữ lập trình C* (Trương Ngọc Sơn và cộng sự, HCMUTE, 2020), 8 chương.
- **[EC]** *Effective C* (Robert C. Seacord, 2020), 11 chương.

## 1. Đề bài

Viết bằng C17 một chương trình dòng lệnh gồm hai phía:

- **ECU ảo:** giả lập cảm biến (RPM, tốc độ, nhiệt độ nước), lưu mã lỗi (DTC), trả lời yêu cầu OBD2 và một tập con UDS.
- **Tester:** máy chẩn đoán có menu, gửi yêu cầu, giải mã phản hồi, ghi log, xuất báo cáo.

Hai phía chỉ nói chuyện qua **bus CAN ảo** (hàng đợi trong RAM). Không cần phần cứng. Sau này đưa lên vi điều khiển thì chỉ thay lớp bus, rồi dùng tiếp cho dự án `ecu-sim`.

## 2. Kiến trúc

```
tester (menu, decoder, report)        ecu (sensor, dtc, uds, obd)
             \                                /
              ----------  isotp  ------------
                            |
                     can_bus (giao diện)
                            |
              bus_virtual (laptop)   [sau này: bus_stm32]
```

```
vdiag/
  Makefile
  include/   can.h isotp.h uds.h obd.h dtc.h sensor.h logger.h config.h
  src/core/  isotp.c uds.c obd.c dtc.c sensor.c   (không printf, không malloc)
  src/pc/    main.c menu.c bus_virtual.c logger.c config.c report.c
  tests/     test_*.c
  data/      ecu.cfg dtc.csv
  docs/      luu_do.md hanh_vi.md
```

Ranh giới `core` và `pc` là quy tắc quan trọng nhất: `core` phải mang được sang MCU.

Giao diện gợi ý:

```c
#ifndef CAN_H
#define CAN_H

#include <stdbool.h>
#include <stdint.h>

#define CAN_MAX_DLC 8U

typedef struct {
    uint32_t id;
    uint8_t  dlc;
    uint8_t  data[CAN_MAX_DLC];
} can_frame_t;

typedef struct {
    bool (*send)(void *ctx, const can_frame_t *frame);
    bool (*receive)(void *ctx, can_frame_t *frame);
    void *ctx;
} can_bus_t;

#endif
```

## 3. Yêu cầu chức năng

### 3.1 OBD2 (yêu cầu 0x7DF, phản hồi 0x7E8)

| Mode | Nội dung | Ghi chú |
|---|---|---|
| 01 | PID 00, 05, 0C, 0D | PID 00 trả bitmap PID hỗ trợ |
| 03 | Đọc DTC | Nhiều DTC thì cần nhiều khung |
| 04 | Xóa DTC | |
| 09 | PID 02: VIN 17 ký tự | Bắt buộc nhiều khung |

### 3.2 UDS (yêu cầu 0x7E0, phản hồi 0x7E8)

| SID | Dịch vụ | Ghi chú |
|---|---|---|
| 0x10 | Đổi session | default, extended |
| 0x3E | Tester present | Hết hạn thì về default |
| 0x22 / 0x2E | Đọc / ghi DID | Ghi cần mở khóa |
| 0x27 | Security access | Seed/key tự chế bằng phép bit, chỉ để học |
| 0x19 / 0x14 | Đọc / xóa DTC | 0x19 chỉ cần sub 0x02 |

Phản hồi âm `7F SID NRC`, tối thiểu: 0x11, 0x12, 0x13, 0x31, 0x33, 0x35, 0x36.

### 3.3 ISO-TP

Single, First, Consecutive và Flow Control; kiểm tra sequence number và timeout. Thời gian đếm bằng "tick" mô phỏng để test được.

### 3.4 Phần trên laptop

- Menu nhập lựa chọn, kiểm tra đầu vào sai.
- Đọc `ecu.cfg` và `dtc.csv`.
- Log khung CAN dạng text và nhị phân; chế độ phát lại (replay) từ log.
- Lệnh `hexdump` xem file log nhị phân.
- Bảng thống kê: ma trận 2 chiều lưu lịch sử mẫu cảm biến, in min/max/trung bình.

## 4. Các mốc thực hiện

Ước lượng 8 tuần, mỗi tuần khoảng 8 giờ. Xong mốc nào thì commit và gắn tag mốc đó.

| Mốc | Tuần | Việc | Đạt khi | Chương |
|---|---|---|---|---|
| M1 | 1 | Lưu đồ, Makefile, menu, in thông tin máy (`sizeof`, giới hạn kiểu) | Build sạch cảnh báo; menu không hỏng khi nhập chữ | GT 1-3; EC 1, 5 |
| M2 | 2 | `sensor`, encode/decode PID, kiểm tra tràn | Test biên 0, max, ngoài khoảng đều qua | GT 1, 6; EC 2, 3, 4 |
| M3 | 3 | `bus_virtual` (ring buffer), ISO-TP single frame, OBD mode 01 | Tester đọc được RPM qua bus | GT 4, 5; EC 2, 4 |
| M4 | 4 | ISO-TP nhiều khung, VIN, DTC, mode 03/04 | VIN đúng 17 ký tự; mất một CF thì báo lỗi | GT 4, 7; EC 6, 7 |
| M5 | 5 | UDS, state machine, bảng hàm xử lý | Mỗi NRC có ít nhất một test | GT 6, 7; EC 2, 5 |
| M6 | 6 | Config, CSV, log, replay, hexdump, báo cáo | File hỏng hoặc thiếu không làm crash | GT 4, 5; EC 7, 8 |
| M7 | 7 | Dọn macro, kiểu mờ, thư viện tĩnh `libvdiag_core.a` | `core` build riêng được | GT 8; EC 9, 10 |
| M8 | 8 | Unit test, sanitizer, GDB, phân tích tĩnh, tài liệu | `make check` qua hết | EC 11 |

Unit test và sanitizer nên chạy từ M2; M8 là lúc rà lại.

## 5. Bảng phủ kiến thức

Đây là checklist. Mỗi dòng phải chỉ ra được file và hàm đã dùng.

### 5.1 Giáo trình C (HCMUTE)

| Chương | Kiến thức | Dùng ở đâu |
|---|---|---|
| 1 | Giải thuật, lưu đồ | `docs/luu_do.md`: ISO-TP, security access |
| 1 | Các bước biên dịch | Makefile tách `.i`, `.s`, `.o` (`make stages`) |
| 1 | Biến, hằng, phép toán, printf/scanf | Menu, decoder; một lệnh dùng `scanf` có kiểm tra giá trị trả về |
| 2 | if, else if, lồng nhau, toán tử ba ngôi, switch | Phân loại PCI, chọn SID, in trạng thái |
| 3 | for, while, do while | Duyệt khung, vòng mô phỏng, vòng menu |
| 3 | break, continue, goto | Bỏ dòng CSV hỏng; dọn tài nguyên khi mở file lỗi |
| 4 | Mảng 1 chiều, 2 chiều | Payload; ma trận lịch sử cảm biến |
| 4 | Chuỗi, mảng chuỗi, hàm xử lý ký tự | VIN, tên DTC, parser lệnh |
| 5 | Con trỏ, con trỏ và mảng | Parser buffer |
| 5 | malloc, calloc, realloc, free | Danh sách DTC và log ở phía `pc` |
| 6 | Khai báo, định nghĩa, truyền giá trị, địa chỉ, mảng | Toàn bộ API |
| 6 | Đệ quy | Duyệt cây menu nhiều cấp |
| 6 | Hàm thư viện chuẩn | `qsort`, `bsearch` cho bảng DTC; `time`, `rand` cho cảm biến |
| 7 | struct, mảng struct, con trỏ struct, struct với hàm | `can_frame_t`, bảng DID, bảng DTC |
| 7 | union | Xem một giá trị 32 bit theo từng byte |
| 7 | enum | Trạng thái ISO-TP, session, NRC |
| 8 | include, define, biên dịch có điều kiện | Header, `-DDEBUG`, chọn bus |

### 5.2 Effective C

| Chương | Kiến thức | Dùng ở đâu |
|---|---|---|
| 1 | Kiểm tra giá trị trả về | Mọi lời gọi I/O và cấp phát |
| 1 | Undefined, unspecified, implementation-defined | `docs/hanh_vi.md`: liệt kê chỗ code có liên quan |
| 2 | Scope, storage duration, linkage | Bộ đếm `static` số khung đã gửi |
| 2 | Alignment, padding | `_Alignof`, `_Alignas` cho bộ đệm; in `offsetof` |
| 2 | Con trỏ hàm | Bảng SID, `can_bus_t` |
| 2 | const, volatile, restrict | Tham số chỉ đọc; cờ `volatile sig_atomic_t` bắt Ctrl+C; `restrict` cho hàm chép payload |
| 3 | Số nguyên, wraparound, tràn có dấu | Sequence number, tick, `checked_add` |
| 3 | Số thực, chuyển đổi kiểu | Đổi raw sang đơn vị vật lý, so sánh có sai số |
| 4 | Ưu tiên, thứ tự tính, sequence point | Không viết biểu thức phụ thuộc thứ tự; bật cảnh báo |
| 4 | sizeof, toán tử bit, toán tử phẩy, số học con trỏ | PCI, DTC, seed/key, duyệt hai chỉ số |
| 5 | Lệnh chọn, lặp, nhảy | State machine, `switch` đủ mọi `enum` |
| 6 | aligned_alloc, flexible array member | Bản ghi log độ dài thay đổi |
| 6 | VLA, trạng thái bộ nhớ, công cụ dò lỗi | Một VLA có giới hạn trong báo cáo; chạy ASan |
| 7 | ASCII, Unicode, ctype | Kiểm tra VIN; xuất báo cáo tiếng Việt UTF-8; một demo `wchar_t` |
| 7 | memcpy, memmove, hàm chuỗi an toàn | Ghép khung; dịch bộ đệm; `snprintf` |
| 8 | Stream, buffering, text và binary | Log, `fflush`, `stderr` |
| 8 | fseek, ftell, rename, remove, tmpfile, fread, fwrite | Xoay vòng log, hexdump, ghi config an toàn |
| 9 | Header guard, `#error`, `#`, `##`, `_Generic`, macro định sẵn | `LOG()`, `CHECK_EQ()`, `to_string()` |
| 10 | Coupling, cohesion, kiểu mờ, thư viện | `ringbuf`, `dtc_store` là kiểu mờ |
| 11 | static_assert, assert, cờ compiler, debug, test, phân tích | `tests/`, `make check` |

**Phần tùy chọn** (phụ thuộc hệ điều hành hoặc thư viện): Annex K (`strcpy_s`; glibc không hỗ trợ), POSIX `open`/`close`, `reallocarray`, `alloca`, dmalloc, Google Test (cần C++). Nếu không làm thì viết vài dòng giải thích lý do trong `docs/`.

## 6. Quy tắc code

- `-std=c17 -Wall -Wextra -Wpedantic -Wconversion -Wshadow -Werror`
- Test thêm `-g -fsanitize=address,undefined`
- Không dùng `gets`, `strcpy`, `sprintf`.
- Không có biến toàn cục mang linkage ngoài.
- Môi trường: Linux hoặc WSL2 (ASan và POSIX chạy thuận hơn MinGW).

Test có thể tự viết bằng macro `CHECK` trước, sau đó chuyển sang Unity nếu muốn.

## 7. Chấm điểm (tự đánh giá, 100 điểm)

| Hạng mục | Điểm |
|---|---|
| OBD2, UDS, ISO-TP chạy đúng | 35 |
| Kiến trúc mô-đun, `core` độc lập | 15 |
| An toàn: không lỗi ASan/UBSan, kiểm tra đầu vào | 20 |
| Unit test | 15 |
| Bảng phủ kiến thức điền đủ file và hàm | 10 |
| README, lưu đồ | 5 |

## 8. Việc làm đầu tiên

1. Tạo repo `vdiag` với cây thư mục ở mục 2.
2. Viết `Makefile` và một `main.c` in menu.
3. Vẽ lưu đồ menu trước khi viết vòng lặp.
