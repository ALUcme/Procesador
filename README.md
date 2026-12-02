# Procesador Monociclo MIPS de 32 Bits

Implementación en Verilog de un procesador monociclo MIPS de 32 bits capaz de ejecutar las 13 instrucciones obligatorias de los formatos **R**, **I** y **J**, validado mediante testbenches modulares e integrados.

> **Nota sobre ramas del repositorio:**
> * **`final` (esta rama):** Estructura limpia y organizada para evaluación, con testbenches agrupados por categoría y archivos de ondas (`.vcd`) pre-generados.
> * **`main`:** Historial completo de desarrollo y commits individuales del equipo.

---

## Arquitectura e Instrucciones Soportadas

El datapath se divide en las 5 etapas clásicas del modelo monociclo:

| Formato | Instrucciones | Módulos Principales Involucrados |
| :--- | :--- | :--- |
| **R** | `add`, `sub`, `slt`, `or`, `and` | `PC`, `Inst_Mem`, `Reg_Bank`, `Unidad_Control`, `ALU_Control`, `ALUMIPS`, `Mux2a1` |
| **I** | `addi`, `slti`, `andi`, `ori`, `lw`, `sw`, `beq` | `Extensor_Inmediato`, `Memoria_Datos`, `ShiftLeft2`, `Sumador32`, `Siguiente_PC` |
| **J** | `j` | `Siguiente_PC`, `Mux2a1` |

---

## Estructura del Repositorio (`final`)

```text
PROCESADOR/
├── PC.v                      # Contador de programa (32 bits)
├── Inst_Mem.v                # Memoria de instrucciones (precargada desde instrucciones.mem)
├── Reg_Bank.v                # Banco de 32 registros de 32 bits ($zero protegido)
├── Unidad_Control.v          # Decodificador principal (opcode -> señales de control)
├── Extensor_Inmediato.v      # Extensión con signo y con ceros (16 -> 32 bits)
├── ALU_Control.v             # Decodificador secundario (ALUOp + funct -> ALUCtl)
├── ALUMIPS.v                 # Unidad aritmético-lógica de 32 bits + bandera Zero
├── Memoria_Datos.v           # Memoria RAM de datos para lw y sw
├── Siguiente_PC.v            # Lógica de avance (PC+4, Branch y Jump)
├── Sumador32.v               # Sumador de 32 bits
├── ShiftLeft2.v              # Desplazamiento lógico a la izquierda (x4)
├── Mux2a1.v                  # Multiplexor genérico 2 a 1
├── MIPS_Top.v                # Módulo de integración del procesador completo
├── instrucciones.mem         # Programa de prueba completo (21 palabras hexadecimales)
├── README.md                 # Documentación y guía de reproducción
└── testbenches/
    ├── CPU/
    │   ├── tb_MIPS_Top.v             # Testbench integral (17 comprobaciones [PASS])
    │   ├── instrucciones.mem         # Programa completo (13 instrucciones + casos borde)
    │   └── mips_completo.vcd         # Traza de ondas pre-generada
    ├── Formato I/
    │   ├── tb_RegistrosI.v           # Pruebas unitarias Formato I y memoria (6 [PASS])
    │   └── formato_i.vcd             # Traza de ondas pre-generada
    ├── Formato R/
    │   ├── tb_R_Op.v                 # Pruebas unitarias Formato R y $zero (7 [PASS])
    │   ├── instrucciones.mem         # Programa unitario Formato R (7 palabras)
    │   └── formato_r.vcd             # Traza de ondas pre-generada
    └── Saltos/
        ├── tb_Control_Saltos_Mem.v   # Verificación detallada de memoria, beq y j
        ├── instrucciones.mem         # Programa completo (21 palabras)
        └── control_saltos_mem.vcd    # Traza de ondas pre-generada
