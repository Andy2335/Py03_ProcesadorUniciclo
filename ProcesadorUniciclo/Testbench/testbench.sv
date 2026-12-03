
// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales
// Grupo: QBITS506
//
// Testbench: Processor
//
// Descripcion:
// Verifica el funcionamiento del procesador mediante la
// ejecucion de las once instrucciones de los Capitulos 2 y 3.
// Incluye pruebas de regresion, reset, inmediatos negativos,
// proteccion de x0, instrucciones no soportadas, memoria,
// bifurcaciones, saltos y un programa integrador.
//
// Autor / Developer Engineer:
// Nombre: Nathalie Brown Gamboa
// Rol: Integracion del procesador
// Fecha de primera version: 10/11/2026
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha       | Autor              | Descripcion
// ------------------------------------------------------------
// 10/11/2026  | Nathalie Brown     | Creacion de la estructura
//             |                    | inicial del testbench.
// 11/11/2026  | Nathalie Brown     | Implementacion de pruebas
//             |                    | para las siete instrucciones.
// 11/11/2026  | Nathalie Brown     | Incorporacion de cinco
//             |                    | pruebas adicionales y
//             |                    | verificacion PASS/FAIL.
// 02/12/2026  | Nathalie Brown     | Incorporacion de pruebas
//             |                    | para BEQ, BLTU, BGEU y JAL.
//             |                    | Programa integrador y
//             |                    | verificacion de regresion.
// ============================================================

`timescale 1ns/1ps

module processor_tb;

    logic clk = 0;
    logic reset = 1;

    integer errores = 0;

    // INSTANCIA DEL PROCESADOR

    processor DUT (
        .clk   (clk),
        .reset (reset)
    );


    // ========================================================
    // GENERACION DEL RELOJ
    // ========================================================

    always #5 clk = ~clk;


    // ========================================================
    // LIMITE DE TIEMPO DE SIMULACION
    // ========================================================

    initial begin
        #2000;
        $fatal(1, "FAIL | Tiempo limite de simulacion excedido");
    end


    // ========================================================
    // COMPARACION DE RESULTADOS
    // ========================================================

    task automatic verificar(
        input string nombre,
        input logic [31:0] obtenido,
        input logic [31:0] esperado
    );

        if (obtenido === esperado)
            $display("PASS | %s = %h", nombre, obtenido);

        else begin
            $display("FAIL | %s: obtenido=%h esperado=%h",
                     nombre, obtenido, esperado);

            errores++;
        end

    endtask


    // ========================================================
    // REINICIAR EL PROGRAM COUNTER
    // ========================================================

    task automatic reiniciar;

        @(negedge clk);
        reset = 1;

        @(posedge clk);
        #1;

        verificar("Reset PC", DUT.PC, 32'd0);

        reset = 0;

    endtask


    // ========================================================
    // EJECUTAR UN CICLO Y VERIFICAR EL PC
    // ========================================================

    task automatic paso_pc(
        input string nombre,
        input logic [31:0] esperado
    );

        // Las bifurcaciones no deben escribir en registros
        // ni en la memoria de datos.

        if (DUT.Instruction[6:0] == 7'b1100011) begin

            verificar("Branch RegWrite",
                     {31'b0, DUT.RegWrite}, 32'd0);

            verificar("Branch MemWrite",
                     {31'b0, DUT.MemWrite}, 32'd0);

        end

        // JAL debe habilitar la escritura en registros,
        // pero no en la memoria de datos.

        if (DUT.Instruction[6:0] == 7'b1101111) begin

            verificar("JAL RegWrite",
                     {31'b0, DUT.RegWrite}, 32'd1);

            verificar("JAL MemWrite",
                     {31'b0, DUT.MemWrite}, 32'd0);

        end

        @(posedge clk);
        #1;

        verificar(nombre, DUT.PC, esperado);

    endtask


    // ========================================================
    // INICIO DE LAS PRUEBAS
    // ========================================================

    initial begin

        $dumpfile("processor_tb.vcd");
        $dumpvars(0, processor_tb);

        #1;


        // ====================================================
        // PRUEBAS DE REGRESION - CAPITULO 2
        // ====================================================

        DUT.IM_inst.memoria[0] = 32'h00A00093; // addi x1,x0,10
        DUT.IM_inst.memoria[1] = 32'h01400113; // addi x2,x0,20
        DUT.IM_inst.memoria[2] = 32'h002081B3; // add x3,x1,x2
        DUT.IM_inst.memoria[3] = 32'h40110233; // sub x4,x2,x1
        DUT.IM_inst.memoria[4] = 32'h0020F2B3; // and x5,x1,x2
        DUT.IM_inst.memoria[5] = 32'h0020E333; // or x6,x1,x2
        DUT.IM_inst.memoria[6] = 32'h00302023; // sw x3,0(x0)
        DUT.IM_inst.memoria[7] = 32'h00002383; // lw x7,0(x0)


        // Aplicar reset inicial

        @(posedge clk);
        #1;

        verificar("Reset inicial PC", DUT.PC, 32'd0);

        reset = 0;


        $display("\n========================================");
        $display("PRUEBAS DE REGRESION - CAPITULO 2");
        $display("========================================");


        for (int i = 0; i < 8; i++) begin

            @(posedge clk);
            #1;

            verificar("PC", DUT.PC, (i+1)*4);

            case (i)

                0: verificar("ADDI x1",
                             DUT.RF_inst.registers[1], 10);

                1: verificar("ADDI x2",
                             DUT.RF_inst.registers[2], 20);

                2: verificar("ADD x3",
                             DUT.RF_inst.registers[3], 30);

                3: verificar("SUB x4",
                             DUT.RF_inst.registers[4], 10);

                4: verificar("AND x5",
                             DUT.RF_inst.registers[5], 0);

                5: verificar("OR x6",
                             DUT.RF_inst.registers[6], 30);

                6: verificar("SW Mem[0]",
                             DUT.DM_inst.memory[0], 30);

                7: verificar("LW x7",
                             DUT.RF_inst.registers[7], 30);

            endcase

        end


        // ====================================================
        // EXTRA 1: RESET
        // ====================================================

        $display("\nEXTRA 1: RESET");

        reiniciar();


        // ====================================================
        // EXTRA 2: INMEDIATOS NEGATIVOS
        // ====================================================

        $display("\nEXTRA 2: INMEDIATOS NEGATIVOS");

        DUT.IM_inst.memoria[0] = 32'hFFB00413; // addi x8,x0,-5
        DUT.IM_inst.memoria[1] = 32'h00340493; // addi x9,x8,3

        @(posedge clk);
        #1;

        verificar("ADDI x8 = -5",
                 DUT.RF_inst.registers[8], 32'hFFFFFFFB);

        @(posedge clk);
        #1;

        verificar("ADDI x9 = -2",
                 DUT.RF_inst.registers[9], 32'hFFFFFFFE);


        // ====================================================
        // EXTRA 3: PROTECCION DEL REGISTRO x0
        // ====================================================

        $display("\nEXTRA 3: REGISTRO x0");

        reiniciar();

        DUT.IM_inst.memoria[0] = 32'h00F00013; // addi x0,x0,15
        DUT.IM_inst.memoria[1] = 32'h00300513; // addi x10,x0,3

        @(posedge clk);
        #1;

        verificar("Lectura x0", DUT.RD1, 32'd0);

        @(posedge clk);
        #1;

        verificar("ADDI x10",
                 DUT.RF_inst.registers[10], 3);


        // ====================================================
        // EXTRA 4: INSTRUCCION NO SOPORTADA
        // ====================================================

        $display("\nEXTRA 4: INSTRUCCION NO SOPORTADA");

        reiniciar();

        DUT.IM_inst.memoria[0] = 32'h00700593; // addi x11,x0,7
        DUT.IM_inst.memoria[1] = 32'h000005FF; // Opcode no soportado
        DUT.IM_inst.memoria[2] = 32'h00900613; // addi x12,x0,9

        @(posedge clk);
        #1;

        // El PC apunta a la instruccion no soportada.

        verificar("RegWrite deshabilitado",
                 {31'b0, DUT.RegWrite}, 32'd0);

        verificar("MemWrite deshabilitado",
                 {31'b0, DUT.MemWrite}, 32'd0);

        verificar("PCSrc deshabilitado",
                 {31'b0, DUT.PCSrc}, 32'd0);

        @(posedge clk);
        #1;

        verificar("PC despues de instruccion no soportada",
                 DUT.PC, 32'd8);

        verificar("Registro x11 conservado",
                 DUT.RF_inst.registers[11], 7);

        verificar("Memoria conservada",
                 DUT.DM_inst.memory[0], 30);

        @(posedge clk);
        #1;

        verificar("Ejecucion posterior x12",
                 DUT.RF_inst.registers[12], 9);


        // ====================================================
        // EXTRA 5: DIRECCION DE MEMORIA
        // ====================================================

        $display("\nEXTRA 5: DIRECCION DE MEMORIA");

        reiniciar();

        DUT.IM_inst.memoria[0] = 32'h01400093; // addi x1,x0,20
        DUT.IM_inst.memoria[1] = 32'h02D00113; // addi x2,x0,45
        DUT.IM_inst.memoria[2] = 32'h0020A423; // sw x2,8(x1)
        DUT.IM_inst.memoria[3] = 32'h0080A183; // lw x3,8(x1)

        repeat (3) begin

            @(posedge clk);
            #1;

        end

        verificar("SW Mem[7]",
                 DUT.DM_inst.memory[7], 45);

        @(posedge clk);
        #1;

        verificar("LW x3",
                 DUT.RF_inst.registers[3], 45);


        // ====================================================
        // PRUEBAS CAPITULO 3
        // PROGRAMA INTEGRADOR
        // ====================================================

        $display("\n========================================");
        $display("PRUEBAS CAPITULO 3 - PROGRAMA INTEGRADOR");
        $display("========================================");

        reiniciar();


        // Limpiar la memoria de instrucciones.

        for (int i = 0; i < 256; i++)
            DUT.IM_inst.memoria[i] = 32'h00000000;


        // Valor inicial para verificar que las nuevas
        // instrucciones no modifiquen la memoria de datos.

        DUT.DM_inst.memory[1] = 32'hDEADBEEF;


        // ====================================================
        // CARGA DEL PROGRAMA INTEGRADOR
        // ====================================================

        // Inicializacion de registros

        DUT.IM_inst.memoria[0] = 32'hFFF00693; // addi x13,x0,-1
        DUT.IM_inst.memoria[1] = 32'h00100713; // addi x14,x0,1
        DUT.IM_inst.memoria[2] = 32'h00000793; // addi x15,x0,0


        // BEQ tomada y no tomada

        DUT.IM_inst.memoria[3] = 32'h00E70463; // beq x14,x14,8
        DUT.IM_inst.memoria[4] = 32'h06300793; // addi x15,x0,99 (omitida)
        DUT.IM_inst.memoria[5] = 32'h00E68463; // beq x13,x14,8
        DUT.IM_inst.memoria[6] = 32'h00178793; // addi x15,x15,1


        // BLTU tomada y no tomada

        DUT.IM_inst.memoria[7]  = 32'h00D76463; // bltu x14,x13,8
        DUT.IM_inst.memoria[8]  = 32'h06300793; // addi x15,x0,99 (omitida)
        DUT.IM_inst.memoria[9]  = 32'h00E6E463; // bltu x13,x14,8
        DUT.IM_inst.memoria[10] = 32'h00178793; // addi x15,x15,1


        // BGEU tomada y no tomada

        DUT.IM_inst.memoria[11] = 32'h00E6F463; // bgeu x13,x14,8
        DUT.IM_inst.memoria[12] = 32'h06300793; // addi x15,x0,99 (omitida)
        DUT.IM_inst.memoria[13] = 32'h00D77463; // bgeu x14,x13,8
        DUT.IM_inst.memoria[14] = 32'h00178793; // addi x15,x15,1


        // BGEU con operandos iguales

        DUT.IM_inst.memoria[15] = 32'h00E77463; // bgeu x14,x14,8
        DUT.IM_inst.memoria[16] = 32'h06300793; // addi x15,x0,99 (omitida)


        // JAL

        DUT.IM_inst.memoria[17] = 32'h0080086F; // jal x16,8
        DUT.IM_inst.memoria[18] = 32'h06300793; // addi x15,x0,99 (omitida)


        // Bucle finito con desplazamiento negativo

        DUT.IM_inst.memoria[19] = 32'h00200893; // addi x17,x0,2
        DUT.IM_inst.memoria[20] = 32'hFFF88893; // addi x17,x17,-1
        DUT.IM_inst.memoria[21] = 32'hFF106EE3; // bltu x0,x17,-4


        // Escritura y lectura de memoria

        DUT.IM_inst.memoria[22] = 32'h00F02223; // sw x15,4(x0)
        DUT.IM_inst.memoria[23] = 32'h00402903; // lw x18,4(x0)


        // JAL con registro destino x0

        DUT.IM_inst.memoria[24] = 32'h0080006F; // jal x0,8
        DUT.IM_inst.memoria[25] = 32'h06300793; // addi x15,x0,99 (omitida)
        DUT.IM_inst.memoria[26] = 32'h00400993; // addi x19,x0,4


        // Permitir la estabilizacion de las señales.

        #1;


        // ====================================================
        // EJECUCION DEL PROGRAMA INTEGRADOR
        // ====================================================

        $display("\nINICIALIZACION DE REGISTROS");

        paso_pc("Inicializacion x13", 4);
        paso_pc("Inicializacion x14", 8);
        paso_pc("Inicializacion x15", 12);

        verificar("x13",
                 DUT.RF_inst.registers[13], 32'hFFFFFFFF);

        verificar("x14",
                 DUT.RF_inst.registers[14], 1);

        verificar("x15",
                 DUT.RF_inst.registers[15], 0);


        // ====================================================
        // PRUEBA 1: BEQ
        // ====================================================

        $display("\nPRUEBA 1: BEQ");

        paso_pc("BEQ tomada", 20);

        verificar("BEQ instruccion omitida",
                 DUT.RF_inst.registers[15], 0);

        paso_pc("BEQ no tomada", 24);
        paso_pc("ADDI posterior a BEQ", 28);

        verificar("BEQ resultado x15",
                 DUT.RF_inst.registers[15], 1);


        // ====================================================
        // PRUEBA 2: BLTU
        // ====================================================

        $display("\nPRUEBA 2: BLTU");

        paso_pc("BLTU tomada", 36);

        verificar("BLTU instruccion omitida",
                 DUT.RF_inst.registers[15], 1);

        paso_pc("BLTU no tomada", 40);
        paso_pc("ADDI posterior a BLTU", 44);

        verificar("BLTU resultado x15",
                 DUT.RF_inst.registers[15], 2);


        // ====================================================
        // PRUEBA 3: BGEU
        // ====================================================

        $display("\nPRUEBA 3: BGEU");

        paso_pc("BGEU tomada", 52);

        verificar("BGEU instruccion omitida",
                 DUT.RF_inst.registers[15], 2);

        paso_pc("BGEU no tomada", 56);
        paso_pc("ADDI posterior a BGEU", 60);

        verificar("BGEU resultado x15",
                 DUT.RF_inst.registers[15], 3);

        paso_pc("BGEU operandos iguales", 68);


        // ====================================================
        // PRUEBA 4: JAL
        // ====================================================

        $display("\nPRUEBA 4: JAL");

        paso_pc("JAL PC destino", 76);

        verificar("JAL direccion de retorno x16",
                 DUT.RF_inst.registers[16], 72);

        verificar("JAL instruccion omitida",
                 DUT.RF_inst.registers[15], 3);


        // ====================================================
        // PRUEBA 5: DESPLAZAMIENTO NEGATIVO
        // ====================================================

        $display("\nPRUEBA 5: BUCLE CON DESPLAZAMIENTO NEGATIVO");

        paso_pc("Inicializacion contador", 80);

        verificar("Contador inicial x17",
                 DUT.RF_inst.registers[17], 2);

        paso_pc("Primera iteracion", 84);

        verificar("Contador primera iteracion",
                 DUT.RF_inst.registers[17], 1);

        paso_pc("BLTU desplazamiento negativo", 80);

        paso_pc("Segunda iteracion", 84);

        paso_pc("Salida del bucle", 88);

        verificar("Contador final x17",
                 DUT.RF_inst.registers[17], 0);


        // ====================================================
        // PRUEBA 6: AUSENCIA DE ESCRITURAS NO DESEADAS
        // ====================================================

        $display("\nPRUEBA 6: CONSERVACION DE MEMORIA");

        verificar("Memoria[0] conservada",
                 DUT.DM_inst.memory[0], 30);

        verificar("Memoria[1] conservada",
                 DUT.DM_inst.memory[1], 32'hDEADBEEF);

        verificar("Memoria[7] conservada",
                 DUT.DM_inst.memory[7], 45);


        // ====================================================
        // PRUEBA 7: SW Y LW EN EL PROGRAMA INTEGRADOR
        // ====================================================

        $display("\nPRUEBA 7: SW Y LW");

        paso_pc("SW", 92);

        verificar("SW Memoria[1]",
                 DUT.DM_inst.memory[1], 3);

        paso_pc("LW", 96);

        verificar("LW x18",
                 DUT.RF_inst.registers[18], 3);


        // ====================================================
        // PRUEBA 8: JAL CON DESTINO x0
        // ====================================================

        $display("\nPRUEBA 8: JAL CON DESTINO x0");

        paso_pc("JAL x0", 104);

        verificar("Proteccion x0", DUT.RD1, 32'd0);

        paso_pc("Ultima instruccion", 108);

        verificar("ADDI x19",
                 DUT.RF_inst.registers[19], 4);

        verificar("Resultado final x15",
                 DUT.RF_inst.registers[15], 3);


        // ====================================================
        // VERIFICACION DEL ESTADO FINAL
        // ====================================================

        $display("\nVERIFICACION DEL ESTADO FINAL");

        verificar("PC final", DUT.PC, 108);

        verificar("x13 final",
                 DUT.RF_inst.registers[13], 32'hFFFFFFFF);

        verificar("x14 final",
                 DUT.RF_inst.registers[14], 1);

        verificar("x15 final",
                 DUT.RF_inst.registers[15], 3);

        verificar("x16 final",
                 DUT.RF_inst.registers[16], 72);

        verificar("x17 final",
                 DUT.RF_inst.registers[17], 0);

        verificar("x18 final",
                 DUT.RF_inst.registers[18], 3);

        verificar("x19 final",
                 DUT.RF_inst.registers[19], 4);

        verificar("Memoria[0] final",
                 DUT.DM_inst.memory[0], 30);

        verificar("Memoria[1] final",
                 DUT.DM_inst.memory[1], 3);

        verificar("Memoria[7] final",
                 DUT.DM_inst.memory[7], 45);


        // ====================================================
        // RESULTADO FINAL
        // ====================================================

        $display("\n========================================");
        $display("RESULTADO FINAL");
        $display("========================================");

        if (errores == 0) begin

            $display("TODAS LAS PRUEBAS PASARON");
            $display("PROCESADOR RISC-V UNICICLO: PASS");
            $display("CAPITULOS 2 Y 3: PASS");

        end

        else begin

            $display("PROCESADOR RISC-V UNICICLO: FAIL");

            $fatal(1, "PRUEBAS FALLIDAS: %0d", errores);

        end

        $finish;

    end

endmodule
