#include <stdio.h>
#include <stdlib.h>
#include <string.h>




static void print_menu(void)
{
    puts("=== vDiag ===");
    puts("1. Doc RPM");
    puts("2. Doc toc do");
    puts("3. Doc nhiet do nuoc");
    puts("0. Thoat");
}

int main(void)
{
    char str[20];
    char *ptr;
    long selt_id;

    for (;;)
    {
        print_menu();
        if (fgets(str, sizeof(str), stdin) == NULL)
        /* giải thích fgets
            fgets đọc một dòng từ một luồng nhập (ở đây là stdin) vào mảng char, có giới hạn số ký tự để không tràn bộ đệm.str: mảng nhận dữ liệu.
            sizeof(str): kích thước mảng (20). fgets đọc tối đa size - 1 ký tự, chừa 1 ô cho '\0'.
            stdin: đọc từ bàn phím (hoặc dữ liệu chuyển vào bằng |).

            Nó dừng khi nào? Khi gặp một trong ba trường hợp:

            Gặp '\n': lấy luôn '\n' vào str, rồi dừng.
            Đã đọc đủ size - 1 ký tự: dừng, phần còn lại ở trong stdin.
            Hết dữ liệu (EOF): dừng.

            Sau khi đọc, fgets luôn thêm '\0' vào cuối.

            Giá trị trả về:

            Thành công: trả về buf (chính con trỏ str).
            EOF hoặc lỗi mà chưa đọc được ký tự nào: trả về NULL. Vì vậy code của bạn có if (fgets(...) == NULL) break; để thoát khi Ctrl+D.

            Vì sao dùng fgets mà không dùng scanf? scanf("%d") dừng ở ký tự không phải số và để lại phần thừa (kể cả '\n') trong stdin, khó kiểm soát. fgets luôn đọc theo dòng và có giới hạn, rồi bạn tự kiểm tra bằng strtol
        */
        {
            break;
        }
        if (strchr(str, '\n') == NULL) 
        /*strchr tìm vị trí của một ký tự trong chuỗi*/
        {
            int c = getchar();
        /*getchar() đọc một ký tự từ stdin (bàn phím hoặc dữ liệu được chuyển vào) và trả về ký tự đó.*/
            while  ((c != '\n') && (c != EOF))
            {
                c = getchar();
            }
            puts("Lua chon khong hop le");
            continue;
        }
        selt_id = strtol(str,&ptr,10);
        if (ptr == str || *ptr != '\n')
        {
            puts("Lua chon khong hop le");
            continue;
        }
        switch(selt_id)
            {
                case 1:
                {
                    puts("chua lam");
                    break;
                }
                case 2:
                {
                    puts("chua lam");
                    break;
                }
                case 3:
                {
                    puts("chua lam");
                    break;
                }
                case 0:
                {
                    return EXIT_SUCCESS;
                }
                default:
                {
                    puts("Lua chon khong hop le");
                }
            }
            
        }
        return EXIT_SUCCESS;
    }

