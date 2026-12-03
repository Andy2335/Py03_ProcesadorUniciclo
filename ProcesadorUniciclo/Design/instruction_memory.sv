`timescale 1ns/1ps
// ============================================================
 // Proyecto: Procesador RISC-V Uniciclo
 // Curso: Diseno de Sistemas Digitales
 // Grupo: G03
 //
 // Modulo: Instruction Memory
 //
 // Descripcion:
 // Memoria de instrucciones de 32 bits con capacidad de
 // 256 palabras. Recibe la direccion del Program Counter
 // y entrega la instruccion correspondiente mediante
 // lectura combinacional.
 //
 // Permite acceder a las instrucciones ubicadas en las
 // direcciones generadas por saltos y bifurcaciones.
 // Las instrucciones de prueba se cargan desde el testbench.
 //
 // Autor / Developer:
 // Nombre: Maria Fernanda Morales Calderon
 // Fecha de primera version: 23/11/2026
 //
 // Historial de modificaciones:
 // ========================================================================================
 // Fecha       | Autor                    | Descripcion
 // ========================================================================================
 // 23/11/2026  | Maria Fernanda Morales   | Implementacion de memoria
 //             |                          | para el Capitulo 3.
 // ========================================================================================
 // Lista de mejoras del modulo:
 // - Verificar lectura de instrucciones mediante testbench.
 // - Comprobar integracion con el Program Counter.
 // ========================================================================================

 module instruction_memory (
     input  logic [31:0] PC,
     output logic [31:0] Instr
 );

     // Memoria de 256 instrucciones de 32 bits
     logic [31:0] memoria [0:255];

     integer i;

     // Inicializacion de memoria
     initial begin
         for (i = 0; i < 256; i = i + 1)
             memoria[i] = 32'h00000000;
     end

     // Lectura combinacional de instrucciones
     always_comb begin
         if (PC[31:2] < 256)
             Instr = memoria[PC[31:2]];
         else
             Instr = 32'h00000000;
     end

 endmodule //===============================================================================
