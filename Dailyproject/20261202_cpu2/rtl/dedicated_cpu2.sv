module dedicated_cpu2 (
    input clk,
    input rst,
    output [31:0] out
);
    logic regsrc_sel, load, out_sel, lt;
    logic [1:0] ra0, ra1, wa;
    control_unit U_CONTROL_UNIT (.*);
    data_path U_DATA_PATH (.*);
endmodule

module control_unit (
    input  logic clk,
    input  logic rst,
    input  logic lt,
    //register file
    output logic regsrc_sel,
    output logic load,
    output logic[1:0] ra0,
    output logic[1:0] ra1,
    output logic[1:0] wa,

    output logic out_sel
);
    typedef enum logic [2:0] {
        S1,
        S2,
        S3,
        S4,
        S5,
        S6,
        S7,
        S8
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
        n_state    = c_state;
        regsrc_sel = 0;
        ra0        = 2'b00;
        ra1        = 2'b00;
        wa         = 2'b00;
        load       = 0;
        out_sel    = 0;

        case (c_state)
            S1: begin  // a = 0
                regsrc_sel = 1;
                load       = 1;
                ra0        = 0;
                ra1        = 0;
                wa         = 2'b10;  // 2:a
                out_sel    = 0;
                n_state    = S2;
            end

            S2: begin  // sum = 0
                regsrc_sel = 1;
                load       = 1;
                ra0        = 0;
                ra1        = 0;
                wa         = 2'd3;  // 3:sum
                out_sel    = 0;

                n_state    = S3;

            end
            S3: begin  // addr 1 <=1
                regsrc_sel = 0;
                load       = 1;
                ra0        = 0;
                ra1        = 0;
                wa         = 2'd1;  // 1:1
                out_sel    = 0;

                n_state    = S4;

            end
            S4: begin
                regsrc_sel = 0;
                load       = 0;
                ra0        = 2'b10;
                ra1        = 2'b00;
                wa         = 2'b00;  // 1:1
                out_sel    = 0;
                if (lt) n_state = S5;
                else n_state = S7;

            end
            S5: begin
                regsrc_sel = 1;
                load       = 1;
                ra0        = 2'b10;
                ra1        = 2'b01;
                wa         = 2'b10;  // 1:1
                out_sel    = 0;
                n_state    = S6;
            end
            S6: begin
                regsrc_sel = 1;
                load       = 1;
                ra0        = 2'b10;
                ra1        = 2'b11;
                wa         = 2'b11;  // 1:1
                out_sel    = 0;
                n_state    = S4;
            end
            S7: begin
                regsrc_sel = 0;
                load       = 0;
                ra0        = 2'b00;
                ra1        = 2'b11;
                wa         = 2'b00;  // 1:1
                out_sel    = 1;
                n_state    = S7;
            end
            default: n_state = S1;
        endcase
    end



endmodule
module data_path (
    input  logic        clk,
    input  logic        rst,
    // register_file
    input  logic        regsrc_sel,
    input  logic [ 1:0] ra0,
    input  logic [ 1:0] ra1,
    input  logic [ 1:0] wa,
    input  logic        load,
    // out
    input  logic        out_sel,
    output logic        lt,
    output logic [31:0] out
);
    logic [31:0] alu_result, wd, ra1_reg, ra0_reg;

    assign out = (out_sel) ? ra1_reg : 32'hz;

    mux_2x1 U_MUX_2X1 (
        .sel(regsrc_sel),
        .in0(32'd1),
        .in1(alu_result),
        .mux_out(wd)
    );

    register_file U_REG_FILE (
        .*,
        .addr_ra0(ra0),
        .addr_ra1(ra1),
        .rd0(ra0_reg),
        .rd1(ra1_reg)
    );

    lt_comp U_IT_COMP (
        .a(ra0_reg),
        .b(32'd10),
        .lt(lt)  //brench
    );
    alu U_ALU (
        .a(ra0_reg),
        .b(ra1_reg),
        .alu_result(alu_result)
    );
    // mux_2x1 U_RA0_MUX (
    //     .sel(),
    //     .in0(0),
    //     .in1(ra0_reg),
    //     .mux_out(mux_ra0)
    // );

    // mux_2x1 U_RA1_MUX (
    //     .sel(),
    //     .in0(0),
    //     .in1(ra1_reg),
    //     .mux_out(mux_ra1)
    // );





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


module register_file (
    input  logic        clk,
    // input  logic        rst,
    input  logic        load,
    input  logic [ 1:0] addr_ra0,
    input  logic [ 1:0] addr_ra1,
    input  logic [ 1:0] wa,
    input  logic [31:0] wd,
    output logic [31:0] rd0,
    output logic [31:0] rd1

);
    logic [31:0] register_file[1:3];  // 0번지는  항상 0


    assign rd0 = (addr_ra0) ? register_file[addr_ra0] : 0;
    assign rd1 = (addr_ra1) ? register_file[addr_ra1] : 0;

    always_ff @(posedge clk) begin
        if (load) register_file[wa] <= wd;
    end
endmodule

module alu (
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic [31:0] alu_result
);
    assign alu_result = a + b;
endmodule
// module dedicated_cpu2 (
//     input clk,
//     input rst,
//     output [31:0] out
// );
//     logic a_src_sel, sum_src_sel, sumload, aload, out_sel, lt, alu_b_sel;
//     control_unit U_CONTROL_UNIT (.*);
//     data_path U_DATA_PATH (.*);
// endmodule

// module control_unit (
//     input  logic clk,
//     input  logic rst,
//     input  logic lt,
//     //register file
//     output logic regsrc_sel,
//     output logic load,
//     output logic[1:0] ra0,
//     output logic[1:0] ra1,
//     output logic[1:0] wa,

//     output logic out_sel
// );
//     typedef enum logic [2:0] {
//         S1,
//         S2,
//         S3,
//         S4,
//         S5,
//         S6,
//         S7,
//         S8
//     } state_e;
//     state_e c_state, n_state;

//     always_ff @(posedge clk, posedge rst) begin
//         if (rst) begin
//             c_state <= S1;
//         end else begin
//             c_state <= n_state;
//         end
//     end
//     always_comb begin
//         n_state    = c_state;
//         regsrc_sel = 0;
//         ra0        = 2'b00;
//         ra1        = 2'b00;
//         wa         = 2'b00;
//         load       = 0;
//         out_sel    = 0;

//         case (c_state)
//             S1: begin  // a = 0
//                 regsrc_sel = 1;
//                 load       = 1;
//                 ra0        = 0;
//                 ra1        = 0;
//                 wa         = 2'b10;  // 2:a
//                 out_sel    = 0;
//                 n_state    = S2;
//             end

//             S2: begin  // sum = 0
//                 regsrc_sel = 1;
//                 load       = 1;
//                 ra0        = 0;
//                 ra1        = 0;
//                 wa         = 2'd3;  // 3:sum
//                 out_sel    = 0;

//                 n_state    = S3;

//             end
//             S3: begin  // addr 1 <=1
//                 regsrc_sel = 0;
//                 load       = 1;
//                 ra0        = 0;
//                 ra1        = 0;
//                 wa         = 2'd1;  // 1:1
//                 out_sel    = 0;

//                 n_state    = S4;

//             end
//             S4: begin  
//                 regsrc_sel = 0;
//                 load       = 0;
//                 ra0        = 2'b10;
//                 ra1        = 2'b00;
//                 wa         = 2'b00;  // 1:1
//                 out_sel    = 0;
//                 if (lt) n_state = S5;
//                 else n_state = S7;

//             end
//             S5: begin
//                 regsrc_sel = 1;
//                 load       = 1;
//                 ra0        = 2'b10;
//                 ra1        = 2'b01;
//                 wa         = 2'b10;  // 1:1
//                 out_sel    = 0;
//                 n_state    = S6;
//             end
//             S6: begin
//                 regsrc_sel = 1;
//                 load       = 1;
//                 ra0        = 2'b10;
//                 ra1        = 2'b11;
//                 wa         = 2'b11;  // 1:1
//                 out_sel    = 0;
//                 n_state    = S4;
//             end
//             S7: begin
//                 regsrc_sel = 0;
//                 load       = 0;
//                 ra0        = 2'b00;
//                 ra1        = 2'b11;
//                 wa         = 2'b00;  // 1:1
//                 out_sel    = 1;
//                 n_state    = S7;
//             end
//             default: n_state = S1;
//         endcase
//     end



// endmodule
// module data_path (
//     input  logic        clk,
//     input  logic        rst,
//     // register_file
//     input  logic        regsrc_sel,
//     input  logic [ 1:0] ra0,
//     input  logic [ 1:0] ra1,
//     input  logic [ 1:0] wa,
//     input  logic        load,
//     // out
//     input  logic        out_sel,
//     output logic        lt,
//     output logic [31:0] out
// );
//     logic [31:0] mux_ra0, mux_ra1, alu_result, wd, ra1_reg, ra0_reg;

//     assign out = (out_sel) ? ra1_reg : 32'hz;

//     mux_2x1 U_MUX_2X1 (
//         .sel(regsrc_sel),
//         .in0(32'd1),
//         .in1(alu_result),
//         .mux_out(wd)
//     );

//     register_file U_REG_FILE (
//         .*,
//         .addr_ra0(ra0),
//         .addr_ra1(ra1),
//         .rd0(ra0_reg),
//         .rd1(ra1_reg)
//     );

//     lt_comp U_IT_COMP (
//         .a(ra0_reg),
//         .b(32'd10),
//         .lt(lt)  //brench
//     );
//     alu U_ALU (
//         .a(ra0_reg),
//         .b(ra1_reg),
//         .alu_result(alu_result)
//     );
//     // mux_2x1 U_RA0_MUX (
//     //     .sel(),
//     //     .in0(0),
//     //     .in1(ra0_reg),
//     //     .mux_out(mux_ra0)
//     // );

//     // mux_2x1 U_RA1_MUX (
//     //     .sel(),
//     //     .in0(0),
//     //     .in1(ra1_reg),
//     //     .mux_out(mux_ra1)
//     // );





// endmodule

// module lt_comp (
//     input  logic [31:0] a,
//     input  logic [31:0] b,
//     output logic        lt  //brench
// );
//     assign lt = (a < b);
// endmodule

// module mux_2x1 (
//     input  logic        sel,
//     input  logic [31:0] in0,
//     input  logic [31:0] in1,
//     output logic [31:0] mux_out
// );
//     assign mux_out = (sel) ? in1 : in0;
// endmodule


// module register_file (
//     input  logic        clk,
//     // input  logic        rst,
//     input  logic        load,
//     input  logic [ 1:0] addr_ra0,
//     input  logic [ 1:0] addr_ra1,
//     input  logic [ 1:0] wa,
//     input  logic [31:0] wd,
//     output logic [31:0] rd0,
//     output logic [31:0] rd1

// );
//     logic [31:0] register_file[1:3];  // 0번지는  항상 0


//     assign rd0 = (addr_ra0) ? register_file[addr_ra0] : 0;
//     assign rd1 = (addr_ra1) ? register_file[addr_ra1] : 0;

//     always_ff @(posedge clk) begin
//         if (load) register_file[wa] <= wd;
//     end
// endmodule

// module alu (
//     input  logic [31:0] a,
//     input  logic [31:0] b,
//     output logic [31:0] alu_result
// );
//     assign alu_result = a + b;
// endmodule

