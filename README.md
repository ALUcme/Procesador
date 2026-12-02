## Codigo  mas organizado en la Branch Final 

# Procesador MIPS Monociclo (32 bits) — ALUcme

Implementación en Verilog HDL de un procesador MIPS monociclo de 32 bits con soporte para 13 instrucciones de los formatos R, I y J (`add`, `sub`, `and`, `or`, `slt`, `addi`, `andi`, `ori`, `slti`, `lw`, `sw`, `beq`, `j`).

## Herramientas y Entorno de Simulación
* **Lenguaje:** Verilog HDL (IEEE 1364-2005)
* **Simuladores compatibles:**
  * **ModelSim / QuestaSim** (Intel FPGA Edition)
  * **Icarus Verilog (`iverilog`)** v11.0+ junto con **GTKWave** para visualización de ondas (`.vcd`)
* **Dependencias:** Ninguna librería externa requerida; todos los módulos y bancos de pruebas son autocontenidos en Verilog estándar.

## Estructura del Proyecto
* `MIPS_Top.v`: Módulo principal que interconecta el camino de datos (datapath) y la unidad de control.
* `Unidad_Control.v` / `ALU_Control.v`: Decodificación de `opcode` (6 bits) y `funct` (6 bits).
* `ALUMIPS.v` / `Extensor_Inmediato.v`: Unidad aritmético-lógica de 32 bits y extensión de signo/ceros (`ExtOp`).
* `pc.v` / `Siguiente_PC.v` / `Sumador32.v`: Gestión del Program Counter (`PC + 4`, `beq` y `j`).
* `inst_mem.v` / `Memoria_Datos.v` / `reg_bank.v`: Memoria de instrucciones, memoria de datos y banco de 32 registros.
* `MIPS_Top_tb.v`: Testbench integral con verificación automática (`[PASS]` / `[FAIL]`) de las 13 instrucciones.

## Pasos para Reproducir las Simulaciones

### Opción A: Usando Icarus Verilog y GTKWave
1. Clonar el repositorio:
   ```bash
   git clone [https://github.com/ALUcme/Procesador.git](https://github.com/ALUcme/Procesador.git)
   cd Procesador
