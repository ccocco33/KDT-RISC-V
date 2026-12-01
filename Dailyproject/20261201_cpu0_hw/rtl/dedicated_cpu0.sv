module dedicated_cpu0 (
    input clk,
    input rst,
    output [31:0] out
);
    logic asrc_sel, aload, out_sel, flag, mode;
    control_unit U_CONTROL_UNIT (.*);
    data_path U_DATA_PATH (.*);
endmodule
module control_unit (
    input  logic clk,
    input  logic rst,
    input  logic flag,
    output logic asrc_sel,
    output logic aload,
    output logic out_sel,
    output logic mode
);
    typedef enum logic [1:0] {
        S1,
        S2,
        S3,
        S4
    } state_e;
    state_e c_state, n_state;

    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            c_state <= S1;
        end else begin
            c_state <= n_state;
        end
    end
    always_comb begin
        n_state = c_state;
        asrc_sel = 0;
        aload = 0;
        out_sel = 0;
        mode = 0;
        case (c_state)
            S1: begin
                asrc_sel = 0;
                aload = 1;
                out_sel = 0;
                mode = 1;
                n_state = S2;
            end
            
            S2:  begin // 비교
                asrc_sel = 1;
                aload = 0;
                out_sel = 0;
                mode = 0;
                if(flag)n_state = S3;
                else n_state = S4;
            end
            S3:begin // 덧셈
                asrc_sel = 1;
                aload = 1;
                out_sel = 0;
                mode = 1;
                 n_state = S2;
            end
            S4: begin
                asrc_sel = 1'b0;
                aload = 0;
                out_sel = 1;
                mode = 1;
                n_state = S4;
            end
        endcase
    end



endmodule
module data_path (
    input logic clk,
    input logic rst,
    input logic asrc_sel,
    input logic aload,
    input logic out_sel,
    input logic mode,
    output logic [31:0] out,
    output logic flag
);
    logic [31:0] alu_result, asrc_mux, areg_q,b;

    assign out  = (out_sel) ? areg_q : 32'hz;
    assign flag = alu_result[0];
    mux_2x1 U_ASRC_MUX (
        .*,
        .in0(32'd0),
        .in1(alu_result),
        .mux_out(asrc_mux)
    );
    reg_a U_REG_A (
        .*,
        .d(asrc_mux),
        .q(areg_q)
    );
    alu U_ALU (
        .a(areg_q),
        .b(b),
        .mode(mode),
        .alu_result(alu_result)
    );

    mux_2x1_b U_MUX_2X1_B (
        .mode(mode),
        .b(b)
    );
endmodule

module mux_2x1 (
    input logic    asrc_sel,
    input logic [31:0] in0,
    input logic [31:0] in1,
    output logic [31:0] mux_out
);
    assign mux_out = (asrc_sel) ? in1 : in0;
endmodule


module reg_a (
    input logic clk,
    input logic rst,
    input logic aload,
    input logic [31:0] d,
    output logic [31:0] q
);
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            q <= '0;
        end else begin
            if (aload) q <= d;
        end
    end
endmodule

module alu (
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic    mode,
    output logic [31:0] alu_result
);
    assign alu_result = mode ? a + b : a < b;
endmodule

module mux_2x1_b (
    input mode,
    output [31:0] b
);
    assign b = (mode) ? 32'd1 : 32'd10;
endmodule
