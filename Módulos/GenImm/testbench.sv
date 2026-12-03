// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales
// Grupo: QBits 506 (Grupo 03)
//
// Testbench: Immediate Generator
//
// Descripción:
// Verifica la generación y extensión de signo de los
// inmediatos de los formatos I, S, B y J.
//
// Autor / Verification Engineer:
// Nombre: Alberto Arce Estrada
// Fecha de primera versión: 20/10/2026
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha      | Autor                | Descripción
// ------------------------------------------------------------
// 20/10/2026 | Alberto Arce Estrada | Diez pruebas para I y S.
// 28/11/2026 | Alberto Arce Estrada | Ampliación a 22 pruebas
//            |                      | 
//
// PRUEBAS
// ------------------------------------------------------------
// Formato I: 5 pruebas.
// Formato S: 5 pruebas.
// Formato B: 6 pruebas.
// Formato J: 6 pruebas.
//
// Comprueba cero, positivos, negativos y límites.
// En B y J también comprueba desplazamientos de dos bytes.
//
// PROCEDIMIENTO
// ------------------------------------------------------------
// Aplica Instr e ImmSrc, espera 1 ns y compara ImmExt con
// el valor esperado. Ante una diferencia, $fatal detiene
// la simulación. Si todas las pruebas pasan, informa
// 22/22 pruebas aprobadas y finaliza mediante $finish.
// ============================================================

`timescale 1ns/1ps


module imm_gen_tb;

    // Señales que se utilizan para probar el generador de inmediatos.
    logic [31:0] Instr;
    logic [1:0]  ImmSrc;
    logic [31:0] ImmExt;

    // Lleva el conteo de las pruebas que se completan correctamente.
    integer pruebas = 0;

    // Se conecta el módulo que se desea verificar.
    imm_gen dut (
        .Instr  (Instr),
        .ImmSrc (ImmSrc),
        .ImmExt (ImmExt)
    );

    // Esta tarea permite realizar varias pruebas sin repetir el mismo procedimiento para cada instrucción.
    task automatic comprobar (
        input string        nombre,
        input logic [31:0]  instruccion,
        input logic [1:0]   formato,
        input logic [31:0]  esperado
    );
        begin
            // Se asigna la instrucción y el formato que se va a probar.
            Instr  = instruccion;
            ImmSrc = formato;

            // Se esperan 10 ns para que el inmediato se estabilice antes de verificar el resultado de la prueba.
			#10;


            // Se compara el inmediato obtenido con el valor esperado.
            if (ImmExt !== esperado) begin
                // Si los valores no coinciden, se reporta el error y se detiene la simulación.
                $fatal(1,
                    "%s FAIL: esperado=%0d, obtenido=%0d",
                    nombre, $signed(esperado), $signed(ImmExt));
            end
            else begin
                // Si la prueba es correcta, se aumenta el contador y se muestra el inmediato.
                pruebas = pruebas + 1;
                $display("%s PASS: inmediato=%0d",
                         nombre, $signed(ImmExt));
            end
        end
    endtask

    initial begin

        // Pruebas del tipo I.
        // Se revisan valores positivos, negativos, cero y los límites del inmediato de 12 bits.
        comprobar("I positivo", 32'h00530293, 2'b00, 32'd5);
        comprobar("I negativo", 32'hFFC30293, 2'b00, -32'd4);
        comprobar("I cero",     32'h00030293, 2'b00, 32'd0);
        comprobar("I maximo",   32'h7FF30293, 2'b00, 32'd2047);
        comprobar("I minimo",   32'h80030293, 2'b00, -32'd2048);

        // Pruebas del tipo S.
        // Se verifica que las dos partes del inmediato se unan y que se respete la extensión de signo.
        comprobar("S positivo", 32'h02532423, 2'b01, 32'd40);
        comprobar("S negativo", 32'hFE532E23, 2'b01, -32'd4);
        comprobar("S cero",     32'h00532023, 2'b01, 32'd0);
        comprobar("S maximo",   32'h7E532FA3, 2'b01, 32'd2047);
        comprobar("S minimo",   32'h80532023, 2'b01, -32'd2048);

        // Pruebas del tipo B.
        // Se comprueban los desplazamientos utilizados por las bifurcaciones, incluyendo valores negativos y el bit menos significativo que siempre debe ser cero.
        comprobar("B positivo", 32'h00000663, 2'b10, 32'd12);
        comprobar("B negativo", 32'hFE000CE3, 2'b10, -32'd8);
        comprobar("B cero",     32'h00000063, 2'b10, 32'd0);
        comprobar("B maximo",   32'h7E000FE3, 2'b10, 32'd4094);
        comprobar("B minimo",   32'h80000063, 2'b10, -32'd4096);
        comprobar("B paso 2",   32'h00000163, 2'b10, 32'd2);

        // Pruebas del tipo J.
        // Se verifica la reconstrucción del inmediato utilizado por jal, tanto para saltos positivos como negativos.
        // También se incluyen sus límites y un desplazamiento de 2.
        comprobar("J positivo", 32'h00C000EF, 2'b11, 32'd12);
        comprobar("J negativo", 32'hFF9FF0EF, 2'b11, -32'd8);
        comprobar("J cero",     32'h000000EF, 2'b11, 32'd0);
        comprobar("J maximo",   32'h7FFFF0EF, 2'b11, 32'd1048574);
        comprobar("J minimo",   32'h800000EF, 2'b11, -32'd1048576);
        comprobar("J paso 2",   32'h002000EF, 2'b11, 32'd2);

        // Se muestra la cantidad total de pruebas aprobadas y se finaliza la simulación.
        $display("RESULTADO: %0d/22 pruebas aprobadas.", pruebas);
        $finish;
    end

endmodule
