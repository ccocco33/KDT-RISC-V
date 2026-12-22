`timescale 1ns / 1ps

module apb_requester (
    input  logic        PCLK,
    input  logic        PRESETn,  // active low
    // cpu req
    input  logic [31:0] Addr,
    input  logic [31:0] wData,    // sb/sh 정렬된 값
    input  logic        wReq,     // store
    input  logic        rReq,     // load
    // slave resp
    input  logic [31:0] PRData0,  // ram
    input  logic [31:0] PRData1,  // gpo
    input  logic [31:0] PRData2,  // gpi
    input  logic [31:0] PRData3,  // gpio
    input  logic [31:0] PRData4,  // fnd
    input  logic [31:0] PRData5,  // uart
    input  logic        PReady0,
    input  logic        PReady1,
    input  logic        PReady2,
    input  logic        PReady3,
    input  logic        PReady4,
    input  logic        PReady5,
    input  logic [ 3:0] wStrb,    // byte enable
    output logic        PREADY,   // to cpu, 전송 완료
    // psel
    output logic        PSel0,    // ram  0x1xxx_xxxx
    output logic        PSel1,    // gpo  0x2000_0xxx
    output logic        PSel2,    // gpi  0x2000_1xxx
    output logic        PSel3,    // gpio 0x2000_2xxx
    output logic        PSel4,    // fnd  0x2000_3xxx
    output logic        PSel5,    // uart 0x2000_4xxx
    output logic [31:0] rData,    // to cpu, PREADY일 때만 유효
    // apb
    output logic        PEnable,
    output logic        PWRITE,   // 1: write
    output logic [31:0] PAddr,
    output logic [31:0] PWdata,
    output logic [ 3:0] PSTRB     // read일 땐 0
);
    typedef enum logic [1:0] {
        IDLE   = 2'd0,
        SETUP  = 2'd1,
        ACCESS = 2'd2
    } state_e;
    state_e n_state, c_state;

    logic decoder_en, ready, reg_en, is_write;

    apb_rsp_mux U_MUX_6X1 (
        .*,
        .ready(ready)
    );
    apb_decoder U_ADDRESS_DECODER (
        .Addr(PAddr),
        .decoder_en(decoder_en),
        .*
    );

    assign is_write = wReq & ~rReq;

    always_ff @(posedge PCLK) begin
        if (reg_en) begin
            PAddr  <= Addr;
            PWdata <= wData;
            PWRITE <= is_write;
            PSTRB  <= is_write ? wStrb : 4'b0000;  // 읽기면 0
        end
    end


    always_ff @(posedge PCLK, negedge PRESETn) begin
        if (!PRESETn) c_state <= IDLE;
        else c_state <= n_state;
    end

    //해당 en을 조합에서 참고 하기 때문에 아래 fsm에서 하면 순간적으로 0값을 가지기 때문에 밖으로 빼보았다.
    assign decoder_en = (c_state == SETUP) || (c_state == ACCESS);
    assign PEnable    = (c_state == ACCESS);
    assign PREADY = (c_state == ACCESS) && ready;

    always_comb begin
        n_state = c_state;
        reg_en  = 0;
        case (c_state)
            IDLE: begin
                if (wReq | rReq) begin
                    reg_en  = 1;
                    n_state = SETUP;
                end
            end
            SETUP:   n_state = ACCESS;
            ACCESS: begin
                if (ready) n_state = IDLE;
            end
            default: n_state = IDLE;
        endcase
    end
endmodule
// module register_32bit (
//     input               PCLK,
//     input  logic        en,
//     input  logic [31:0] i_data,
//     output logic [31:0] o_data
// );
//     always_ff @(posedge PCLK) begin
//         if (en) o_data <= i_data;
//     end
// endmodule

module apb_decoder (
    input  logic [31:0] Addr,
    input  logic        decoder_en,
    output logic        PSel0,
    output logic        PSel1,
    output logic        PSel2,
    output logic        PSel3,
    output logic        PSel4,
    output logic        PSel5
);
    always_comb begin
        PSel0 = 0;
        PSel1 = 0;
        PSel2 = 0;
        PSel3 = 0;
        PSel4 = 0;
        PSel5 = 0;
        if (decoder_en) begin
            case (Addr[31:28])
                // 4'h0: ;// rom
                4'h1: PSel0 = 1;  // ram
                4'h2: begin  // peripheral
                    case (Addr[15:12])
                        4'h0: PSel1 = 1;  // GPO
                        4'h1: PSel2 = 1;  //GPI
                        4'h2: PSel3 = 1;  //GPIO
                        4'h3: PSel4 = 1;  //FND
                        4'h4: PSel5 = 1;  //UART
                    endcase
                end
            endcase
        end
    end
endmodule

module apb_rsp_mux (
    input  logic        PSel5,
    input  logic        PSel4,
    input  logic        PSel3,
    input  logic        PSel2,
    input  logic        PSel1,
    input  logic        PSel0,
    input  logic [31:0] PRData0,
    input  logic [31:0] PRData1,
    input  logic [31:0] PRData2,
    input  logic [31:0] PRData3,
    input  logic [31:0] PRData4,
    input  logic [31:0] PRData5,
    input  logic        PReady0,
    input  logic        PReady1,
    input  logic        PReady2,
    input  logic        PReady3,
    input  logic        PReady4,
    input  logic        PReady5,
    // input  logic [31:0] Addr,
    output logic [31:0] rData,
    output logic        ready
);
    always_comb begin
        rData = '0;
        ready = 1;
        case ({
            PSel0, PSel1, PSel2, PSel3, PSel4, PSel5
        })
            6'b100000: begin
                rData = PRData0;
                ready = PReady0;
            end
            6'b010000: begin
                rData = PRData1;
                ready = PReady1;
            end
            6'b001000: begin
                rData = PRData2;
                ready = PReady2;
            end
            6'b000100: begin
                rData = PRData3;
                ready = PReady3;
            end
            6'b000010: begin
                rData = PRData4;
                ready = PReady4;
            end
            6'b000001: begin
                rData = PRData5;
                ready = PReady5;
            end
        endcase
    end
endmodule