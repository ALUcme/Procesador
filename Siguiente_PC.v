module Siguiente_PC (
    input [31:0] pc_actual,     // Direccion actual del PC
    input [31:0] inm_ext,       // Inmediato extendido a 32 bits
    input [25:0] indice_j,      // Campo index de 26 bits para salto j
    input Branch,               // 1 si es instruccion beq
    input Zero,                 // 1 si los registros en beq son iguales
    input Jump,                 // 1 si es instruccion j
    output [31:0] pc_siguiente, // Siguiente direccion del PC
    output [31:0] pc_mas_4      // Direccion PC + 4
);

    wire [31:0] dir_beq;
    wire [31:0] pc_branch;
    wire [31:0] dir_j;

    assign pc_mas_4  = pc_actual + 32'd4;
    assign dir_beq   = pc_mas_4 + {inm_ext[29:0], 2'b00};
    assign pc_branch = (Branch && Zero) ? dir_beq : pc_mas_4;
    assign dir_j     = {pc_mas_4[31:28], indice_j, 2'b00};

    assign pc_siguiente = Jump ? dir_j : pc_branch;

endmodule