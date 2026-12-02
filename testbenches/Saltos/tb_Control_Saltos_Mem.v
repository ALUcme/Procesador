`timescale 1ns / 1ps

module tb_Control_Saltos_Mem;

    reg clk;
    reg reset;

    wire [31:0] PC_Actual;
    wire [31:0] Instruccion_Actual;
    wire [31:0] ALU_Resultado;
    wire [31:0] Dato_Escrito_Reg;
    wire Zero_Flag;

    // Instancia del procesador completo
    MIPS_Top uut (
        .clk(clk),
        .reset(reset),
        .PC_Actual(PC_Actual),
        .Instruccion_Actual(Instruccion_Actual),
        .ALU_Resultado(ALU_Resultado),
        .Dato_Escrito_Reg(Dato_Escrito_Reg),
        .Zero_Flag(Zero_Flag)
    );

    // Reloj de 10 ns (periodo de 10 ns: cambia cada 5 ns)
    always #5 clk = ~clk;

    integer i;

    initial begin
        $dumpfile("control_saltos_mem.vcd");
        $dumpvars(0, tb_Control_Saltos_Mem);
        clk = 0;
        reset = 1;
        #12;
        reset = 0;

        // Observamos los ciclos de ejecucion y saltos
        for (i = 1; i <= 20; i = i + 1) begin
            @(negedge clk);
            $display("Ciclo %0d | PC=0x%08h | Inst=0x%08h | ALU=0x%08h | WD=0x%08h | Zero=%b",
                     i, PC_Actual, Instruccion_Actual, ALU_Resultado, Dato_Escrito_Reg, Zero_Flag);
        end

        // Revisar memoria (sw / lw)
        $display("--- Revision Memoria y Saltos ---");
        $display("Mem[2] (dir 0x08 / 0x0C segun programa) -> ram[2] = %0d (0x%08h)",
                 uut.u_dmem.ram[2], uut.u_dmem.ram[2]);
        $display("Registro $s5 (21) tras lw = %0d", uut.u_rf.registers[21]);
        $display("Registro $s6 (22) tras beq = %0d (0 si salto omitido)", uut.u_rf.registers[22]);
        $display("Registro $s7 (23) tras j   = %0d (77 si salto ejecutado)", uut.u_rf.registers[23]);

        $finish;
    end

endmodule