`timescale 1ns / 1ps
//`include "define.sv"

module data_mem (
    input  logic        clk,
    input  logic        d_wr_en,
    input  logic [ 2:0] store_type,
    input  logic [ 2:0] load_type,
    input  logic [31:0] dAddr,
    input  logic [31:0] dWdata,
    output logic [31:0] dRdata
);

    /* logic [7:0] data_mem[0:127];

    initial begin
        for (int i = 0; i < 64; i++) begin
            data_mem[i] = i + 32'h8765_4321;
        end
    end

    always_ff @(posedge clk) begin
        if (d_wr_en) begin
            case (store_type)
                3'b000: begin  // sb (Store Byte)
                    data_mem[dAddr] <= dWdata[7:0];
                end
                3'b001: begin  // sh (Store Half-word)
                    data_mem[dAddr]   <= dWdata[7:0];
                    data_mem[dAddr+1] <= dWdata[15:8];
                end
                3'b010: begin  // sw (Store Word)
                    data_mem[dAddr]   <= dWdata[7:0];
                    data_mem[dAddr+1] <= dWdata[15:8];
                    data_mem[dAddr+2] <= dWdata[23:16];
                    data_mem[dAddr+3] <= dWdata[31:24];
                end
            endcase
        end
    end

    always_comb begin
        case (load_type)
            3'b000: begin  // LB
                logic [7:0] byte_data;
                byte_data = data_mem[dAddr];
                dRdata = {{24{byte_data[7]}}, byte_data};
            end
            3'b001: begin  //LH
                logic [15:0] half_word_data;
                half_word_data = {data_mem[dAddr+1], data_mem[dAddr]};
                dRdata = {{16{half_word_data[15]}}, half_word_data};
            end
            3'b010: begin  // LW
                dRdata = {
                    data_mem[dAddr+3],
                    data_mem[dAddr+2],
                    data_mem[dAddr+1],
                    data_mem[dAddr]
                };
            end
            3'b100: begin  //LBU
                logic [7:0] byte_data;
                byte_data = data_mem[dAddr];
                dRdata = {{24{1'b0}}, byte_data};

            end
            3'b101: begin  //LHU
                logic [15:0] half_word_data;
                half_word_data = {data_mem[dAddr+1], data_mem[dAddr]};
                dRdata = {{16{1'b0}}, half_word_data};

            end
            default: begin
                dRdata = 32'bx;
            end
        endcase
    end  */

    /*     assign dRdata = {
        data_mem[dAddr+3], data_mem[dAddr+2], data_mem[dAddr+1], data_mem[dAddr]
    };


 */
    logic [31:0] data_mem  [0:499];
    logic [ 3:0] word_addr;
    assign word_addr = dAddr[5:2];

    initial begin
        for (int i = 0; i < 16; i++) begin
            data_mem[i] = i + 32'h8765_4321;
        end
    end

    // Write logic
    always_ff @(posedge clk) begin
        if (d_wr_en) begin
            case (store_type)
                3'b000: begin  // sb (Store Byte)
                    case (dAddr[1:0])
                        2'b00: data_mem[word_addr][7:0] <= dWdata[7:0];
                        2'b01: data_mem[word_addr][15:8] <= dWdata[7:0];
                        2'b10: data_mem[word_addr][23:16] <= dWdata[7:0];
                        2'b11: data_mem[word_addr][31:24] <= dWdata[7:0];
                    endcase
                end
                3'b001: begin  // sh (Store Half-word)
                    case (dAddr[1])
                        1'b0: data_mem[word_addr][15:0] <= dWdata[15:0];
                        1'b1: data_mem[word_addr][31:16] <= dWdata[15:0];
                    endcase
                end
                3'b010: begin  // sw (Store Word)
                    data_mem[word_addr] <= dWdata;
                end
            endcase
        end
    end

    always_comb begin
        logic [31:0] word_data;
        word_data = data_mem[word_addr]; // First, read the entire 32-bit word

        case (load_type)
            3'b000: begin  // 3'b000, Load Byte (signed)
                logic [7:0] byte_data;
                case (dAddr[1:0])
                    2'b00:   byte_data = word_data[7:0];
                    2'b01:   byte_data = word_data[15:8];
                    2'b10:   byte_data = word_data[23:16];
                    2'b11:   byte_data = word_data[31:24];
                    default: byte_data = 8'bx;
                endcase
                dRdata = {{24{byte_data[7]}}, byte_data};  // Sign-extend
            end

            3'b001: begin  // 3'b001, Load Half-word (signed)
                logic [15:0] half_word;
                case (dAddr[1])
                    1'b0: half_word = word_data[15:0];
                    1'b1: half_word = word_data[31:16];
                    default: half_word = 16'bx;
                endcase
                dRdata = {{16{half_word[15]}}, half_word};  // Sign-extend
            end

            3'b010: begin  // 3'b010, Load Word
                dRdata = word_data;
            end

            3'b100: begin  // 3'b100, Load Byte (unsigned)
                logic [7:0] byte_data;
                case (dAddr[1:0])
                    2'b00:   byte_data = word_data[7:0];
                    2'b01:   byte_data = word_data[15:8];
                    2'b10:   byte_data = word_data[23:16];
                    2'b11:   byte_data = word_data[31:24];
                    default: byte_data = 8'bx;
                endcase
                dRdata = {{24{1'b0}}, byte_data};  // Zero-extend
            end


            3'b101: begin  // 3'b101, Load Half-word (unsigned)
                logic [15:0] half_word;
                case (dAddr[1])
                    1'b0: half_word = word_data[15:0];
                    1'b1: half_word = word_data[31:16];
                    default: half_word = 16'bx;
                endcase
                dRdata = {{16{1'b0}}, half_word};  // Zero-extend
            end

            default: begin
                dRdata = 32'bx;
            end
        endcase
    end

endmodule
