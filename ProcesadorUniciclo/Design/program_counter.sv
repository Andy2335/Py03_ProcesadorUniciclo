`timescale 1ns/1ps
 //============================================================
 // Proyecto: Procesador RISC-V Uniciclo
 // Curso: Diseño de Sistemas Digitales
 // Grupo: 03
 //
 // Módulo: Program Counter (PC)
 //
 // Descripción:
 // Almacena la dirección de la instrucción actual del
 // procesador. En cada flanco positivo del reloj,
 // actualiza el PC seleccionando entre PC + 4 para la
 // ejecución secuencial o PC + ImmExt para saltos y
 // bifurcaciones.
 //
 // Incluye una señal de RESET sincrónica activa en alto
 // que inicializa el PC en 0x00000000.
 //
 // Además, incorpora una verificación de alineación que
 // permite detectar direcciones que no sean múltiplos de
 // 4 bytes. Cuando se detecta una dirección no alineada,
 // se activa ErrorAlineacion y el PC conserva su valor.
 //
 // Autor / Developer:
 // Nombre: María Fernanda Morales Calderón
 // Fecha de primera versión: 09/11/2026
 //
 // Historial de modificaciones:
 //===============================================================================
 // Fecha      | Autor                    | Descripción
 //===============================================================================
 // 09/11/2026 | María Fernanda Morales   | Implementación inicial del PC
 // 23/11/2026 | María Fernanda Morales   | Incorporación de PCSrc,
 //            |                          | PCTarget, PCNext y PCPlus4
 // 23/11/2026 | María Fernanda Morales   | Detección de direcciones no
 //            |                          | alineadas mediante ErrorAlineacion
 // 25/11/26   | Andrés Obregón López     | Revisión Código, comentarios,lista mejoras
 //===============================================================================

//Se define un módulo "program_couter"con las siguientes señales:
 module program_counter (
     input  logic        CLK,	//Recibe señal general de clock del sistema
     input  logic        RESET,	//Recibe señal de reseteo de inicio de programa
     input  logic        PCSrc,	 
 	 input  logic [31:0] ImmExt, 
     output logic [31:0] PC,	//Manda señal del dato del contador de programa actual
     output logic [31:0] PCPlus4,
     output logic        ErrorAlineacion
 );

     logic [31:0] PCTarget;
     logic [31:0] PCNext;

     // Cálculo de la siguiente dirección secuencial.
     assign PCPlus4 = PC + 32'd4;

     // Cálculo de la dirección de salto o bifurcación.
     assign PCTarget = PC + ImmExt;

     // Selección de la siguiente dirección del PC.
     // PCSrc = 0: PC + 4
     // PCSrc = 1: PC + ImmExt
     always_comb begin
         if (PCSrc)
             PCNext = PCTarget;
         else
             PCNext = PCPlus4;
     end

     // Verificación de alineación de la dirección.
     // Una dirección está alineada cuando sus
     // dos bits menos significativos son 00.
     always_comb begin
         if (PCNext[1:0] == 2'b00)
             ErrorAlineacion = 1'b0;
         else
             ErrorAlineacion = 1'b1;
     end

     // Actualización del PC en el flanco positivo del reloj.
     // RESET sincrónico activo en alto.
     // Si la dirección no está alineada, el PC no cambia.
     always_ff @(posedge CLK) begin
         if (RESET)
             PC <= 32'h00000000;
         else if (ErrorAlineacion == 1'b0)
             PC <= PCNext;
     end

 endmodule
