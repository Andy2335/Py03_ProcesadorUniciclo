//
// Modulo: Branch_Compare.sv
//
// Descripcion:
// Comparador combinacional de dos operandos de 32 bits.
// Permite evaluar las condiciones de salto de las
// instrucciones BEQ, BLTU y BGEU del procesador RISC-V.
//
// Autor / Developer:
// Nombre: Alberto Arce Estrada
// Fecha de primera version: 23/11/2026
//
// Historial de modificaciones:
//===============================================================================
// Fecha      | Autor                    | Descripcion
//===============================================================================
// 28/11/2026 | Alberto Arce Estrada     | Primera versión módulo.
// 01/12/2026 | Andrés Obregón López     | Revisión y comentarios.
// 03/12/2026 | Alberto Arce Estrada     | Correcciones y comentarios.
//===============================================================================

`timescale 1ns/1ps

module branch_compare (
    input  logic [31:0] A,
    input  logic [31:0] B,

    output logic Equal,
    output logic LessUnsigned,
    output logic GreaterEqualUnsigned
);

    // Comparación de igualdad (BEQ).
    assign Equal = (A == B);

    // Comparación menor que sin signo (BLTU).
    assign LessUnsigned = ($unsigned(A) < $unsigned(B));

    // Comparación mayor o igual sin signo (BGEU).
    assign GreaterEqualUnsigned = ($unsigned(A) >= $unsigned(B));

endmodule