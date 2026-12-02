
`timescale 1ns / 1ps

module TB_RegistrosI;

    reg clk;
    reg [31:0] inst;
    reg [31:0] rs_val;
    reg [31:0] rt_val;
    reg ExtOp;
    reg [3:0] ALUctl;
    reg MemWrite;
    reg MemRead;

    wire [31:0] imm_ext;
    wire [31:0] alu_out;
    wire [31:0] mem_read_data;
    wire zero;

    Extensor_Inmediato u_ext (
        .Inmediato(inst[15:0]),
        .ExtOp(ExtOp),
        .ImmExt(imm_ext)
    );

    ALUMIPS u_alu (
        .ALUctl(ALUctl),
        .A(rs_val),
        .B(imm_ext),
        .ALUOut(alu_out),
        .Zero(zero)
    );

    Memoria_Datos u_dmem (
        .clk(clk),
        .MemWrite(MemWrite),
        .MemRead(MemRead),
        .Address(alu_out),
        .WriteData(rt_val),
        .ReadData(mem_read_data)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("formato_i.vcd");
        $dumpvars(0, TB_RegistrosI);
        clk = 0;
        MemWrite = 0;
        MemRead = 0;
        rt_val = 32'd0;

        inst = 32'h2109FFFB; rs_val = 32'd20; ExtOp = 1'b1; ALUctl = 4'b0010;
        #10;
        if (alu_out === 32'd15 && imm_ext === 32'hFFFFFFFB)
            $display("[PASS] Caso 1 (addi negativo): 20 + (-5) = %0d | ImmExt = 0x%h", $signed(alu_out), imm_ext);
        else
            $display("[FAIL] Caso 1: Esperado 15, Obtenido %0d", $signed(alu_out));

        inst = 32'h310A800F; rs_val = 32'hFFFF80FF; ExtOp = 1'b0; ALUctl = 4'b0000;
        #10;
        if (alu_out === 32'h0000800F && imm_ext === 32'h0000800F)
            $display("[PASS] Caso 2 (andi bit15=1): Resultado = 0x%h | ImmExt = 0x%h", alu_out, imm_ext);
        else
            $display("[FAIL] Caso 2: Esperado 0x0000800F, Obtenido 0x%h", alu_out);

        inst = 32'h350BF001; rs_val = 32'h00000110; ExtOp = 1'b0; ALUctl = 4'b0001;
        #10;
        if (alu_out === 32'h0000F111 && imm_ext === 32'h0000F001)
            $display("[PASS] Caso 3 (ori  bit15=1): Resultado = 0x%h | ImmExt = 0x%h", alu_out, imm_ext);
        else
            $display("[FAIL] Caso 3: Esperado 0x0000F111, Obtenido 0x%h", alu_out);

        inst = 32'h290CFFFE; rs_val = -32'sd10; ExtOp = 1'b1; ALUctl = 4'b0111;
        #10;
        if (alu_out === 32'd1)
            $display("[PASS] Caso 4A (slti negativo verdadero): -10 < -2 -> %0d", alu_out);
        else
            $display("[FAIL] Caso 4A: Esperado 1, Obtenido %0d", alu_out);

        inst = 32'h290CFFFE; rs_val = 32'sd5; ExtOp = 1'b1; ALUctl = 4'b0111;
        #10;
        if (alu_out === 32'd0)
            $display("[PASS] Caso 4B (slti negativo falso): 5 < -2 -> %0d", alu_out);
        else
            $display("[FAIL] Caso 4B: Esperado 0, Obtenido %0d", alu_out);

        inst = 32'hAC08000C; rs_val = 32'd0; rt_val = 32'hCAFE1234;
        ExtOp = 1'b1; ALUctl = 4'b0010; MemWrite = 1'b1; MemRead = 1'b0;
        @(posedge clk); 
        #2;
        MemWrite = 1'b0; MemRead = 1'b1;
        #8;
        if (mem_read_data === 32'hCAFE1234)
            $display("[PASS] Caso 5 (Memoria_Datos): Dir 0x%h -> Dato leido = 0x%h", alu_out, mem_read_data);
        else
            $display("[FAIL] Caso 5 (Memoria_Datos): Esperado 0xCAFE1234, Obtenido 0x%h", mem_read_data);

        $display("=====================================================================");
        $finish;
    end

endmodule