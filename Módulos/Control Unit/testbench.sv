
`timescale 1ns/1ps

// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales
// Grupo:
//
// Módulo: Control Unit Testbench
//
// Descripción:
// Verifica las señales de control para las instrucciones
// ADD, SUB, AND, OR, ADDI, LW, SW, BEQ, BLTU, BGEU y JAL.
// Incluye pruebas de bifurcaciones tomadas y no tomadas,
// saltos e instrucciones no soportadas.
//
// Autor / Developer:
// Nombre: Krisdel Guido Porras
// Fecha de primera versión: 09/11/2026
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor                  | Descripción
// ------------------------------------------------------------
// 10/11/2026  | Krisdel Guido Porras   | Primera versión
// 10/11/2026  | Krisdel Guido Porras   | Se agregan tests 12-15
// 23/11/2026  | Krisdel Guido Porras   | Incorporación de Zero, LessUnsigned y PCSrc
// 23/11/2026  | Krisdel Guido Porras   | Pruebas de BEQ, BLTU, BGEU y JAL
// ============================================================

module control_unit_tb;

    // ========================================================
    // SEÑALES DEL TESTBENCH
    // ========================================================

    logic [6:0] op;
    logic [2:0] funct3;
    logic [6:0] funct7;

    // Nuevas entradas del Capítulo 3
    logic Zero;
    logic LessUnsigned;

    // Salidas de la Unidad de Control
    logic       RegWrite;
    logic       ALUSrc;
    logic [1:0] ResultSrc;
    logic [1:0] ImmSrc;
    logic [3:0] ALUControl;
    logic       MemWrite;
    logic       PCSrc;

    // Contadores para el resumen final
    integer pruebas;
    integer errores;

    // ========================================================
    // INSTANCIA DEL MÓDULO
    // ========================================================

    control_unit dut (
        .op(op),
        .funct3(funct3),
        .funct7(funct7),
        .Zero(Zero),
        .LessUnsigned(LessUnsigned),
        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .ResultSrc(ResultSrc),
        .ImmSrc(ImmSrc),
        .ALUControl(ALUControl),
        .MemWrite(MemWrite),
        .PCSrc(PCSrc)
    );

    // ========================================================
    // TAREA PARA VERIFICAR LAS SALIDAS
    // ========================================================

    task automatic verificar(
        input string nombre,
        input logic exp_RegWrite,
        input logic exp_ALUSrc,
        input logic [1:0] exp_ResultSrc,
        input logic [1:0] exp_ImmSrc,
        input logic [3:0] exp_ALUControl,
        input logic exp_MemWrite,
        input logic exp_PCSrc
    );

        begin
            #10;
            pruebas = pruebas + 1;

            $display("\nTEST %0d - %s", pruebas, nombre);

            $display("op=%b funct3=%b funct7=%b",
                     op, funct3, funct7);

            $display("Zero=%b LessUnsigned=%b",
                     Zero, LessUnsigned);

            $display("RegWrite=%b ALUSrc=%b ResultSrc=%b",
                     RegWrite, ALUSrc, ResultSrc);

            $display("ImmSrc=%b ALUControl=%b MemWrite=%b PCSrc=%b",
                     ImmSrc, ALUControl, MemWrite, PCSrc);

            if (
                RegWrite   === exp_RegWrite   &&
                ALUSrc     === exp_ALUSrc     &&
                ResultSrc  === exp_ResultSrc  &&
                ImmSrc     === exp_ImmSrc     &&
                ALUControl === exp_ALUControl &&
                MemWrite   === exp_MemWrite   &&
                PCSrc      === exp_PCSrc
            ) begin
                $display("PASS");
            end
            else begin
                errores = errores + 1;
                $display("FAIL");

                $display(
                    "Esperado: RW=%b AS=%b RS=%b IS=%b AC=%b MW=%b PCSrc=%b",
                    exp_RegWrite,
                    exp_ALUSrc,
                    exp_ResultSrc,
                    exp_ImmSrc,
                    exp_ALUControl,
                    exp_MemWrite,
                    exp_PCSrc
                );
            end
        end

    endtask

    // ========================================================
    // PRUEBAS
    // ========================================================

    initial begin

        pruebas = 0;
        errores = 0;

        $dumpfile("dump.vcd");
        $dumpvars(0, control_unit_tb);

        // Inicialización de las condiciones
        Zero = 1'b0;
        LessUnsigned = 1'b0;

        // ====================================================
        // PRUEBAS DEL CAPÍTULO 2
        // ====================================================

        // TEST 1 - ADD
        op = 7'b0110011;
        funct3 = 3'b000;
        funct7 = 7'b0000000;

        verificar("ADD",
                 1, 0, 2'b00, 2'b00, 4'b0000, 0, 0);

        // TEST 2 - SUB
        op = 7'b0110011;
        funct3 = 3'b000;
        funct7 = 7'b0100000;

        verificar("SUB",
                 1, 0, 2'b00, 2'b00, 4'b0001, 0, 0);

        // TEST 3 - AND
        op = 7'b0110011;
        funct3 = 3'b111;
        funct7 = 7'b0000000;

        verificar("AND",
                 1, 0, 2'b00, 2'b00, 4'b0010, 0, 0);

        // TEST 4 - OR
        op = 7'b0110011;
        funct3 = 3'b110;
        funct7 = 7'b0000000;

        verificar("OR",
                 1, 0, 2'b00, 2'b00, 4'b0011, 0, 0);

        // TEST 5 - ADDI
        op = 7'b0010011;
        funct3 = 3'b000;
        funct7 = 7'b0100000;

        verificar("ADDI",
                 1, 1, 2'b00, 2'b00, 4'b0000, 0, 0);

        // TEST 6 - LW
        op = 7'b0000011;
        funct3 = 3'b010;
        funct7 = 7'b0000000;

        verificar("LW",
                 1, 1, 2'b01, 2'b00, 4'b0000, 0, 0);

        // TEST 7 - SW
        op = 7'b0100011;
        funct3 = 3'b010;
        funct7 = 7'b0000000;

        verificar("SW",
                 0, 1, 2'b00, 2'b01, 4'b0000, 1, 0);

        // ====================================================
        // PRUEBAS DE INSTRUCCIONES NO SOPORTADAS
        // ====================================================

        // TEST 8 - Opcode inválido
        op = 7'b1111111;
        funct3 = 3'b000;
        funct7 = 7'b0000000;

        verificar("OPCODE INVALIDO",
                 0, 0, 2'b00, 2'b00, 4'b0000, 0, 0);

        // TEST 9 - XOR no soportado
        op = 7'b0110011;
        funct3 = 3'b100;
        funct7 = 7'b0000000;

        verificar("XOR NO SOPORTADO",
                 0, 0, 2'b00, 2'b00, 4'b0000, 0, 0);

        // TEST 10 - LW con funct3 incorrecto
        op = 7'b0000011;
        funct3 = 3'b000;
        funct7 = 7'b0000000;

        verificar("LOAD NO SOPORTADO",
                 0, 0, 2'b00, 2'b00, 4'b0000, 0, 0);

        // TEST 11 - AND con funct7 inválido
        op = 7'b0110011;
        funct3 = 3'b111;
        funct7 = 7'b0100000;

        verificar("AND CON FUNCT7 INVALIDO",
                 0, 0, 2'b00, 2'b00, 4'b0000, 0, 0);

        // TEST 12 - SW con funct3 inválido
        op = 7'b0100011;
        funct3 = 3'b000;
        funct7 = 7'b0000000;

        verificar("SW CON FUNCT3 INVALIDO",
                 0, 0, 2'b00, 2'b00, 4'b0000, 0, 0);

        // TEST 13 - R-type con funct7 inválido
        op = 7'b0110011;
        funct3 = 3'b000;
        funct7 = 7'b0000001;

        verificar("R-TYPE CON FUNCT7 INVALIDO",
                 0, 0, 2'b00, 2'b00, 4'b0000, 0, 0);

        // TEST 14 - ADDI con inmediato negativo
        op = 7'b0010011;
        funct3 = 3'b000;
        funct7 = 7'b1111111;

        verificar("ADDI CON INMEDIATO NEGATIVO",
                 1, 1, 2'b00, 2'b00, 4'b0000, 0, 0);

        // ====================================================
        // PRUEBAS DEL CAPÍTULO 3
        // ====================================================

        // TEST 15 - JAL
        op = 7'b1101111;
        funct3 = 3'b000;
        funct7 = 7'b0000000;
        Zero = 1'b0;
        LessUnsigned = 1'b0;

        verificar("JAL",
                 1, 0, 2'b10, 2'b11, 4'b0000, 0, 1);

        // ====================================================
        // BEQ - BIFURCACIÓN POR IGUALDAD
        // ====================================================

        // TEST 16 - BEQ con condición verdadera
        op = 7'b1100011;
        funct3 = 3'b000;
        funct7 = 7'b0000000;
        Zero = 1'b1;
        LessUnsigned = 1'b0;

        verificar("BEQ TOMADO",
                 0, 0, 2'b00, 2'b10, 4'b0001, 0, 1);

        // TEST 17 - BEQ con condición falsa
        Zero = 1'b0;
        LessUnsigned = 1'b1;

        verificar("BEQ NO TOMADO",
                 0, 0, 2'b00, 2'b10, 4'b0001, 0, 0);

        // ====================================================
        // BLTU - MENOR QUE SIN SIGNO
        // ====================================================

        // TEST 18 - BLTU con condición verdadera
        op = 7'b1100011;
        funct3 = 3'b110;
        funct7 = 7'b0000000;
        Zero = 1'b0;
        LessUnsigned = 1'b1;

        verificar("BLTU TOMADO",
                 0, 0, 2'b00, 2'b10, 4'b0001, 0, 1);

        // TEST 19 - BLTU con condición falsa
        Zero = 1'b1;
        LessUnsigned = 1'b0;

        verificar("BLTU NO TOMADO",
                 0, 0, 2'b00, 2'b10, 4'b0001, 0, 0);

        // ====================================================
        // BGEU - MAYOR O IGUAL QUE SIN SIGNO
        // ====================================================

        // TEST 20 - BGEU con condición verdadera
        op = 7'b1100011;
        funct3 = 3'b111;
        funct7 = 7'b0000000;
        Zero = 1'b1;
        LessUnsigned = 1'b0;

        verificar("BGEU TOMADO",
                 0, 0, 2'b00, 2'b10, 4'b0001, 0, 1);

        // TEST 21 - BGEU con condición falsa
        Zero = 1'b0;
        LessUnsigned = 1'b1;

        verificar("BGEU NO TOMADO",
                 0, 0, 2'b00, 2'b10, 4'b0001, 0, 0);

        // ====================================================
        // BIFURCACIONES NO SOPORTADAS
        // ====================================================

        // TEST 22 - BNE no soportado
        op = 7'b1100011;
        funct3 = 3'b001;
        funct7 = 7'b0000000;
        Zero = 1'b1;
        LessUnsigned = 1'b1;

        verificar("BNE NO SOPORTADO",
                 0, 0, 2'b00, 2'b00, 4'b0000, 0, 0);

        // TEST 23 - BLT no soportado
        funct3 = 3'b100;

        verificar("BLT NO SOPORTADO",
                 0, 0, 2'b00, 2'b00, 4'b0000, 0, 0);

        // TEST 24 - BGE no soportado
        funct3 = 3'b101;

        verificar("BGE NO SOPORTADO",
                 0, 0, 2'b00, 2'b00, 4'b0000, 0, 0);

        // ====================================================
        // PRUEBAS ADICIONALES
        // ====================================================

        // TEST 25 - JAL independiente de las condiciones
        op = 7'b1101111;
        funct3 = 3'b000;
        funct7 = 7'b0000000;
        Zero = 1'b1;
        LessUnsigned = 1'b1;

        verificar("JAL INCONDICIONAL",
                 1, 0, 2'b10, 2'b11, 4'b0000, 0, 1);

        // TEST 26 - BEQ con bits de inmediato diferentes
        op = 7'b1100011;
        funct3 = 3'b000;
        funct7 = 7'b1010101;
        Zero = 1'b1;
        LessUnsigned = 1'b0;

        verificar("BEQ CON OTRO INMEDIATO",
                 0, 0, 2'b00, 2'b10, 4'b0001, 0, 1);

        // TEST 27 - JAL con diferentes bits de inmediato
        op = 7'b1101111;
        funct3 = 3'b111;
        funct7 = 7'b1010101;
        Zero = 1'b0;
        LessUnsigned = 1'b1;

        verificar("JAL CON OTRO INMEDIATO",
                 1, 0, 2'b10, 2'b11, 4'b0000, 0, 1);

        // TEST 28 - Instrucción normal después de un salto
        // Verifica que PCSrc vuelva a cero.
        op = 7'b0110011;
        funct3 = 3'b000;
        funct7 = 7'b0000000;
        Zero = 1'b1;
        LessUnsigned = 1'b1;

        verificar("ADD DESPUES DE JAL",
                 1, 0, 2'b00, 2'b00, 4'b0000, 0, 0);

        // ====================================================
        // RESUMEN FINAL
        // ====================================================

        $display("\n================================");
        $display("PRUEBAS EJECUTADAS: %0d", pruebas);
        $display("PRUEBAS APROBADAS: %0d", pruebas - errores);
        $display("PRUEBAS FALLIDAS: %0d", errores);
        $display("================================");

        if (errores == 0)
            $display("RESULTADO FINAL: PASS");
        else
            $fatal(1, "RESULTADO FINAL: FAIL");

        $finish;

    end

endmodule
