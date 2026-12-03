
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
// 28/11/2026 | Alberto Arce Estrada     | Primera version del testbench
//            |                          | 
// 01/11/2026 | Andrés Obregón López     | Revisión y comentarios.
// 03/12/2026 | Alberto Arce Estrada     | Correcciones y comentarios.
//===============================================================================





`timescale 1ns/1ps

module branch_compare_tb;

    logic [31:0] A;
    logic [31:0] B;

    logic Equal;
    logic LessUnsigned;
    logic GreaterEqualUnsigned;

    integer pruebas = 0;

    branch_compare dut (
        .A                    (A),
        .B                    (B),
        .Equal                (Equal),
        .LessUnsigned         (LessUnsigned),
        .GreaterEqualUnsigned (GreaterEqualUnsigned)
    );

    task automatic comprobar (
        input string       nombre,
        input logic [31:0] valor_a,
        input logic [31:0] valor_b,
        input logic        esperado_equal,
        input logic        esperado_less,
        input logic        esperado_greater_equal
    );
        begin
            A = valor_a;
            B = valor_b;

            #1;

            if ({Equal, LessUnsigned, GreaterEqualUnsigned}
                !==
                {esperado_equal, esperado_less,
                 esperado_greater_equal}) begin

                $fatal(1,
                    "%s FAIL: A=%h B=%h esperado=%b%b%b obtenido=%b%b%b",
                    nombre, A, B,
                    esperado_equal,
                    esperado_less,
                    esperado_greater_equal,
                    Equal,
                    LessUnsigned,
                    GreaterEqualUnsigned
                );
            end
            else begin
                pruebas = pruebas + 1;

                $display(
                    "%s PASS: A=%h B=%h EQ=%b LTU=%b GEU=%b",
                    nombre, A, B,
                    Equal, LessUnsigned, GreaterEqualUnsigned
                );
            end
        end
    endtask

    initial begin

   

        comprobar("Menor",
                  32'd5, 32'd10,
                  1'b0, 1'b1, 1'b0);

        comprobar("Mayor",
                  32'd10, 32'd5,
                  1'b0, 1'b0, 1'b1);

        comprobar("Iguales",
                  32'd25, 32'd25,
                  1'b1, 1'b0, 1'b1);

        comprobar("Ambos cero",
                  32'd0, 32'd0,
                  1'b1, 1'b0, 1'b1);

        comprobar("Maximo frente a uno",
                  32'hFFFFFFFF, 32'd1,
                  1'b0, 1'b0, 1'b1);

        comprobar("Uno frente a maximo",
                  32'd1, 32'hFFFFFFFF,
                  1'b0, 1'b1, 1'b0);

        comprobar("Bit alto en A",
                  32'h80000000, 32'h7FFFFFFF,
                  1'b0, 1'b0, 1'b1);

        comprobar("Bit alto en B",
                  32'h7FFFFFFF, 32'h80000000,
                  1'b0, 1'b1, 1'b0);

        comprobar("Maximos iguales",
                  32'hFFFFFFFF, 32'hFFFFFFFF,
                  1'b1, 1'b0, 1'b1);

        comprobar("Ambos con bit alto",
                  32'h80000000, 32'hFFFFFFFF,
                  1'b0, 1'b1, 1'b0);

        $display("RESULTADO: %0d/10 pruebas aprobadas.", pruebas);
        $finish;

    end

endmodule
