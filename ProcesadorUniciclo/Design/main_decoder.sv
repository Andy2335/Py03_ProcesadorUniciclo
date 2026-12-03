// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales
// Grupo: QBITS
//
// Módulo: Main Decoder
//
// Descripción:
// Decodifica las instrucciones RISC-V mediante los campos opcode, funct3 y funct7.
// Genera las señales de control generales del procesador para las instrucciones 
// ADD, SUB, AND, OR, ADDI, LW, SW, BEQ, BLTU, BGEU y JAL
//
// Autor / Developer:
// Nombre: Krisdel Guido Porras
// Fecha de primera versión: 08/11/2026
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor                 | Descripción
// 08/11/2026  | Krisdel Guido Porras  | Primera versión
// 09/11/2026  | Krisdel Guido Porras  | Validación de funct3,funct7 y manejo de instrucciones no soportadas
// 23/11/2026  | Krisdel Guido Porras  | Incorporacion BEQ, BLTU, BGEU y JAL
//
// ============================================================
// ============================================================
// ENTRADAS
// ------------------------------------------------------------
// op          : Opcode de 7 bits de la instrucción.
// funct3      : Campo de 3 bits que identifica la operación.
// funct7      : Campo de 7 bits que distingue operaciones R.
//
// SALIDAS
// ------------------------------------------------------------
// RegWrite    : Habilita escritura en el banco de registros.
// MemWrite    : Habilita escritura en memoria de datos.
// ALUSrc      : Selecciona el segundo operando de la ALU.
// ResultSrc   : Selecciona la fuente del dato a escribir en rd.
// ImmSrc      : Selecciona el formato del inmediato.
// ALUOp       : Indica el tipo de operación al ALU Decoder.
// BranchEq    : Identifica bifurcación BEQ.
// BranchLTU   : Identifica bifurcación BLTU.
// BranchGEU   : Identifica bifurcación BGEU.
// Jump        : Identifica salto JAL.
// ============================================================
`timescale 1ns/1ps

// Entradas y salidas del módulo
module main_decoder (
    input  logic [6:0] op,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,

    output logic       RegWrite,
    output logic       MemWrite,
    output logic       ALUSrc,
    output logic [1:0] ResultSrc,
    output logic [1:0] ImmSrc,
    output logic [1:0] ALUOp,
    output logic       BranchEq,
    output logic       BranchLTU,
    output logic       BranchGEU,
    output logic       Jump
);

    // ========================================================
    // IMPLEMENTACIÓN DEL MÓDULO
    // ========================================================

    always_comb begin // lógica combinacional para determinar las señales de control

        // Valores por defecto para mantener las señales de control en un estado seguro
        RegWrite  = 1'b0;
        MemWrite  = 1'b0;
        ALUSrc    = 1'b0;
        ResultSrc = 2'b00;
        ImmSrc    = 2'b00;
        ALUOp     = 2'b00;
        BranchEq  = 1'b0;
        BranchLTU = 1'b0;
        BranchGEU = 1'b0;
        Jump      = 1'b0;

        case (op) // Decodificación basada en el opcode

            7'b0110011: begin // R-type instructions

                case (funct3)
                    // ADD y SUB
                    3'b000: begin 
                        if (funct7 == 7'b0000000 || funct7 == 7'b0100000) // ADD o SUB
                        begin
                            RegWrite = 1'b1; // Habilita escritura en el registro de destino
                            ALUOp    = 2'b10; // Indica operación R-type al ALU Decoder
                        end
                    end
                    // AND
                    3'b111: begin 
                        if (funct7 == 7'b0000000) // AND
                        begin
                            RegWrite = 1'b1; // Habilita escritura en el registro de destino
                            ALUOp    = 2'b10; // Indica operación R-type al ALU Decoder
                        end
                    end
                    // OR
                    3'b110: begin
                        if (funct7 == 7'b0000000) // OR
                        begin
                            RegWrite = 1'b1; // Habilita escritura en el registro de destino
                            ALUOp    = 2'b10; // Indica operación R-type al ALU Decoder
                        end
                    end
                    default: begin
                        // Instrucción no soportada
                    end

                endcase
            end

            // ================================================
            // INSTRUCCIÓN TIPO I - ADDI
            // ================================================
            7'b0010011: begin
                if (funct3 == 3'b000) // ADDI
                 begin
                    RegWrite = 1'b1; // Habilita escritura en el registro de destino
                    ALUSrc   = 1'b1; // Indica que el ALU toma el inmediato como entrada
                    ImmSrc   = 2'b00; // Indica que el inmediato es de tipo I
                    ALUOp    = 2'b00; // Indica operación I-type al ALU Decoder
                end
            end

            // ================================================
            // LOAD - LW
            // ================================================
            7'b0000011: begin
                if (funct3 == 3'b010) // LW
                begin
                    RegWrite  = 1'b1; // Habilita escritura en el registro de destino
                    ALUSrc    = 1'b1; // Indica que el ALU toma el inmediato como entrada
                    ResultSrc = 2'b01; // Indica que el resultado se toma del ALU
                    ImmSrc    = 2'b00; // Indica que el inmediato es de tipo I
                    ALUOp     = 2'b00; // Indica operación I-type al ALU Decoder
                end
            end

            // ================================================
            // STORE - SW
            // ================================================
            7'b0100011: begin
                if (funct3 == 3'b010) // SW
                begin
                    ALUSrc   = 1'b1; // Indica que el ALU toma el inmediato como entrada
                    ImmSrc   = 2'b01; // Indica que el inmediato es de tipo S
                    ALUOp    = 2'b00; // Indica operación I-type al ALU Decoder
                    MemWrite = 1'b1; // Habilita escritura en la memoria
                end
            end
          
            // ================================================
            // BRANCH - BEQ, BLTU, BGEU
            // ================================================
            7'b1100011: begin
              case (funct3) // Decodificación basada en funct3 para instrucciones de bifurcación

                    // BEQ
                    3'b000: begin
                        BranchEq = 1'b1; // Identifica bifurcación BEQ
                        ImmSrc = 2'b10; // Indica que el inmediato es de tipo B
                        ALUOp = 2'b01; // Indica operación de comparación al ALU Decoder
                    end

                    // BLTU
                    3'b110: begin
                        BranchLTU = 1'b1; // Identifica bifurcación BLTU    
                        ImmSrc = 2'b10; // Indica que el inmediato es de tipo B
                        ALUOp = 2'b01; // Indica operación de comparación al ALU Decoder
                    end

                    // BGEU
                    3'b111: begin
                        BranchGEU = 1'b1; // Identifica bifurcación BGEU
                        ImmSrc = 2'b10; // Indica que el inmediato es de tipo B
                        ALUOp = 2'b01; // Indica operación de comparación al ALU Decoder
                    end

                    default: begin  // Bifurcación no soportada
                    end
                endcase
            end

            // ================================================
            // JUMP - JAL
            // ================================================
            7'b1101111: begin 
                RegWrite = 1'b1; // Habilita escritura en el registro de destino
                ResultSrc = 2'b10; // Indica que el resultado se toma del PC + 4
                ImmSrc = 2'b11; // Indica que el inmediato es de tipo J
                ALUOp = 2'b00; // Indica operación de suma al ALU Decoder
                Jump = 1'b1; // Identifica salto JAL
            end

            default: begin
                // Se mantienen los valores por defecto
            end
        endcase
    end
endmodule