`timescale 1ns / 1ps
module RV32I_TOP (
    input logic clk,
    input logic reset
);

    logic [31:0] instr_code, instr_rAddr;
    logic [31:0] dAddr, dWdata, dRdata;
    logic d_wr_en;
    logic [2:0] store_type, load_type;


    RV32I_Core U_RV32I_CPU (
        .*,
        .store_type(store_type),
        .load_type(load_type),
        .dRdata(dRdata)
    );
    instr_mem U_Instr_Mem (.*);

    data_mem U_Data_Mem (
        .clk(clk),
        .d_wr_en(d_wr_en),
        .store_type(store_type),
        .load_type(load_type),
        .dAddr(dAddr),
        .dWdata(dWdata),
        .dRdata(dRdata)
    );

endmodule

module RV32I_Core (
    input  logic        clk,
    input  logic        reset,
    input  logic [31:0] instr_code,
    input  logic [31:0] dRdata,
    output logic [31:0] dAddr,
    output logic [31:0] dWdata,
    output logic [31:0] instr_rAddr,
    output logic        d_wr_en,
    output logic [ 2:0] store_type,
    output logic [ 2:0] load_type
);
    logic [3:0] alu_controls;
    logic reg_wr_en, w_aluSrcMuxSel, w_jal, w_jalr;
    logic [2:0] w_RegWdataSel;
    control_unit U_CONTROL_UNIT (
        .instr_code  (instr_code),
        .alu_controls(alu_controls),
        .aluSrcMuxSel(w_aluSrcMuxSel),
        .reg_wr_en   (reg_wr_en),
        .d_wr_en     (d_wr_en),
        .store_type  (store_type),
        .load_type   (load_type),
        .RegWdataSel (w_RegWdataSel),
        .branch      (branch),
        .jal         (w_jal),
        .jalr        (w_jalr)
    );

    datapath U_DATAPATH (
        .clk         (clk),
        .reset       (reset),
        .instr_code  (instr_code),
        .reg_wr_en   (reg_wr_en),
        .alu_controls(alu_controls),
        .aluSrcMuxSel(w_aluSrcMuxSel),
        .RegWdataSel (w_RegWdataSel),
        .dRdata      (dRdata),
        .instr_rAddr (instr_rAddr),
        .dAddr       (dAddr),
        .dWdata      (dWdata),
        .branch      (branch),
        .jal         (w_jal),
        .jalr        (w_jalr)
    );

endmodule
