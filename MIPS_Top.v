`timescale 1ns / 1ps

module MIPS_Top (
    input clk,
    input reset,
    output [31:0] PC_Actual,
    output [31:0] Instruccion_Actual,
    output [31:0] ALU_Resultado,
    output [31:0] Dato_Escrito_Reg,
    output Zero_Flag
);
    wire [31:0] pc_out, pc_next, pc_plus4, branch_target, jump_target, mux4_out;
    wire [31:0] dr1, dr2, imm_ext, alu_b, mem_read_data;
    wire [4:0]  write_reg;
    wire [2:0]  alu_ctl_3b;
    wire [2:0]  alu_op;
    wire reg_dst, jump, branch, mem_read, mem_to_reg, mem_write, alu_src, en_br, ext_op, pc_src;

    assign PC_Actual = pc_out;

    // 1. PC e inst_mem 
    pc u_pc (
        .n_calc_dr(pc_next),
        .instrc_dr(pc_out),
        .clk(clk),
        .reset(reset)
    );

    inst_mem u_imem (
        .instrc_dr(pc_out),
        .rec_instc(Instruccion_Actual)
    );

    // 2. Unidad de Control + ExtOp para andi/ori
    Unidad_Control u_ctrl (
        .opcode(Instruccion_Actual[31:26]),
        .RegDst(reg_dst),
        .ALU_Src(alu_src),
        .MemToReg(mem_to_reg),
        .en_BR(en_br),
        .MemRead(mem_read),
        .MemWrite(mem_write),
        .Branch(branch),
        .Jump(jump),
        .ALU_Op(alu_op)
    );

    // ExtOp = 0 solo para andi (001100) y ori (001101); 1 para el resto
    assign ext_op = ~((Instruccion_Actual[31:26] == 6'b001100) || (Instruccion_Actual[31:26] == 6'b001101));

    // 3. Mux2 y reg_bank
    assign write_reg = (reg_dst) ? Instruccion_Actual[15:11] : Instruccion_Actual[20:16];

    reg_bank u_rf (
        .clk(clk),
        .en_w(en_br),
        .rdr1(Instruccion_Actual[25:21]),
        .rdr2(Instruccion_Actual[20:16]),
        .wdr(write_reg),
        .wd(Dato_Escrito_Reg),
        .rd1(dr1),
        .rd2(dr2)
    );

    // 4. Extensor de Inmediato
    Extensor_Inmediato u_ext (
        .Inmediato(Instruccion_Actual[15:0]),
        .ExtOp(ext_op),
        .ImmExt(imm_ext)
    );

    // 5. Mux3, ALU_Control y ALUMIPS
    assign alu_b = (alu_src) ? imm_ext : dr2;

    ALU_Control u_aluctrl (
        .ALU_Op(alu_op),
        .funct(Instruccion_Actual[5:0]),
        .ALU_Ctl(alu_ctl_3b)
    );

    ALUMIPS u_alu (
        .ALUctl({1'b0, alu_ctl_3b}), 
        .A(dr1),
        .B(alu_b),
        .ALUOut(ALU_Resultado),
        .Zero(Zero_Flag)
    );

    // 6. Memoria de Datos y Mux1
    Memoria_Datos u_dmem (
        .clk(clk),
        .MemWrite(mem_write),
        .MemRead(mem_read),
        .Address(ALU_Resultado),
        .WriteData(dr2),
        .ReadData(mem_read_data)
    );

    assign Dato_Escrito_Reg = (mem_to_reg) ? mem_read_data : ALU_Resultado;

    // 7. Lógica de Siguiente PC
    assign pc_plus4      = pc_out + 32'd4;
    assign branch_target = pc_plus4 + {imm_ext[29:0], 2'b00};
    assign pc_src        = branch & Zero_Flag;
    assign mux4_out      = (pc_src) ? branch_target : pc_plus4;
    assign jump_target   = {pc_plus4[31:28], Instruccion_Actual[25:0], 2'b00};
    assign pc_next       = (jump) ? jump_target : mux4_out;

endmodule
