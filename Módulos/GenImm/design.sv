// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales
// Grupo:  QBits 506 (Grupo 03)
//
// Módulo: Immediate Generator
//
// Descripción:
// Genera y extiende a 32 bits el valor inmediato contenido en
// una instrucción RISC-V. En esta etapa del proyecto se deben
// implementar los formatos de inmediato indicados en la
// especificación del Capítulo 1.
//
// Autor / Developer:
// Nombre: Alberto Arce Estrada
// Fecha de primera versión: 20/10/2026
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor              | Descripción
// ------------------------------------------------------------
// 20/10/26  | Alberto Arce Estrada  | Primera versión: Se completa el modulo imm_gen, tanto para instrucciones I-type como s-type 
// 02/12/ 26 | Alberto Arce Estrada  | actualizacion etapa 3
// ____/____/  | _________________  | ________________________
//
// ============================================================

// ============================================================
// ENTRADAS
// ------------------------------------------------------------
// Instr        : Instrucción RISC-V de 32 bits.
// ImmSrc       : Selecciona el formato del inmediato.
//
// SALIDAS
// ------------------------------------------------------------
// ImmExt       : Inmediato extendido a 32 bits.
// ============================================================
`timescale 1ns/1ps


module imm_gen (
    input  logic [31:0] Instr,
    input  logic [1:0]  ImmSrc,
    output logic [31:0] ImmExt
);

    // Se selecciona el formato del inmediato según ImmSrc.
    always @(*) begin
        case (ImmSrc)

            // Tipo I: toma los bits del inmediato y extiende el signo.
            2'b00:
                ImmExt = {{20{Instr[31]}}, Instr[31:20]};

        
            // Tipo S: une las dos partes del inmediato.
            2'b01:
                ImmExt = {{20{Instr[31]}},
                          Instr[31:25], Instr[11:7]};

            // Tipo B: reconstruye el desplazamiento de las bifurcaciones.
            // El último bit es cero porque no viene en la instrucción.
            2'b10:
                ImmExt = {{19{Instr[31]}},
                          Instr[31], Instr[7],
                          Instr[30:25], Instr[11:8], 1'b0};

            // Tipo J: reconstruye el desplazamiento utilizado por jal.
            // También agrega el cero final y extiende el signo.
            2'b11:
                ImmExt = {{11{Instr[31]}},
                          Instr[31], Instr[19:12],
                          Instr[20], Instr[30:21], 1'b0};

            // Si la selección no corresponde a un formato válido,
            // se asigna cero a la salida.
            default:
                ImmExt = 32'b0;

        endcase
    end

endmodule