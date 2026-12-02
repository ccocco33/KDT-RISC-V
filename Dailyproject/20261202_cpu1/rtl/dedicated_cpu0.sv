
module dedicated_cpu1 (
    input clk,
    input rst,
    output [31:0] out
);
    logic a_src_sel, sum_src_sel, sumload, aload, out_sel, lt, alu_b_sel;
    control_unit U_CONTROL_UNIT (.*);
    data_path U_DATA_PATH (.*);
endmodule
module control_unit (
    input  logic clk,
    input  logic rst,
    input  logic lt,
    output logic a_src_sel,
    output logic sum_src_sel,
    output logic aload,
    output logic sumload,
    output logic out_sel,
    output logic alu_b_sel
);
    typedef enum logic [2:0] {
        S1,
        S2,
        S3,
        S4,
        S5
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
        n_state     = c_state;
        a_src_sel   = 0;
        sum_src_sel = 0;
        aload       = 0;
        sumload     = 0;
        out_sel     = 0;
        alu_b_sel   = 0;

        case (c_state)
            S1: begin
                a_src_sel   = 0;
                aload       = 1;
                sum_src_sel = 0;
                sumload     = 1;
                alu_b_sel   = 0;
                out_sel     = 0;
                n_state     = S2;
            end

            S2: begin  // 비교
                a_src_sel   = 0;
                aload       = 0;
                sum_src_sel = 0;
                sumload     = 0;
                alu_b_sel   = 0;
                out_sel     = 0;

                if (lt) n_state = S3;
                else n_state = S5;
            end
            S3: begin  // a = a+1
                a_src_sel   = 1;
                aload       = 1;
                sum_src_sel = 0;
                sumload     = 0;
                alu_b_sel   = 0;
                out_sel     = 0;
                n_state     = S4;

            end
            S4: begin // sum = sum +a
                a_src_sel   = 0;
                aload       = 0;
                sum_src_sel = 1;
                sumload     = 1;
                alu_b_sel   = 1;
                out_sel     = 0;
                n_state     = S2;
            end
            S5: begin
                a_src_sel   = 0;
                aload       = 0;
                sum_src_sel = 0;
                sumload     = 0;
                alu_b_sel   = 0;
                out_sel     = 1;
                n_state     = S5;
            end
            default: n_state = S1;
        endcase
    end



endmodule
module data_path (
    input  logic        clk,
    input  logic        rst,
    input  logic        a_src_sel,
    input  logic        sum_src_sel,
    input  logic        aload,
    input  logic        sumload,
    input  logic        out_sel,
    input  logic        alu_b_sel,
    output logic [31:0] out,
    output logic        lt
);
    logic [31:0] alu_result, a_src_mux, a_reg_q, sum_src_mux, sum_reg_q, b;

    assign out = (out_sel) ? sum_reg_q : 32'hz;
    // assign flag = (areg_q < 10);
    mux_2x1 U_A_SRC_MUX (
        .sel(a_src_sel),
        .in0(32'd0),
        .in1(alu_result),
        .mux_out(a_src_mux)
    );
    mux_2x1 U_SUM_SRC_MUX (
        .sel(sum_src_sel),
        .in0(32'd0),
        .in1(alu_result),
        .mux_out(sum_src_mux)
    );
    reg_module U_REG_A (
        .*,
        .load(aload),
        .d(a_src_mux),
        .q(a_reg_q)
    );
    reg_module U_REG_SUM (
        .*,
        .load(sumload),
        .d(sum_src_mux),
        .q(sum_reg_q)
    );

    lt_comp U_LT_COMP (
        .a(a_reg_q),
        .b(32'd10),
        .lt(lt)  //brench
    );
    mux_2x1 U_ALU_B_MUX (
        .sel(alu_b_sel),
        .in0(32'd1),
        .in1(sum_reg_q),
        .mux_out(b)
    );
    alu U_ALU (
        .a(a_reg_q),
        .b(b),
        .alu_result(alu_result)
    );

endmodule

module lt_comp (
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic        lt  //brench
);
    assign lt = (a < b);
endmodule

module mux_2x1 (
    input  logic        sel,
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    output logic [31:0] mux_out
);
    assign mux_out = (sel) ? in1 : in0;
endmodule


module reg_module (
    input  logic        clk,
    input  logic        rst,
    input  logic        load,
    input  logic [31:0] d,
    output logic [31:0] q
);
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            q <= '0;
        end else begin
            if (load) q <= d;
        end
    end
endmodule

module alu (
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic [31:0] alu_result
);
    assign alu_result = a + b;
endmodule

