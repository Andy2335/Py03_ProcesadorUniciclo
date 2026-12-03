//============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales
// Grupo: 03
//
// Modulo: Testbench Branch_Compare.sv
//
// Descripcion:
//
// Autor / Developer:
// Nombre: Alberto Arce Estrada
// Fecha de primera version: 23/11/2026
//
// Historial de modificaciones:
//===============================================================================
// Fecha      | Autor                    | Descripcion
//===============================================================================
// 28/11/2026 | Alberto Arce Estrada     | Primera versión módulo
//            |                          | 
// 01/11/2026 | Andrés Obregón López     | Revisión y comentarios.
//===============================================================================

`timescale 1ns/1ps


module branch_compare (
    input  logic [31:0] A,
    input  logic [31:0] B,

    output logic Equal,
    output logic LessUnsigned,
    output logic GreaterEqualUnsigned
);

    assign Equal                = (A == B);
    assign LessUnsigned         = ($unsigned(A) <  $unsigned(B));
    assign GreaterEqualUnsigned = ($unsigned(A) >= $unsigned(B));

endmodule