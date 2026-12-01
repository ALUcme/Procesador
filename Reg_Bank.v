module reg_bank (
    input  wire        clk,
    input  wire        en_BR,     
    input  wire [4:0]  AR1,       
    input  wire [4:0]  AR2,       
    input  wire [4:0]  AW,        
    input  wire [31:0] DW,     
    output wire [31:0] DR1,       
    output wire [31:0] DR2        
);
    reg [31:0] registers [0:31];
    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            registers[i] = 32'h00000000;
    end
    assign DR1 = (AR1 == 5'd0) ? 32'h00000000 : registers[AR1];
    assign DR2 = (AR2 == 5'd0) ? 32'h00000000 : registers[AR2];
    always @(posedge clk) begin
        if (en_BR && (AW != 5'd0)) begin
            registers[AW] <= DW;
        end
    end
endmodule