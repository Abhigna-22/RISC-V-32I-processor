`timescale 1ns / 1ps
parameter START_ADDR = 32'h00000000;

module Instruction_Fetch (
    input  logic        clk,
    input  logic        reset,

    // Control from Execute stage
    input  logic        PCSrcE,
    input  logic [31:0] PCTargetE,

    // Decode stage outputs
    output logic [31:0] InstD,
    output logic [31:0] PCD,
    output logic [31:0] PCPlus4D

);
    // Instruction memory interface
    //logic [31:0] PCF;
    logic [31:0] InstF;

    // ============================
    // Fetch stage signals
    // ============================
    logic [31:0] PC_next;
    logic [31:0] PC_plus4_F;
    logic [31:0] PC_F=32'b0;

    // ============================
    // Next PC selection
    // ============================
    assign PC_plus4_F = PC_F + 32'd4;
    assign PC_next    = (PCSrcE) ? PCTargetE : PC_plus4_F;

    // ============================
    // PC register (Fetch stage)
    // ============================-verified
    always_ff @(posedge clk) begin
        if (reset)
            PC_F <= START_ADDR;
        else
            PC_F <= PC_next;
    end


    // ============================
    // Instruction memory
    // ============================-verified
        Instruction_memory IM1(.address(PC_F),
                               .Instruction(InstF));

    // ============================
    // IF/ID pipeline registers
    // ============================-verified
    always_ff @(posedge clk) begin
        if (reset) begin
            InstD     <= 32'd0;
            PCD       <= 32'd0;
            PCPlus4D  <= 32'd0;
        end
        else begin
            InstD     <= InstF;
            PCD       <= PC_F;
            PCPlus4D  <= PC_plus4_F;
        end
    end

endmodule
