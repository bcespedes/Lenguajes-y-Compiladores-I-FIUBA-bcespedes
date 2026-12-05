#include <stdio.h>

int main(void) {
    long sum = 0;
    for (int i = 1; i <= 10000; i++) {
        sum += i;
    }
    printf("%ld\n", sum);
    return 0;
}
