`timescale 1ns / 1ps

module tb_formato_r;

    reg         clk;
    reg         reset;
    reg         en_w;
    reg  [2:0]  ALU_Op;

    // Cables de tus módulos (PC, Inst_Mem, Reg_Bank)
    wire [31:0] pc_out;
    wire [31:0] pc_next;
    wire [31:0] instr;
    wire [31:0] rd1;
    wire [31:0] rd2;

    // Cables de ALU_Control y ALUMIPS
    wire [2:0]  alu_ctl_3b;
    wire [31:0] alu_out;
    wire        zero_flag;

    // Avance secuencial del PC (+4 bytes por ciclo)
    assign pc_next = pc_out + 32'd4;

    // 1. Instanciación de tus 3 módulos
    pc u_pc (
        .n_calc_dr (pc_next),
        .instrc_dr (pc_out),
        .clk       (clk),
        .reset     (reset)
    );

    inst_mem u_imem (
        .instrc_dr (pc_out),
        .rec_instc (instr)
    );

    reg_bank u_rf (
        .clk  (clk),
        .rdr1 (instr[25:21]), // rs
        .rd1  (rd1),
        .rdr2 (instr[20:16]), // rt
        .rd2  (rd2),
        .en_w (en_w),
        .wdr  (instr[15:11]), // rd
        .wd   (alu_out)
    );

    // 2. Instanciación de ALU_Control y ALUMIPS para ejecutar Formato R
    ALU_Control u_aluctrl (
        .ALU_Op  (ALU_Op),
        .funct   (instr[5:0]),
        .ALU_Ctl (alu_ctl_3b)
    );

    ALUMIPS u_alu (
        .ALUctl ({1'b0, alu_ctl_3b}),
        .A      (rd1),
        .B      (rd2),
        .ALUOut (alu_out),
        .Zero   (zero_flag)
    );

    // Reloj de 10 ns (100 MHz)
    always #5 clk = ~clk;

    integer ciclo;

    initial begin
        // Exportar ondas para GTKWave
        $dumpfile("formato_r.vcd");
        $dumpvars(0, tb_formato_r);

        // Estado inicial y Reset
        clk    = 0;
        reset  = 1;
        en_w   = 0;
        ALU_Op = 3'b010; // Código Formato R en ALU_Control
        #12;

        // Precarga del estado inicial del banco de registros: $t0 ($8) = 20, $t1 ($9) = 15
        u_rf.registers[8] = 32'd20;
        u_rf.registers[9] = 32'd15;

        // Liberar reset y habilitar escritura en banco de registros
        reset = 0;
        en_w  = 1;

        $display("===================================================================================");
        $display("Ciclo | PC   | Inst Hex   | Operacion          | rd1 (rs) | rd2 (rt) | ALUOut (wd)");
        $display("===================================================================================");

        for (ciclo = 1; ciclo <= 7; ciclo = ciclo + 1) begin
            @(negedge clk);
            $display("  %0d   | 0x%02h | 0x%08h | funct=%b |   %02d     |   %02d     | %0d (0x%08h)",
                     ciclo, pc_out, instr, instr[5:0], rd1, rd2, alu_out, alu_out);
            @(posedge clk);
            #1;
        end

        $display("\n================ VERIFICACION AUTOMATICA (FORMATO R + $zero) ================");
        check_reg(5'd10, 32'd35, "add $t2, $t0, $t1  (20 + 15 = 35)");
        check_reg(5'd11, 32'd5,  "sub $t3, $t0, $t1  (20 - 15 = 5)");
        check_reg(5'd12, 32'd1,  "slt $t4, $t1, $t0  (15 < 20 -> Verdadero = 1)");
        check_reg(5'd13, 32'd0,  "slt $t5, $t0, $t1  (20 < 15 -> Falso = 0)");
        check_reg(5'd14, 32'd31, "or  $t6, $t0, $t1  (20 | 15 = 31)");
        check_reg(5'd15, 32'd4,  "and $t7, $t0, $t1  (20 & 15 = 4)");
        check_reg(5'd0,  32'd0,  "add $zero, $t0, $t1 (Proteccion $zero == 0)");
        $display("=============================================================================");
        $finish;
    end

    task check_reg;
        input [4:0]   reg_num;
        input [31:0]  esperado;
        input [319:0] descripcion;
        begin
            if (u_rf.registers[reg_num] === esperado)
                $display("[PASS] %0s -> Leido: %0d", descripcion, u_rf.registers[reg_num]);
            else
                $display("[FAIL] %0s -> Esperado: %0d, Leido: %0d", descripcion, esperado, u_rf.registers[reg_num]);
        end
    endtask

endmodule