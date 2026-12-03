`timescale 1ns/1ps

// ============================================================
// Proyecto: Procesador RISC-V Uniciclo de 32 bits
// Curso: Diseño de Sistemas Digitales EL-3310
// Grupo: QBits 506 (Grupo 03)
// Etapa: Capítulo 3 - Nuestro Procesador
//
// Módulo: Multiplexor 3 a 1 - ResultSrc
//
// Descripción:
// Multiplexor parametrizable que selecciona una de tres
// fuentes de datos para la escritura en el banco de registros.
//
// Permite seleccionar entre el resultado de la ALU,
// el dato leído de memoria y la dirección de retorno PC + 4,
// necesaria para la instrucción JAL.
//
// Autor / Developer:
// Nombre: __________________________
// Fecha de primera versión: 02/12/2026
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor           | Descripción
// ------------------------------------------------------------
// 02/12/2026  | Andrés Obregón L | Adaptación del MUX 2:1
//             |                  | a un MUX 3:1 para ResultSrc.
//
// ============================================================

// ============================================================
// PARÁMETROS
// ------------------------------------------------------------
// WIDTH  : Ancho de las entradas y la salida.
//          Valor predeterminado de 32 bits.
//
// ENTRADAS
// ------------------------------------------------------------
// A      : Resultado de la ALU (ALUResult).
// B      : Dato leído de la memoria (ReadData).
// C      : Dirección de retorno (PCPlus4).
// Select : Señal de selección de 2 bits (ResultSrc).
//
// SALIDAS
// ------------------------------------------------------------
// Y      : Dato seleccionado para escribir en el registro rd.
//
// TABLA DE SELECCIÓN
// ------------------------------------------------------------
// 00 : ALUResult
// 01 : ReadData
// 10 : PCPlus4
// 11 : Reservado, devuelve cero.
// ============================================================

module mux3to1 #(
    parameter int WIDTH = 32
)(
    input  logic [WIDTH-1:0] A,
    input  logic [WIDTH-1:0] B,
    input  logic [WIDTH-1:0] C,
    input  logic [1:0]       Select,

    output logic [WIDTH-1:0] Y
);

    // ========================================================
    // IMPLEMENTACIÓN DEL MÓDULO
    // ========================================================

    always_comb begin

        case (Select)

            2'b00: Y = A; // Resultado de la ALU

            2'b01: Y = B; // Dato de memoria

            2'b10: Y = C; // PC + 4 para JAL

            default: Y = '0; // Selección no soportada

        endcase

    end

endmodule

// ============================================================
//                      FIN DEL MÓDULO
// ============================================================