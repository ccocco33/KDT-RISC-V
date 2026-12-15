int adder(int a, int b);

void main() {
    unsigned char  a   = 0;     // sb zero, -17(s0)
    unsigned short sum = 0;     // sh zero, -20(s0)
    int            lui   = 0;     // sw zero, -24(s0)

    while (a < 10) {            // lbu / li 9 / bgeu
        a++;                    // lbu / addi 1 / sb
        sum = adder(a, sum);    // a0 = a, a1 = sum → jal adder → sh
    }
    lui = 0x12345678;             // lui + addi + sw
}

int adder(int a, int b) {
    return a + b;
}