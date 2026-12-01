module reg_bank (
    input  wire        clk,
    // Lectura
    input  wire [4:0]  rdr1,       
    output wire [31:0] rd1,
    input  wire [4:0]  rdr2,  
    output wire [31:0] rd2,
    // Escritura
    input  wire        en_w, 
    input  wire [4:0]  wdr,        
    input  wire [31:0] wd   
);
    // Matriz: 32 filas (32 bits)
    reg [31:0] registers [0:31];
    integer i;
    // Inicializacion en 0 (32 bits)
    initial begin
        for (i = 0; i < 32; i = i + 1)
            registers[i] = 32'h00000000;
    end
    // Lectura combinacional, protección reg $zero (5'd0)
    assign rd1 = (rdr1 == 5'd0) ? 32'h00000000 : registers[rdr1];
    assign rd2 = (rdr2 == 5'd0) ? 32'h00000000 : registers[rdr2];
    // Escritura síncrona, protección reg $zero (5'd0)
    always @(posedge clk) begin
        if (en_w && (wdr != 5'd0)) begin
            registers[wdr] <= wd;
        end
    end
endmodule