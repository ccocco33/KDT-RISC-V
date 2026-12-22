`timescale 1ns / 1ps

module apb_completer_ram (
    input logic        PSel,
    input logic        PEnable,
    input logic        PWRITE,   // 1: write
    input logic [31:0] PAddr,
    input logic [31:0] PWdata,
    input logic [ 3:0] PSTRB,    // read일 땐 0, byte write enable

    // from ram
    input logic [31:0] RData_ram,

    // to ram
    output logic [3:0] wStrb,
    output logic [31:0] daddr,
    output logic [31:0] dwdata_processed,
    output logic r_en,

    //to requster
    output logic [31:0] PRData,
    output logic        PReady
);
    always_comb begin
        PRData = '0;
        PReady = '0;
        wStrb = '0;
        dwdata_processed = 0;
        daddr = {10'd0, PAddr[23:2]};
        r_en = 0;
        if (PSel) begin  //read, write 가능한 조건
            if (PEnable) begin
                if (PWRITE) begin  // write
                    wStrb = PSTRB;
                    dwdata_processed = PWdata;
                    PReady = 1;
                end else begin  // read
                    PRData = RData_ram;
                    PReady = 1;
                end
            end else begin
                if (!PWRITE) r_en = 1;
            end
        end
    end
endmodule
module apb_completer_gpo (  //cpu -> fpga
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        PSel,
    input  logic        PEnable,
    input  logic        PWRITE,   // 1: write
    input  logic [31:0] PAddr,
    input  logic [31:0] PWdata,
    //to fpga
    output logic [ 7:0] gpo_out,
    //to requster
    output logic [31:0] PRData,
    output logic        PReady
);
    logic write_en;
    assign write_en = PSel & PEnable & PWRITE;
    logic [7:0] ddr_data, odr_data;
    //ddr (핀 선택 write)
    always_ff @(posedge PCLK) begin
        if (~PRESETn) begin
            ddr_data <= 0;
        end else begin
            if (write_en & (PAddr[3:0] == 0)) ddr_data <= PWdata[7:0];
        end
    end

    //odr (핀 값 write)
    always_ff @(posedge PCLK) begin
        if (~PRESETn) begin
            odr_data <= 0;
        end else begin
            if (write_en & (PAddr[3:0] == 4'd4)) odr_data <= PWdata[7:0];
        end
    end

    //read
    always_comb begin
        PRData = '0;
        // if(PSel & PEnable & !PWdata)begin
        case (PAddr[3:0])
            4'd0: begin
                PRData = {24'd0, ddr_data};
            end
            4'd4: begin
                PRData = {24'd0, odr_data};
            end
        endcase
        // end
    end

    assign gpo_out = ddr_data & odr_data;
    assign PReady  = PSel & PEnable;
endmodule

module apb_completer_gpi (  //fpga -> cpu
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        PSel,
    input  logic        PEnable,
    input  logic        PWRITE,     // 1: write
    input  logic [31:0] PAddr,
    input  logic [31:0] PWdata,
    //from fpga
    input  logic [ 7:0] data_8bit,
    //to requster
    output logic [31:0] PRData,
    output logic        PReady
);
    logic access, ddr_we;
    logic [7:0] ddr_data, sync1, sync2, idr;

    assign access = PSel & PEnable;
    assign ddr_we = access & PWRITE & (PAddr[3:0] == 4'b0000);

    // DDR (pin 값)
    always_ff @(posedge PCLK, negedge PRESETn) begin
        if (!PRESETn) ddr_data <= '0;
        else if (ddr_we) ddr_data <= PWdata[7:0];
    end
    // IDR (fpga에서 받은 값)
    always_ff @(posedge PCLK) begin //메타스테빌리티 방지용 2단 플립플롭
        sync1 <= data_8bit;
        sync2 <= sync1;
    end
    assign idr = sync2 & ddr_data;

    always_comb begin
        PRData = '0;
        // if (access & ~PWRITE)
        case (PAddr[3:0])
            4'b0000: PRData = {24'd0, ddr_data};
            4'b0100: PRData = {24'd0, idr};
        endcase
    end

    assign PReady = access;
endmodule
module apb_completer_gpio (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        PSel,
    input  logic        PEnable,
    input  logic        PWRITE,   // 1: write
    input  logic [31:0] PAddr,
    input  logic [31:0] PWdata,
    //from fpga
    input  logic [ 7:0] data_8bit,
    //to fpga
    output logic [ 7:0] gpio_odr,
    //to requster
    output logic [ 7:0] gpio_ddr,
    output logic [31:0] PRData,
    output logic        PReady
);
    logic write_en;
    assign write_en = PSel & PEnable & PWRITE;
    logic [7:0] ddr_data, odr_data;
    logic access, ddr_we;
    logic [7:0] sync1, sync2, idr;
    assign access = PSel & PEnable;
    assign ddr_we = access & PWRITE & (PAddr[3:0] == 4'b0000);
    assign PReady = access;

    // DDR (pin 값)
    always_ff @(posedge PCLK, negedge PRESETn) begin
        if (!PRESETn) ddr_data <= '0;
        else if (ddr_we) ddr_data <= PWdata[7:0];
    end
    //odr (핀 값 write)
    always_ff @(posedge PCLK) begin
        if (~PRESETn) begin
            odr_data <= 0;
        end else begin
            if (write_en & (PAddr[3:0] == 4'd4)) odr_data <= PWdata[7:0];
        end
    end
    // IDR (fpga에서 받은 값)
    always_ff @(posedge PCLK) begin //메타스테빌리티 방지용 2단 플립플롭
        sync1 <= data_8bit;
        sync2 <= sync1;
    end
    assign idr = sync2;

    always_comb begin
        PRData = '0;
        // if (access & ~PWRITE)
        case (PAddr[3:0])
            4'b0000: PRData = {24'd0, ddr_data};
            4'b0100: PRData = {24'd0, odr_data};
            4'b1000: PRData = {24'd0, idr};
        endcase
    end

    assign gpio_odr = odr_data;
    assign gpio_ddr = ddr_data;
endmodule
