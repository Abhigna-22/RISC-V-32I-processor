`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.10.2025 12:44:30
// Design Name: 
// Module Name: instruction_memory
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Instruction_memory(
    input logic [31:0]address,
    output logic [31:0]Instruction
);
    reg [31:0] mem [0:255]; //256 words with 32 bits each (1KB memory)

    initial begin
        $readmemh("program.hex", mem);
    end
    assign Instruction=mem[address[9:2]];

    // addr[9:2] because:
    // - word aligned (ignore lower 2 bits)
    // - 256 entries need 8 bits (2^8 = 256)

endmodule
