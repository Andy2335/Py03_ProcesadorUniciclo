
`timescale 1ns/1ps

//============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseno de Sistemas Digitales
// Grupo: G03
//
// Modulo: Testbench Instruction Memory
//
// Descripcion:
// Verifica el funcionamiento de la memoria de instrucciones
// mediante un programa RISC-V de los Capitulos 2 y 3.
// Comprueba la lectura combinacional, las direcciones de
// salto y los accesos fuera del rango de memoria.
//
// Autor / Developer:
// Nombre: Maria Fernanda Morales Calderon
// Fecha de primera version: 23/11/2026
//
// Historial de modificaciones:
//===============================================================================
// Fecha      | Autor                    | Descripcion
//===============================================================================
// 23/11/2026 | Maria Fernanda Morales   | Primera version del
//            |                          | testbench.
//================================================================

module instruction_memory_tb;

    // Entrada
    logic [31:0] PC;

    // Salida
    logic [31:0] Instr;

    // Contadores de pruebas
    integer pruebas = 0;
    integer errores = 0;

    // Instancia de la memoria de instrucciones
    instruction_memory memoria_prueba (
        .PC(PC),
        .Instr(Instr)
    );

    initial begin

        PC = 32'd0;

        // Esperar la inicializacion de memoria
        #1;

        // ====================================================
        // Cargar instrucciones de prueba
        // ====================================================

        // Instrucciones del Capitulo 2
        memoria_prueba.memoria[0] = 32'h00500093; // addi x1, x0, 5
        memoria_prueba.memoria[1] = 32'h00500113; // addi x2, x0, 5

        // Instruccion BEQ
        memoria_prueba.memoria[2] = 32'h00208463; // beq x1, x2, 8
        memoria_prueba.memoria[3] = 32'h06300193; // addi x3, x0, 99

        memoria_prueba.memoria[4] = 32'h002081B3; // add x3, x1, x2
        memoria_prueba.memoria[5] = 32'h40118233; // sub x4, x3, x1
        memoria_prueba.memoria[6] = 32'h0041F2B3; // and x5, x3, x4
        memoria_prueba.memoria[7] = 32'h0041E333; // or x6, x3, x4
        memoria_prueba.memoria[8] = 32'h00602023; // sw x6, 0(x0)
        memoria_prueba.memoria[9] = 32'h00002383; // lw x7, 0(x0)

        // Nuevas instrucciones del Capitulo 3
        memoria_prueba.memoria[10] = 32'h0030E463; // bltu x1, x3, 8
        memoria_prueba.memoria[11] = 32'h06300413; // addi x8, x0, 99

        memoria_prueba.memoria[12] = 32'h0011F463; // bgeu x3, x1, 8
        memoria_prueba.memoria[13] = 32'h06300493; // addi x9, x0, 99

        memoria_prueba.memoria[14] = 32'h0080056F; // jal x10, 8
        memoria_prueba.memoria[15] = 32'h06300593; // addi x11, x0, 99

        memoria_prueba.memoria[16] = 32'h00100613; // addi x12, x0, 1

        // Salto negativo
        memoria_prueba.memoria[20] = 32'hFFF70713; // addi x14, x14, -1
        memoria_prueba.memoria[22] = 32'hFF9FF06F; // jal x0, -8

        // ====================================================
        // Prueba 1: Lectura ADDI
        // ====================================================
        PC = 32'd0;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h00500093)
            $display("PASS - Prueba 1: ADDI");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 1: ADDI");
        end

        // Prueba 2: Lectura BEQ
        PC = 32'd8;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h00208463)
            $display("PASS - Prueba 2: BEQ");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 2: BEQ");
        end

        // Prueba 3: Lectura en destino de BEQ
        PC = 32'd16;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h002081B3)
            $display("PASS - Prueba 3: Destino BEQ");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 3: Destino BEQ");
        end

        // Prueba 4: Lectura SUB
        PC = 32'd20;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h40118233)
            $display("PASS - Prueba 4: SUB");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 4: SUB");
        end

        // Prueba 5: Lectura AND
        PC = 32'd24;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h0041F2B3)
            $display("PASS - Prueba 5: AND");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 5: AND");
        end

        // Prueba 6: Lectura OR
        PC = 32'd28;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h0041E333)
            $display("PASS - Prueba 6: OR");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 6: OR");
        end

        // Prueba 7: Lectura SW
        PC = 32'd32;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h00602023)
            $display("PASS - Prueba 7: SW");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 7: SW");
        end

        // Prueba 8: Lectura LW
        PC = 32'd36;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h00002383)
            $display("PASS - Prueba 8: LW");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 8: LW");
        end

        // Prueba 9: Lectura BLTU
        PC = 32'd40;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h0030E463)
            $display("PASS - Prueba 9: BLTU");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 9: BLTU");
        end

        // Prueba 10: Lectura BGEU
        PC = 32'd48;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h0011F463)
            $display("PASS - Prueba 10: BGEU");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 10: BGEU");
        end

        // Prueba 11: Lectura JAL
        PC = 32'd56;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h0080056F)
            $display("PASS - Prueba 11: JAL");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 11: JAL");
        end

        // Prueba 12: Destino de JAL
        PC = 32'd64;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h00100613)
            $display("PASS - Prueba 12: Destino JAL");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 12: Destino JAL");
        end

        // Prueba 13: Lectura JAL negativo
        PC = 32'd88;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'hFF9FF06F)
            $display("PASS - Prueba 13: JAL negativo");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 13: JAL negativo");
        end

        // Prueba 14: Destino de salto negativo
        PC = 32'd80;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'hFFF70713)
            $display("PASS - Prueba 14: Destino negativo");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 14: Destino negativo");
        end

        // Prueba 15: Posicion vacia
        PC = 32'd100;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h00000000)
            $display("PASS - Prueba 15: Posicion vacia");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 15: Posicion vacia");
        end

        // Prueba 16: Direccion fuera de rango
        PC = 32'd1024;
        #10;

        pruebas = pruebas + 1;

        if (Instr === 32'h00000000)
            $display("PASS - Prueba 16: Fuera de rango");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 16: Fuera de rango");
        end

    end

endmodule
