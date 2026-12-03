
`timescale 1ns/1ps

//============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales
// Grupo: 03
//
// Modulo: Testbench Program Counter (PC)
//
// Descripcion:
// Verifica el funcionamiento del Program Counter mediante
// pruebas de reset, incremento secuencial, saltos positivos
// y negativos, seleccion de PCSrc y actualizacion del PC
// en el flanco positivo del reloj.
//
// Para el Capitulo 3 se incorporan pruebas de deteccion
// de direcciones no alineadas y conservacion del PC.
//
// Autor / Developer:
// Nombre: Maria Fernanda Morales Calderon
// Fecha de primera version: 23/11/2026
//
// Historial de modificaciones:
//===============================================================================
// Fecha      | Autor                    | Descripcion
//===============================================================================
// 23/11/2026 | Maria Fernanda Morales   | Primera version del testbench
// 23/11/2026 | Maria Fernanda Morales   | Pruebas de direcciones
//            |                          | no alineadas
//===============================================================================

module program_counter_tb;

    // Entradas
    logic CLK;
    logic RESET;
    logic PCSrc;
    logic [31:0] ImmExt;

    // Salidas
    logic [31:0] PC;
    logic [31:0] PCPlus4;
    logic ErrorAlineacion;

    // Contadores de pruebas
    integer pruebas = 0;
    integer errores = 0;

    // Instancia del Program Counter
    program_counter dut (
        .CLK(CLK),
        .RESET(RESET),
        .PCSrc(PCSrc),
        .ImmExt(ImmExt),
        .PC(PC),
        .PCPlus4(PCPlus4),
        .ErrorAlineacion(ErrorAlineacion)
    );

    // Generacion del reloj
    initial CLK = 0;
    always #5 CLK = ~CLK;

    // Pruebas
    initial begin

        RESET = 1;
        PCSrc = 0;
        ImmExt = 32'd0;

        // Prueba 1: Reset inicial
        @(posedge CLK);
        #1;

        pruebas = pruebas + 1;
 
        if (PC === 32'h00000000 && PCPlus4 === 32'h00000004 &&
            ErrorAlineacion === 1'b0)
            $display("PASS - Prueba 1: Reset inicial");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 1: Reset inicial");
        end

        // Prueba 2: Incremento PC + 4
        @(negedge CLK);
        RESET = 0;

        @(posedge CLK);
        #1;

        pruebas = pruebas + 1;

        if (PC === 32'h00000004 && PCPlus4 === 32'h00000008 &&
            ErrorAlineacion === 1'b0)
            $display("PASS - Prueba 2: Incremento PC + 4");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 2: Incremento PC + 4");
        end

        // Prueba 3: Segundo incremento
        @(posedge CLK);
        #1;

        pruebas = pruebas + 1;

        if (PC === 32'h00000008 && PCPlus4 === 32'h0000000C &&
            ErrorAlineacion === 1'b0)
            $display("PASS - Prueba 3: Segundo incremento");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 3: Segundo incremento");
        end

        // Prueba 4: Salto positivo
        @(negedge CLK);
        PCSrc = 1;
        ImmExt = 32'd16;

        @(posedge CLK);
        #1;

        pruebas = pruebas + 1;

        if (PC === 32'h00000018 && PCPlus4 === 32'h0000001C &&
            ErrorAlineacion === 1'b0)
            $display("PASS - Prueba 4: Salto positivo");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 4: Salto positivo");
        end

        // Prueba 5: Salto negativo
        @(negedge CLK);
        ImmExt = -32'sd8;

        @(posedge CLK);
        #1;

        pruebas = pruebas + 1;

        if (PC === 32'h00000010 && PCPlus4 === 32'h00000014 &&
            ErrorAlineacion === 1'b0)
            $display("PASS - Prueba 5: Salto negativo");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 5: Salto negativo");
        end

        // Prueba 6: PCSrc desactivado
        @(negedge CLK);
        PCSrc = 0;
        ImmExt = 32'd100;

        @(posedge CLK);
        #1;

        pruebas = pruebas + 1;

        if (PC === 32'h00000014 &&
            PCPlus4 === 32'h00000018 &&
            ErrorAlineacion === 1'b0)
            $display("PASS - Prueba 6: PCSrc desactivado");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 6: PCSrc desactivado");
        end

        // Prueba 7: Reset posterior
        @(negedge CLK);
        RESET = 1;
        PCSrc = 1;
        ImmExt = 32'd32;

        @(posedge CLK);
        #1;

        pruebas = pruebas + 1;

        if (PC === 32'h00000000 && PCPlus4 === 32'h00000004 &&
            ErrorAlineacion === 1'b0)
            $display("PASS - Prueba 7: Reset posterior");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 7: Reset posterior");
        end

        // Prueba 8: Sin actualizacion en flanco negativo
        @(negedge CLK);
        RESET = 0;
        PCSrc = 0;
        #1;

        pruebas = pruebas + 1;

        if (PC === 32'h00000000 && PCPlus4 === 32'h00000004 &&
            ErrorAlineacion === 1'b0)
            $display("PASS - Prueba 8: Flanco negativo");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 8: Flanco negativo");
        end

        // Prueba 9: Incremento despues del reset
        @(posedge CLK);
        #1;

        pruebas = pruebas + 1;

        if (PC === 32'h00000004 && PCPlus4 === 32'h00000008 &&
            ErrorAlineacion === 1'b0)
            $display("PASS - Prueba 9: Incremento despues de reset");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 9: Incremento despues de reset");
        end

        // Prueba 10: Detectar direccion no alineada
        // PC = 4, ImmExt = 6, destino = 10
        @(negedge CLK);
        PCSrc = 1;
        ImmExt = 32'd6;
        #1;

        pruebas = pruebas + 1;

        if (ErrorAlineacion === 1'b1)
            $display("PASS - Prueba 10: Deteccion no alineada");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 10: Deteccion no alineada");
        end

        // Prueba 11: Conservar PC ante error
        @(posedge CLK);
        #1;

        pruebas = pruebas + 1;

        if (PC === 32'h00000004 && PCPlus4 === 32'h00000008 &&
            ErrorAlineacion === 1'b1)
            $display("PASS - Prueba 11: PC conserva valor");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 11: PC conserva valor");
        end

        // Prueba 12: Recuperacion con direccion alineada
        @(negedge CLK);
        ImmExt = 32'd8;

        @(posedge CLK);
        #1;

        pruebas = pruebas + 1;

        if (PC === 32'h0000000C && PCPlus4 === 32'h00000010 &&
            ErrorAlineacion === 1'b0)
            $display("PASS - Prueba 12: Recuperacion alineada");
        else begin
            errores = errores + 1;
            $display("FAIL - Prueba 12: Recuperacion alineada");
        end

    end

endmodule
