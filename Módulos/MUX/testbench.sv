`timescale 1ns/1ps

// ============================================================
// Proyecto: Procesador RISC-V Uniciclo de 32 bits
// Curso: Diseño de Sistemas Digitales EL-3310
// Grupo: QBits 506 (Grupo 03)
// Etapa: Capítulo 3 - Nuestro Procesador
//
// Testbench: Multiplexor 3 a 1 - ResultSrc
//
// Descripción:
// Verifica el funcionamiento del multiplexor de resultados
// mediante la selección de las tres fuentes de escritura:
//
// - ALUResult.
// - ReadData.
// - PCPlus4.
//
// Incluye pruebas adicionales de valores extremos,
// selección reservada y comportamiento combinacional.
//
// Autor / Verification Engineer:
// Nombre: __________________________
// Fecha de primera versión: 02/12/2026
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor           | Descripción
// ------------------------------------------------------------
// 02/12/2026  | Andrés ObregónL | Implementación del testbench
//             |                 | y comprobaciones PASS/FAIL.
//
// ============================================================

module mux3to1_tb;

    // ========================================================
    // SEÑALES DEL TESTBENCH
    // ========================================================

    logic [31:0] A;
    logic [31:0] B;
    logic [31:0] C;
    logic [1:0]  Select;

    logic [31:0] Y;

    // Contadores de pruebas
    integer pruebas = 0;
    integer errores = 0;


    // ========================================================
    // INSTANCIA DEL MÓDULO
    // ========================================================

    mux3to1 #(
        .WIDTH(32)
    ) dut (

        .A      (A),
        .B      (B),
        .C      (C),
        .Select (Select),
        .Y      (Y)

    );


    // ========================================================
    // TAREA DE VERIFICACIÓN
    // ========================================================

    task automatic verificar(

        input string       nombre,
        input logic [31:0] esperado

    );

        begin

            // Esperar la estabilización de la salida
            #1;

            pruebas++;

            $display("\nTEST %0d - %s", pruebas, nombre);

            $display("Select = %b", Select);
            $display("A = %h", A);
            $display("B = %h", B);
            $display("C = %h", C);

            if (Y === esperado) begin

                $display("PASS | Resultado = %h", Y);

            end

            else begin

                errores++;

                $display(
                    "FAIL | Esperado = %h | Obtenido = %h",
                    esperado, Y
                );

            end

        end

    endtask


    // ========================================================
    // IMPLEMENTACIÓN DE LAS PRUEBAS
    // ========================================================

    initial begin

        $dumpfile("mux3to1.vcd");
        $dumpvars(0, mux3to1_tb);


        // Inicialización de entradas

        A = 32'h12345678;
        B = 32'hABCDEF00;
        C = 32'h0000002C;


        // ====================================================
        // TEST 1 - Selección ALUResult
        // ====================================================

        Select = 2'b00;

        verificar("Seleccion ALUResult", 32'h12345678);


        // ====================================================
        // TEST 2 - Selección ReadData
        // ====================================================

        Select = 2'b01;

        verificar("Seleccion ReadData", 32'hABCDEF00);


        // ====================================================
        // TEST 3 - Selección PCPlus4
        // ====================================================
        // Simula la selección de la dirección de retorno
        // durante la ejecución de JAL.
        //
        // PC = 40
        // PC + 4 = 44 = 0x0000002C

        Select = 2'b10;

        verificar("Seleccion PCPlus4 - JAL", 32'd44);


        // ====================================================
        // TEST 4 - Selección reservada
        // ====================================================

        Select = 2'b11;

        verificar("Seleccion reservada", 32'd0);


        // ====================================================
        // TEST 5 - Selección de todos los bits en cero
        // ====================================================

        A = 32'h00000000;
        B = 32'hFFFFFFFF;
        C = 32'hAAAAAAAA;

        Select = 2'b00;

        verificar("Patron de ceros", 32'h00000000);


        // ====================================================
        // TEST 6 - Selección de todos los bits en uno
        // ====================================================

        Select = 2'b01;

        verificar("Patron de unos", 32'hFFFFFFFF);


        // ====================================================
        // TEST 7 - Selección de patrón alternado
        // ====================================================

        Select = 2'b10;

        verificar("Patron alternado", 32'hAAAAAAAA);


        // ====================================================
        // TEST 8 - Comportamiento combinacional
        // ====================================================
        // Se modifica la entrada seleccionada sin cambiar
        // Select. La salida debe actualizarse directamente.

        C = 32'h00000080;

        verificar("Actualizacion combinacional", 32'h00000080);


        // ====================================================
        // TEST 9 - Independencia de entradas
        // ====================================================
        // Se modifican las entradas no seleccionadas.
        // La salida debe conservar el valor de C.

        A = 32'h11111111;
        B = 32'h22222222;

        verificar("Independencia de entradas", 32'h00000080);


        // ====================================================
        // TEST 10 - Selector indeterminado
        // ====================================================

        Select = 2'bxx;

        verificar("Selector indeterminado", 32'd0);


        // ====================================================
        // TEST 11 - Selector en alta impedancia
        // ====================================================

        Select = 2'bzz;

        verificar("Selector en alta impedancia", 32'd0);


        // ====================================================
        // RESULTADOS FINALES
        // ====================================================

        $display("\n======================================");
        $display("RESULTADOS - MUX 3:1");
        $display("======================================");

        $display("PRUEBAS EJECUTADAS: %0d", pruebas);
        $display("PRUEBAS APROBADAS : %0d", pruebas - errores);
        $display("PRUEBAS FALLIDAS  : %0d", errores);

        $display("======================================");

        if (errores == 0)

            $display("RESULTADO FINAL: PASS");

        else

            $fatal(1, "RESULTADO FINAL: FAIL");

        $finish;

    end

endmodule

// ============================================================
//                     FIN DEL TESTBENCH
// ============================================================
