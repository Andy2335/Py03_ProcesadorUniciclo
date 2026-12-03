// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales
// Grupo: QBITS
//
// Módulo: Control Unit
//
// Descripción:
// Integra main decoder y alu decoder para generar las señales de control 

//
// Autor / Developer:
// Nombre: Krisdel Guido Porras
// Fecha de primera versión: 10/11/2026
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor                 | Descripción
// 10/11/2026  | Krisdel Guido Porras  | Primera versión
// 13/11/2026  | Andrés Obregón López  | Revisión y comentarios
// 24/11/2026  | Krisdel Guido Porras  | Incorporación de PCSrc, saltos y bifurcaciones.
//
// ============================================================

// ============================================================
// ENTRADAS
// ------------------------------------------------------------
// op          : Opcode de 7 bits de la instrucción.
// funct3      : Campo de 3 bits que identifica la operación.
// funct7      : Campo de 7 bits que distingue operaciones R.
// Zero         : Indica si el resultado de la ALU es cero.
// LessUnsigned : Indica si rs1 es menor que rs2 sin signo.
//
// SALIDAS
// ------------------------------------------------------------
// RegWrite    : Habilita escritura en el banco de registros.
// ALUSrc      : Selecciona el segundo operando de la ALU.
// ResultSrc   : Selecciona la fuente del dato para rd.
// ImmSrc      : Selecciona el formato del inmediato.

// ALUControl  : Selecciona la operación de la ALU.
// MemWrite    : Habilita escritura en memoria de datos.
// PCSrc        : Selecciona PC + 4 o PC + ImmExt
// ============================================================
`timescale 1ns/1ps

module control_unit (
    input  logic [6:0] op,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    input  logic       Zero,
    input  logic       LessUnsigned,

    output logic       RegWrite,
    output logic       ALUSrc,
    output logic [1:0] ResultSrc,
    output logic [1:0] ImmSrc,
    output logic [3:0] ALUControl,
    output logic       MemWrite,
  	output logic       PCSrc
);

    // ========================================================
    // IMPLEMENTACIÓN DEL MÓDULO
    // ========================================================

    logic [1:0] ALUOp; // Señal intermedia para conectar main decoder y alu decoder
  
 	// Señales internas de bifurcación y salto
    logic BranchEq;
    logic BranchLTU;
    logic BranchGEU;
    logic Jump;

    // MAIN DECODER
  
    main_decoder md ( // Instancia del main decoder
        .op(op),
        .funct3(funct3),
        .funct7(funct7),
        .RegWrite(RegWrite),
        .MemWrite(MemWrite),
        .ALUSrc(ALUSrc),
        .ResultSrc(ResultSrc),
        .ImmSrc(ImmSrc),
        .ALUOp(ALUOp),
      	.BranchEq(BranchEq),
        .BranchLTU(BranchLTU),
        .BranchGEU(BranchGEU),
        .Jump(Jump)
    );

    // ALU DECODER

    alu_decoder ad ( // Instancia del alu decoder
        .ALUOp(ALUOp),
        .funct3(funct3),
        .funct7(funct7),
        .ALUControl(ALUControl)
    );

    // BIFURCACIONES Y SALTOS
    

    always_comb begin // lógica combinacional para determinar la fuente del próximo PC

        // Ejecución secuencial por defecto
        PCSrc = 1'b0; // Indica que el próximo PC será PC + 4

        // BEQ 
      	if (BranchEq && Zero) // salto si los registros son iguales
            PCSrc = 1'b1; // Indica que el próximo PC será PC + offset

        // BLTU
      	else if (BranchLTU && LessUnsigned) // salto si rs1 < rs2 sin signo
            PCSrc = 1'b1; // Indica que el próximo PC será PC + offset

        // BGEU
      	else if (BranchGEU && !LessUnsigned) // salto si rs1 >= rs2 sin signo
            PCSrc = 1'b1; // Indica que el próximo PC será PC + offset

        // JAL
      	else if (Jump) // salto incondicional
            PCSrc = 1'b1; // Indica que el próximo PC será PC + offset
    end
endmodule