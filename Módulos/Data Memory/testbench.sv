
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales EL-3310
// Grupo: QBits 506 (Grupo 03)
// Etapa: Capítulo 2 — El datapath cobra vida
//
// Testbench: data_memory_tb
// Modulo bajo prueba: data_memory
//
// Descripción:
// Verifica una memoria de 256 palabras de 32 bits mediante  15 comprobaciones automáticas con mensajes PASS/FAIL

// Comprueba lectura y escritura, independencia de posiciones, escritura deshabilitada, actualización en flanco positivo, lectura combinacional, patrones de datos y direcciones límite.

// Las instrucciones completas lw y sw se comprobarán durante  la integración del procesador.


// Autor: Alberto Arce Estrada
// Fecha de creacion: 11/11/2026
//
// Entradas y salidas externas:No tiene puertos externos.

//
// Señales internas:
// clk       : Reloj generado con período de 10 ns.
// MemWrite  : Habilitación de escritura enviada a la memoria.
// Address   : Dirección de prueba en bytes, de 32 bits.
// WriteData : Dato de prueba de 32 bits enviado a la memoria.
// ReadData  : Dato de 32 bits recibido y comparado con el esperado.
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha      | Autor               | Descripción
// ------------------------------------------------------------
// 11/11/2026 | Alberto Arce Estrada | Implementación de 15
//            |                     | comprobaciones y todas dan PASS.

`timescale 1ns/1ps

module data_memory_tb;

    // señales 

    // entradas que el testbench enviará a la memoria.
    logic        clk;
    logic        MemWrite;
    logic [31:0] Address;
    logic [31:0] WriteData;

    // salida producida por la memoria.
    // el testbench la observa, pero no le asigna valores.
    logic [31:0] ReadData;

    // contadores de aprobadas y fallidas.
    int passed = 0;
    int failed = 0;

    
    // instancia de memoria 
   

    // "dut" significaba Device Under Test
  
    
    data_memory #(
      .DEPTH(256) //  DEPTH = 256 configura 256 palabras de 32 bits.
    // Las direcciones válidas son 0, 4, 8, ..., 1020.
    ) dut (
        .clk(clk),
        .MemWrite(MemWrite),
        .Address(Address),
        .WriteData(WriteData),
        .ReadData(ReadData)
    );

    // reloj 
 

    initial clk = 1'b0;

    // inviete el reloj cada 5 ns , 5 ns en cero y 5 ns en un, seria un periodo de 10ns 
  
    always #5 clk = ~clk;

   
    // TAREA: comprobar salida actual
  

  
  

  
  task automatic check_value(// Una task agrupa instrucciones para reutilizarlas, "automatic" proporciona almacenamiento independiente  para los argumentos y variables de cada llamada.
        input string       test_name,
        input logic [31:0] expected
    );

        // === compara todos los bits, incluyendo X y Z.
        // si expected contiene un valor conocido y ReadData,  si contiene X o Z, la comprobación falla.
       
        if (ReadData === expected) begin

            // incrementar el contador de pruebas aprobadas.
            passed++;

            // %s muestra texto y %h lo muestra en hexadecimal.
            $display(
                "PASS | %s | esperado=%h obtenido=%h",
                test_name, expected, ReadData
            );

        end else begin

           
            failed++;

            $display(
                "FAIL | %s | esperado=%h obtenido=%h",
                test_name, expected, ReadData
            );

        end
    endtask

    
    // TAREA: escribir una palabra 
 

   
    
  
 
    task automatic write_word(
        input logic [31:0] addr,// addr: dirección en bytes donde se intentará escribir.
        input logic [31:0] data // data: palabra de 32 bits que se desea guardar.
    );

     
        @(negedge clk);

        Address   = addr;
        WriteData = data;
        MemWrite  = 1'b1;

        @(posedge clk);

  
        #1;


        MemWrite = 1'b0; // Deshabilitar la escritura para los siguientes ciclos.

    endtask

    // TAREA: seleccionar una dirrecion y comprobar su lectura 
   

    // test_name: identificador de la prueba.
    // addr: dirección en bytes que se leerá.
    // expected: dato que esperamos obtener.
    //
    
    task automatic check_read(
        input string       test_name,
        input logic [31:0] addr,
        input logic [31:0] expected
    );

        
        Address = addr;// elejir dirrecion a consultar 

      	#1;

        // Comparar la salida con el valor esperado.
        check_value(test_name, expected);

    endtask

   
    // Pruebas principales 
    

  
    initial begin

       
        $dumpfile("dump.vcd"); // Crea el archivo de formas de onda.

        // Registra las señales del testbench y su jerarquía.
        $dumpvars(0, data_memory_tb);

        // inicializa las entradas de la memoria, MemWrite comienza en cero para impedir escrituras.
 

        MemWrite  = 1'b0;
        Address   = 32'd0;
        WriteData = 32'd0;


      $display("testbench de memoria de datos");
   

        
        // DM-01: escritua y lectura simple 
      
        // Guardar 25 en la dirección 0, que corresponde  a memory[0], y comprobar su lectura.
     
        write_word(32'd0, 32'd25);

        check_read(
            "DM-01: escribir y leer 25",
            32'd0,
            32'd25
        );

        
        // DM-02: escritura en una segunda posicion 
       
        // direccion de byte 4 -> índice de palabra 1.
        // Guardar 50 y comprobar el valor leído.
        write_word(32'd4, 32'd50);

        check_read(
            "DM-02: segunda palabra",
            32'd4,
            32'd50
        );

      
        // DM-03: indepencia entre posiciones 
       
        // Escribir en la dirección 4 no debe modificar el dato 25 almacenado anteriormente en la dirección 0.
      
        check_read(
            "DM-03: posiciones independientes",
            32'd0,
            32'd25
        );

       
        // DM-04: escritura deshabilitada
        
        // presentar el dato 99, pero mantener MemWrite en cero.
        // Aunque ocurra un flanco positivo, debe conservarse 25.
        @(negedge clk);

        Address   = 32'd0;
        WriteData = 32'd99;
        MemWrite  = 1'b0;

        @(posedge clk);
        #1;

        check_value(
            "DM-04: escritura deshabilitada",
            32'd25
        );

        
        // DM-05: el dato no cambia antes del flanco positivo
        
        // Preparar una escritura de 77 en la dirección 0.
        // Activar MemWrite no debe escribir inmediatamente.
        @(negedge clk);

        Address   = 32'd0;
        WriteData = 32'd77;
        MemWrite  = 1'b1;

        // Solo ha pasado 1 ns desde el flanco negativo.
        // Todavía no ha ocurrido el siguiente positivo.
        #1;

        check_value(
            "DM-05: conserva dato antes del flanco",
            32'd25
        );

        
        // DM-06: el dato cambia despues del flanco positivo 
      
        // Completar la escritura preparada en DM-05.
        // También verifica que se pueda sobrescribir una palabra.
        @(posedge clk);
        #1;

        MemWrite = 1'b0;

        check_value(
            "DM-06: actualiza despues del flanco",
            32'd77
        );

        
        // DM-07 Y DM-08: lectura sin espera el rejoj 
        
        // comenzar en un flanco negativo.
        // cada check_read espera 1 ns: ambas lecturas terminan antes del siguiente flanco positivo, que llega en 5 ns
     
        @(negedge clk);

        // Leer 50 de la dirección 4.
        check_read(
            "DM-07: lectura combinacional de direccion 4",
            32'd4,
            32'd50
        );

        // cambiar a la dirección 0 y obtener 77.
        check_read(
            "DM-08: lectura combinacional de direccion 0",
            32'd0,
            32'd77
        );

        
        // DM-09:amacenar todos los bits en cero
       
        // direccion 8 -> memory[2].
        write_word(32'd8, 32'h00000000);

        check_read(
            "DM-09: dato cero",
            32'd8,
            32'h00000000
        );

      
        // DM-10: alamcenar todos los bits en uno 
        
        // cada F hexadecimal representa cuatro bits en uno.
        // ocho F representan una palabra de 32 bits en uno.
        // dirección 12 -> memory[3].
        write_word(32'd12, 32'hFFFFFFFF);

        check_read(
            "DM-10: todos los bits en uno",
            32'd12,
            32'hFFFFFFFF
        );

        
        // DM-11: ultima palabra valida 
     
        // para DEPTH=256, el último índice es 255, su dirección en bytes es 255 * 4 = 1020  y usa un patrón que combina bits en cero y en uno.
        write_word(32'd1020, 32'hA5A55A5A);

        check_read(
            "DM-11: ultima palabra valida",
            32'd1020,
            32'hA5A55A5A
        );

      
        // DM-12: lectura de una dirrecion desalineada 
       
        // la dirección 1 no es múltiplo de cuatro.
        
        check_read(
            "DM-12: lectura desalineada",
            32'd1,
            32'd0
        );

     
        // DM-13: ignorar una escritura desalineada 
       
         // Intentar escribir en la dirección 1.
      // Aunque Address[31:2] produce el índice 0, address_valid debe impedir que se modifique memory[0].
     
        write_word(32'd1, 32'hDEADBEEF);

        // La dirección 0 debe conservar el dato 77.
        check_read(
            "DM-13: escritura desalineada ignorada",
            32'd0,
            32'd77
        );

       
        // DM-14: lectura fuera de capacidad 
       
        // Dirección 1024 -> índice 256.
        // Está alineada, pero el índice ya no existe:
        // las posiciones válidas terminan en 255.
        check_read(
            "DM-14: lectura fuera de rango",
            32'd1024,
            32'd0
        );
              // DM-15: ignorar una escritura fuera de rango.
        // dirección 1024 -> índice 256, que no existe.
        write_word(32'd1024, 32'hDEADBEEF);

        // comprobar que la dirección inválida no se haya confundido con la dirección 0, que contiene 77.
     
        check_read(
            "DM-15: escritura fuera de rango ignorada",
            32'd0,
            32'd77
        );

       
        // RESUMEN FINAL
        


       
        $display("TOTAL: %0d", passed + failed);
        $display("PASS : %0d", passed);
        $display("FAIL : %0d", failed);
  

  
        if (failed != 0) begin
            $fatal(1, "Hay pruebas fallidas.");
        end else begin
            $display("TODAS LAS PRUEBAS PASARON.");
        end

     
        $finish;

    end

endmodule