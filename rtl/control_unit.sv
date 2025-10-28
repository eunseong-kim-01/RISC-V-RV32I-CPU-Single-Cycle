`timescale 1ns / 1ps
`include "define.sv"

module control_unit (
    input  logic [31:0] instr_code,
    output logic [ 3:0] alu_controls,
    output logic        aluSrcMuxSel,
    output logic        reg_wr_en,
    output logic        d_wr_en,
    output logic [ 2:0] store_type,
    output logic [ 2:0] load_type,
    output logic [ 2:0] RegWdataSel,
    output logic        branch,
    output logic        jal,
    output logic        jalr
);

    //    rom [0] = 32'h004182B3; //32'b0000_0000_0100_0001_1000_0010_1011_0011; // add x5, x3, x4
    wire  [6:0] funct7 = instr_code[31:25];
    wire  [2:0] funct3 = instr_code[14:12];
    wire  [6:0] opcode = instr_code[6:0];

    logic [8:0] controls;

    assign {RegWdataSel, aluSrcMuxSel, reg_wr_en, d_wr_en, branch, jal, jalr} = controls;

    assign store_type = (opcode == `OP_S_TYPE) ? funct3 : 3'bxxx;
    assign load_type = (opcode == `OP_IL_TYPE) ? funct3 : 3'bxxx;

    always_comb begin
        case (opcode)
            // RegWdataSel, aluSrcMuxSel, reg_wr_en, d_wr_en
            `OP_R_TYPE:     controls = 9'b000010000;  // R-type
            `OP_S_TYPE:     controls = 9'b000101000;  // S-type
            `OP_IL_TYPE:    controls = 9'b001110000;  // IL-type, L-type
            `OP_I_TYPE:     controls = 9'b000110000;  // I-type
            `OP_B_TYPE:     controls = 9'b000000100;  // B-type
            `OP_LUI_TYPE:   controls = 9'b010010000;
            `OP_AUIPC_TYPE: controls = 9'b011010000;
            `OP_JAL_TYPE:   controls = 9'b100010010;
            `OP_JALR_TYPE:  controls = 9'b100110011;
            default:        controls = 9'b000000000;
        endcase
    end

    always_comb begin
        case (opcode)
            `OP_R_TYPE:     alu_controls = {funct7[5], funct3};  // R-type
            `OP_S_TYPE:     alu_controls = `ADD;  // S-type
            `OP_IL_TYPE:    alu_controls = `ADD;  // IL-type, L-type
            `OP_I_TYPE: begin
                if ({funct7[5], funct3} == 4'b1101)
                    alu_controls = {1'b1, funct3};  // I-type
                else alu_controls = {1'b0, funct3};
            end
            `OP_B_TYPE:     alu_controls = {1'b0, funct3};  // B-type
            `OP_LUI_TYPE:   alu_controls = 4'bxxxx;
            `OP_AUIPC_TYPE: alu_controls = `ADD;
            `OP_JAL_TYPE:alu_controls = 4'bxxxx;
            `OP_JALR_TYPE: alu_controls = 4'bxxxx;
            default:        alu_controls = 4'bx;
        endcase
    end



endmodule
