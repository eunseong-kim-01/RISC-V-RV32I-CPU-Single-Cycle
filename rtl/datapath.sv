`timescale 1ns / 1ps

`include "define.sv"

module datapath (
    input  logic        clk,
    input  logic        reset,
    input  logic [31:0] instr_code,
    input  logic [ 3:0] alu_controls,
    input  logic        reg_wr_en,
    input  logic        aluSrcMuxSel,
    input  logic [ 2:0] RegWdataSel,
    input  logic        branch,
    input  logic        jal,
    input  logic        jalr,
    input  logic [31:0] dRdata,
    output logic [31:0] instr_rAddr,
    output logic [31:0] dAddr,
    output logic [31:0] dWdata
);

    logic [31:0] w_regfile_rd1, w_regfile_rd2, w_alu_result, w_RegWdataOut;
    logic [31:0]
        w_imm_Ext,
        w_aluSrcMux_out,
        w_pc_MuxOut,
        w_pc_add_4,
        w_extendpcadder_out,
        w_rs1pc_MuxOut;
    logic w_branch_btaken, btaken, w_jal_or_bband;

    assign dAddr = w_alu_result;
    assign dWdata = w_regfile_rd2;
    assign w_branch_btaken = branch & btaken;
    assign w_jal_or_bband = w_branch_btaken | jal;

    /* mux_2x1 U_PC_MUX (
        .sel w_branch_btaken),
        .x0 (32'd4),       // 0 : 4
        .x1 (w_imm_Ext),   // 1 : imm_ext
        .y  (w_pc_MuxOut)
    ); */

    adder U_PC_ADDER (
        .a  (instr_rAddr),
        .b  (32'd4),
        .sum(w_pc_add_4)
    );

    program_counter U_PC (
        .clk    (clk),
        .reset  (reset),
        .pc_Next(w_pc_MuxOut),
        .pc     (instr_rAddr)
    );

    register_file U_REG_FILE (
        .clk      (clk),
        .RA1      (instr_code[19:15]),  // read address 1
        .RA2      (instr_code[24:20]),  // read address 2
        .WA       (instr_code[11:7]),   // write address
        .reg_wr_en(reg_wr_en),          // write enable
        .WData    (w_RegWdataOut),      // write data
        .RD1      (w_regfile_rd1),      // read data 1
        .RD2      (w_regfile_rd2)       // read data 2
    );

    /* mux_2x1 U_RegWdataMux (
        .sel(RegWdataSel),
        .x0 (w_alu_result),  // sel : 0 -> regFile R2
        .x1 (dRdata),        // sel : 1 -> imm [31:0]
        .y  (w_RegWdataOut)  // to ALU R2
    ); */


    adder U_extendpc_adder (
        .a  (w_imm_Ext),
        .b  (w_rs1pc_MuxOut),
        .sum(w_extendpcadder_out)
    );

    mux_2x1 U_rs1pc_MUX (
        .sel(jalr),
        .x0 (instr_rAddr),
        .x1 (w_regfile_rd1),
        .y  (w_rs1pc_MuxOut)
    );



    mux_2x1 U_adder2_MUX (
        .sel(w_jal_or_bband),
        .x0 (w_pc_add_4),
        .x1 (w_extendpcadder_out),
        .y  (w_pc_MuxOut)
    );


    mux_5x1 U_MUX_5x1 (
        .sel(RegWdataSel),
        .x0(w_alu_result),  // sel : 00
        .x1(dRdata),  // sel : 01 
        .x2(w_imm_Ext),  // sel : 10 
        .x3(w_extendpcadder_out),  // sel : 11 
        .x4(w_pc_add_4),
        .y(w_RegWdataOut)  // to ALU R2
    );


    ALU U_ALU (
        .a           (w_regfile_rd1),
        .b           (w_aluSrcMux_out),
        .alu_controls(alu_controls),
        .branch      (branch),
        .alu_result  (w_alu_result),
        .btaken      (btaken)
    );

    mux_2x1 U_AluSrcMux (
        .sel(aluSrcMuxSel),
        .x0 (w_regfile_rd2),   // sel : 0 -> regFile R2
        .x1 (w_imm_Ext),       // sel : 1 -> imm [31:0]
        .y  (w_aluSrcMux_out)  // to ALU R2
    );

    extend U_Extend (
        .instr_code(instr_code),
        .imm_Ext   (w_imm_Ext)
    );

endmodule

module program_counter (
    input  logic        clk,
    input  logic        reset,
    input  logic [31:0] pc_Next,
    output logic [31:0] pc
);
    register U_PC_REG (
        .clk(clk),
        .reset(reset),
        .d(pc_Next),
        .q(pc)
    );
endmodule

module register (
    input  logic        clk,
    input  logic        reset,
    input  logic [31:0] d,
    output logic [31:0] q
);

    always_ff @(posedge clk, posedge reset) begin
        if (reset) begin
            q <= 0;
        end else begin
            q <= d;
        end
    end

endmodule

module register_file (
    input  logic        clk,
    input  logic [ 4:0] RA1,        // read address 1
    input  logic [ 4:0] RA2,        // read address 2
    input  logic [ 4:0] WA,         // write address
    input  logic        reg_wr_en,  // write enable
    input  logic [31:0] WData,      // write data
    output logic [31:0] RD1,        // read data 1
    output logic [31:0] RD2         // read data 2
);

    logic [31:0] reg_file[0:31];  // 32bit 32개.


    initial begin
        reg_file[0] = 32'd0;

        /* for (int i = 1; i < 32; i++) begin
            reg_file[i] = i;
        end */
    end

   // reg_file[22] = 32'hFFFFFFF0;

    /*     initial begin
        reg_file[0] = 32'd0;
        reg_file[1] = 32'd1;
        reg_file[2] = 32'd2;
        reg_file[3] = 32'd3;
        reg_file[4] = 32'd4;
        reg_file[5] = 32'd5;
        reg_file[6] = 32'd6;
        reg_file[7] = 32'd7;
        reg_file[8] = 32'd8;
        reg_file[9] = 32'd9;
    end */

    /* always_ff @(posedge clk) begin
        if (reg_wr_en) begin
            reg_file[WA] <= WData;
        end
    en */

        always_ff @(posedge clk) begin
        if (reg_wr_en && (WA != 5'b0)) begin
            reg_file[WA] <= WData;
        end
    end

    // register address = 0 is zero return
    assign RD1 = (RA1 != 0) ? reg_file[RA1] : 0;
    assign RD2 = (RA2 != 0) ? reg_file[RA2] : 0;

endmodule

module ALU (
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic [ 3:0] alu_controls,
    input  logic        branch,
    output logic [31:0] alu_result,
    output logic        btaken
);
    always_comb begin
        case (alu_controls)
            `ADD: alu_result = a + b;
            `SUB: alu_result = a - b;
            `SLL: alu_result = a << b[4:0];  // max 32 bit shift
            `SRL: alu_result = a >> b[4:0];  // 0으로 extend
            `SRA:
            alu_result = $signed(a) >>> b[4:0];  // [31] extend by signed bit
            `SLT: alu_result = ($signed(a) < $signed(b)) ? 1 : 0;
            `SLTU: alu_result = (a < b) ? 1 : 0;  // unsigned SLT
            `XOR: alu_result = a ^ b;  // xor
            `OR: alu_result = a | b;  // or
            `AND: alu_result = a & b;  // and
            default: alu_result = 32'bx;
        endcase
    end

    // branch
    always_comb begin
        if (branch) begin
            case (alu_controls[2:0])
                `BEQ: btaken = ($signed(a) == $signed(b));
                `BNE: btaken = ($signed(a) != $signed(b));
                `BLT: btaken = ($signed(a) < $signed(b));
                `BGE: btaken = ($signed(a) >= $signed(b));
                `BLTU: btaken = ($unsigned(a) < $unsigned(b));
                `BGEU: btaken = ($unsigned(a) >= $unsigned(b));
                default: btaken = 1'b0;
            endcase
        end else begin
            btaken = 1'b0;
        end
    end
endmodule

module extend (
    input  logic [31:0] instr_code,
    output logic [31:0] imm_Ext
);
    //wire [6:0] funct7 = instr_code[31:25];
    //wire funct7 = instr_code[30];
    wire [2:0] funct3 = instr_code[14:12];
    wire [6:0] opcode = instr_code[6:0];

    always_comb begin
        case (opcode)
            `OP_R_TYPE: imm_Ext = 32'bx;
            // 20 literal 1'b0, imm [11:5] 7bit, imm[4:0] 5bit 
            `OP_S_TYPE:
            imm_Ext = {
                {20{instr_code[31]}}, instr_code[31:25], instr_code[11:7]
            };
            `OP_IL_TYPE: imm_Ext = {{20{instr_code[31]}}, instr_code[31:20]};
            `OP_I_TYPE: imm_Ext = {{20{instr_code[31]}}, instr_code[31:20]};
            `OP_B_TYPE:
            imm_Ext = {
                {20{instr_code[31]}},
                instr_code[7],
                instr_code[30:25],
                instr_code[11:8],
                1'b0
            };
            `OP_LUI_TYPE: imm_Ext = {instr_code[31:12], 12'b0};
            `OP_AUIPC_TYPE: imm_Ext = {instr_code[31:12], 12'b0};
            `OP_JAL_TYPE : imm_Ext = {{12{instr_code[31]}},instr_code[19:12],instr_code[20],instr_code[31:21],1'b0};
            `OP_JALR_TYPE: imm_Ext = {{20{instr_code[31]}}, instr_code[31:20]};
            default: imm_Ext = 32'bx;
        endcase
    end

endmodule

module mux_2x1 (
    input               sel,
    input  logic [31:0] x0,   // sel : 0 -> regFile R2
    input  logic [31:0] x1,   // sel : 1 -> imm [31:0]
    output logic [31:0] y     // to ALU R2
);

    assign y = sel ? x1 : x0;

endmodule

module mux_5x1 (
    input        [ 2:0] sel,
    input  logic [31:0] x0,   // sel : 000
    input  logic [31:0] x1,   // sel : 001 
    input  logic [31:0] x2,   // sel : 010 
    input  logic [31:0] x3,   // sel : 011 
    input  logic [31:0] x4,   // sel : 100 
    output logic [31:0] y     // to ALU R2
);

    always_comb begin
        case (sel)
            3'b000:  y = x0;
            3'b001:  y = x1;
            3'b010:  y = x2;
            3'b011:  y = x3;
            3'b100:  y = x4;
            default: y = 32'bx;
        endcase
    end

endmodule



module adder (
    input  logic [31:0] a,
    input  logic [31:0] b,
    output logic [31:0] sum
);
    assign sum = a + b;
endmodule

