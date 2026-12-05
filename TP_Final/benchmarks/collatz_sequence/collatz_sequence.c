#include <stdio.h>

void print_collatz_sequence(int n) {
    printf("%d\n", n);
    while (n != 1) {
        if (n % 2 == 0)
            n /= 2;
        else
            n = 3 * n + 1;
        printf("%d\n", n);
    }
}

int main(void) {
    print_collatz_sequence(6);
    return 0;
}
