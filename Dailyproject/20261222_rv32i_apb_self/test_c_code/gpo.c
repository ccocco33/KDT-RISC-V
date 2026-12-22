// GPO : base address 0x2000_0000
// GPI : base address 0x2000_1000

void delay(int ms);
int main(void) {
    // GPO
    volatile unsigned int *gpo_ddr =
            (volatile unsigned int *)0x20000000u;
    volatile unsigned int *gpo_odr =
            (volatile unsigned int *)0x20000004u;
    // GPI
    volatile unsigned int *gpi_ddr =
            (volatile unsigned int *)0x20001000u;
    volatile unsigned int *gpi_idr =
            (volatile unsigned int *)0x20001004u;

    unsigned int read_sw = 0;

    // GPO init
    *gpo_ddr = 0xff;
    *gpo_odr = 0xa5;

    // GPI init
    *gpi_ddr = 0xff;

    while (1) {
        read_sw = *gpi_idr;
        *gpo_odr = read_sw;
        delay(500);
        *gpo_odr = 0x00;
        delay(500);
    };  // loop

    return 0;
}
void delay(int ms){
    //no op, 100Mhz, CPI = 3
    int temp = 0;
    for(volatile int i = 0; i<ms*5000; i++){
        temp++;
    }
}