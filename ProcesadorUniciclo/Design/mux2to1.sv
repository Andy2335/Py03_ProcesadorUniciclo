// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales
// Grupo: QBITS506
//
// Modulo: Multiplexor 2 a 1
//
// Descripcion:
// Implementa un multiplexor 2 a 1 parametrizable, con un
// ancho predeterminado de 32 bits, que permite seleccionar
// una de dos entradas de datos mediante una señal de control.
//
// Autor / Developer:
// Nombre: Maria Fernanda Morales Calderon
// Rol: Lider del equipo / Desarrolladora del MUX
// Fecha de primera version: 15/10/2026
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor              | Descripcion
// ------------------------------------------------------------
// 15/10/2026  | Maria Fernanda     | Primera version basada
//             |                    | en el MUX 4 a 1 de la
//             |                    | presentacion del curso.
// 15/10/2026  | Maria Fernanda     | Adaptacion a MUX 2 a 1
//             |                    | parametrizable.
// 21/10/2026  | Maria Fernanda     | Correccion de nombres
//             |                    | segun la plantilla.
// 22/10/2026  | Maria Fernanda     | Revision final del modulo.
// ============================================================

// ============================================================
// PARAMETROS
// ------------------------------------------------------------
// WIDTH        : Ancho de las entradas y la salida.
//                Valor predeterminado de 32 bits.
//
// ENTRADAS
// ------------------------------------------------------------
// A            : Primera entrada de datos de WIDTH bits.
// B            : Segunda entrada de datos de WIDTH bits.
// Select       : Señal de seleccion de 1 bit.
//
// SALIDAS
// ------------------------------------------------------------
// Y            : Salida de WIDTH bits que contiene
//                el valor de la entrada seleccionada.
// ============================================================

`timescale 1ns/1ps

module mux2to1 #(
    parameter WIDTH = 32
)(
    input logic [WIDTH-1:0] A,
    input logic [WIDTH-1:0] B,
    input logic Select,
  output logic [WIDTH-1:0] Y
);

    always_comb begin
        case (Select)
            1'b0: Y = A;
            1'b1: Y = B;
            default: Y = '0;
        endcase
    end

endmodule