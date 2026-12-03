// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales
// Grupo: QBITS
//
// Módulo: Alu Decoder
//
// Descripción:
// Decodifica las señales ALUOp, funct3 y funct7 para determinar la operación que debe realizar la ALU.
// Soporta las operaciones ADD, SUB, AND, OR y bifurcaciones.
//
// Autor / Developer:
// Nombre: Krisdel Guido Porras
// Fecha de primera versión: 08/11/2026
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor                 | Descripción
// 08/11/2026  | Krisdel Guido Porras  | Primera versión
// 10/11/2026  | Krisdel Guido Porras  | Ajustes ALUop 
// 23/11/2026  | Krisdel Guido Porras  | Incorporacion de selección de resta para bifurcaciones.
//
// ============================================================

// ============================================================
// ENTRADAS
// ------------------------------------------------------------
// ALUOp       : Señal de 2 bits del decodificador principal.
// funct3      : Campo de 3 bits que identifica la operación.
// funct7      : Campo de 7 bits que distingue ADD y SUB.
//
// SALIDAS
// ------------------------------------------------------------
// ALUControl  : Código de 4 bits que selecciona la operación
//               que debe realizar la ALU.
// ============================================================
`timescale 1ns/1ps

// Entradas y salidas del módulo
module alu_decoder (
    input  logic [1:0] ALUOp,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic [3:0] ALUControl
);

    // ========================================================
    // IMPLEMENTACIÓN DEL MÓDULO
    // ========================================================

    always_comb begin // lógica combinacional para determinar la operación de la ALU

        // Valor por defecto
        ALUControl = 4'b0000;

        case (ALUOp) 
        // Operaciones tipo I (ADDI, LW, SW)
            2'b00: begin // si ALUOp es 00, entonces es una operación tipo I
                ALUControl = 4'b0000; // ADD
            end 

        // Operacion BRANCH - RESTA
            2'b01: begin // si ALUOp es 01, entonces es un branch
                ALUControl = 4'b0001; //SUB
            end
        // Operaciones tipo R (ADD, SUB, AND, OR)
            2'b10: begin // si ALUOp es 10, entonces es una operación tipo R
                case (funct3)
                    // ADD y SUB
                    3'b000: begin
                        if (funct7 == 7'b0100000) // si funct7 es 0100000, entonces es SUB
                            ALUControl = 4'b0001; // SUB
                        else // de lo contrario, es ADD
                            ALUControl = 4'b0000; // ADD
                    end

                    // AND
                    3'b111: begin // si funct3 es 111, entonces es AND
                        ALUControl = 4'b0010; // señal de control para AND
                    end

                    // OR
                    3'b110: begin // si funct3 es 110, entonces es OR
                        ALUControl = 4'b0011; // señal de control para OR   
                    end

                    default: begin
                        ALUControl = 4'b0000; // si no es ninguna de las anteriores, se mantiene el valor por defecto (ADD)
                    end
                endcase
            end

            default: begin
                ALUControl = 4'b0000; // si ALUOp no es 00 ni 10, se mantiene el valor por defecto (ADD)
            end
        endcase
    end
endmodule
