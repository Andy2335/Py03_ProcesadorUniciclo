
// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales
// Grupo: QBITS506
//
// Modulo: Processor
//
// Descripcion:
// Modulo principal que integra los componentes del
// procesador uniciclo, incluyendo el Program Counter,
// memoria de instrucciones, unidad de control, banco de
// registros, generador de inmediatos, ALU, comparador,
// multiplexores y memoria de datos.
//
// Instrucciones soportadas:
// ADD, SUB, AND, OR, ADDI, LW, SW,
// BEQ, BLTU, BGEU y JAL.
//
// Autor / Developer:
// Nombre: Nathalie Brown Gamboa
// Rol: Desarrolladora de la integracion del procesador
// Fecha de primera version: 10/11/2026
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor              | Descripcion
// ------------------------------------------------------------
// 10/11/2026  | Nathalie Brown     | Creacion de la estructura
//             |                    | inicial del modulo.
// 11/11/2026  | Nathalie Brown     | Definicion de interfaces
//             |                    | y señales de integracion.
// 02/12/2026  | Nathalie Brown     | Integracion de los modulos
//             |                    | actualizados del Capitulo 3.
//             |                    | Incorporacion del comparador,
//             |                    | saltos, bifurcaciones y
//             |                    | multiplexor ResultSrc 3 a 1.
//
// ============================================================

`timescale 1ns/1ps

// INCLUSION DE LOS MODULOS DEL PROCESADOR

`include "program_counter.sv"
`include "instruction_memory.sv"
`include "main_decoder.sv"
`include "alu_decoder.sv"
`include "control_unit.sv"
`include "register_file.sv"
`include "imm_gen.sv"
`include "mux2to1.sv"
`include "mux3to1.sv"
`include "alu.sv"
`include "branch_compare.sv"
`include "data_memory.sv"


// MODULO PRINCIPAL

module processor (
    input logic clk,
    input logic reset
);


// SEÑALES INTERNAS

    // Program Counter e instruccion
    logic [31:0] PC;
    logic [31:0] Instruction;
    logic [31:0] PCPlus4;
    logic        ErrorAlineacion;

    // Señales de control
    logic       RegWrite;
    logic       ALUSrc;
    logic [1:0] ResultSrc;
    logic [1:0] ImmSrc;
    logic [3:0] ALUControl;
    logic       MemWrite;
    logic       PCSrc;

    // Banco de registros
    logic [31:0] RD1;
    logic [31:0] RD2;
    logic [31:0] Result;

    // Generador de inmediatos
    logic [31:0] ImmExt;

    // Entrada de la ALU
    logic [31:0] SrcB;

    // Salidas de la ALU
    logic [31:0] ALUResult;
    logic        Zero;

    // Comparador de bifurcaciones
    logic Equal;
    logic LessUnsigned;
    logic GreaterEqualUnsigned;

    // Memoria de datos
    logic [31:0] ReadData;


// ------------------------------------------------------------------

    // PROGRAM COUNTER

    program_counter PC_inst (
        .CLK             (clk),
        .RESET           (reset),
        .PCSrc           (PCSrc),
        .ImmExt          (ImmExt),
        .PC              (PC),
        .PCPlus4         (PCPlus4),
        .ErrorAlineacion (ErrorAlineacion)
    );


    // MEMORIA DE INSTRUCCIONES

    instruction_memory IM_inst (
        .PC    (PC),
        .Instr (Instruction)
    );


    // UNIDAD DE CONTROL

    control_unit CU_inst (
        .op           (Instruction[6:0]),
        .funct3       (Instruction[14:12]),
        .funct7       (Instruction[31:25]),
        .Zero         (Zero),
        .LessUnsigned (LessUnsigned),
        .RegWrite     (RegWrite),
        .ALUSrc       (ALUSrc),
        .ResultSrc    (ResultSrc),
        .ImmSrc       (ImmSrc),
        .ALUControl   (ALUControl),
        .MemWrite     (MemWrite),
        .PCSrc        (PCSrc)
    );


    // BANCO DE REGISTROS

    register_file RF_inst (
        .clk      (clk),
        .A1       (Instruction[19:15]),
        .A2       (Instruction[24:20]),
        .A3       (Instruction[11:7]),
        .WD3      (Result),
        .RegWrite (RegWrite & ~reset),
        .RD1      (RD1),
        .RD2      (RD2)
    );


    // GENERADOR DE INMEDIATOS

    imm_gen IMM_inst (
        .Instr  (Instruction),
        .ImmSrc (ImmSrc),
        .ImmExt (ImmExt)
    );


    // MULTIPLEXOR ALUSrc

    mux2to1 #(
        .WIDTH(32)
    ) MUX_ALUSrc (
        .A      (RD2),
        .B      (ImmExt),
        .Select (ALUSrc),
        .Y      (SrcB)
    );


    // UNIDAD ARITMETICO LOGICA (ALU)

    alu ALU_inst (
        .A          (RD1),
        .B          (SrcB),
        .ALUControl (ALUControl),
        .Result     (ALUResult),
        .Zero       (Zero)
    );


    // COMPARADOR DE BIFURCACIONES

    branch_compare BC_inst (
        .A                    (RD1),
        .B                    (RD2),
        .Equal                (Equal),
        .LessUnsigned         (LessUnsigned),
        .GreaterEqualUnsigned (GreaterEqualUnsigned)
    );


    // MEMORIA DE DATOS

    data_memory #(
        .DEPTH(256)
    ) DM_inst (
        .clk       (clk),
        .MemWrite  (MemWrite & ~reset),
        .Address   (ALUResult),
        .WriteData (RD2),
        .ReadData  (ReadData)
    );


    // MULTIPLEXOR ResultSrc

    mux3to1 #(
        .WIDTH(32)
    ) MUX_ResultSrc (
        .A      (ALUResult),
        .B      (ReadData),
        .C      (PCPlus4),
        .Select (ResultSrc),
        .Y      (Result)
    );

endmodule

