
package rv32i_pkg;
		
    `define SIM_DEBUG
		`define VCS
    typedef enum logic [6:0] {
        OP_RTYPE  = 7'b011_0011,
        OP_BTYPE  = 7'b110_0011,
        OP_STYPE  = 7'b010_0011,
        OP_ILTYPE = 7'b000_0011,
        OP_ITYPE  = 7'b001_0011
    } opcode_e;

    // R-type, I-type
    typedef enum logic [3:0] {
        ADD  = 4'b0_000,
        SUB  = 4'b1_000,
        XOR  = 4'b0_100,
        OR   = 4'b0_110,
        AND  = 4'b0_111,
        SLL  = 4'b0_001,
        SRL  = 4'b0_101,
        SRA  = 4'b1_101,
        SLT  = 4'b0_010,
        SLTU = 4'b0_011
    } rtype_e;

    //S-type
    typedef enum logic [2:0] {
        SB = 3'b000,
        SH = 3'b001,
        SW = 3'b010
    } stype_e;
    // IL-type
    typedef enum logic [2:0] {
        LB  = 3'b000,
        LH  = 3'b001,
        LW  = 3'b010,
        LBU = 3'b100,
        LHU = 3'b101
    } iltype_e;
endpackage
