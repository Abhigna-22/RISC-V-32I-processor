module DataMemory(
    input logic             clk,
    input logic [31:0]      Address,
    input logic [31:0]      Data,
    input logic             MemWriteEnable,
    output logic[31:0]      ReadData
);

    //256 words of 32-bit memory
    reg [31:0] mem [0:255];

    //Word aligned Addressing
    wire [7:0] word_addr;
    assign word_addr=Address[9:2];

    // Write operation (synchronous)
    always_ff@(posedge clk)
    begin
        if(MemWriteEnable )  
            mem[word_addr]<=Data;
    end

    assign ReadData=(MemWriteEnable)?0:mem[word_addr];


endmodule