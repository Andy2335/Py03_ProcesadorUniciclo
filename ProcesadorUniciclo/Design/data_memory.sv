// ============================================================
// Proyecto: Procesador RISC-V Uniciclo
// Curso: Diseño de Sistemas Digitales EL-3310
// Grupo: QBits 506 (Grupo 03)
// Etapa: Capítulo 2 — El datapath cobra vida
//
// Módulo: data_memory
//
// Descripción:
// Memoria de datos con lectura combinacional 
// Almacena palabras de 32 bits mediante un arreglo.
// Las direcciones se reciben en bytes y deben estar alineadas a palabras de cuatro bytes.

// Una dirección inválida devuelve cero en lectura y no permite escritura
//
// Autor: Alberto Arce Estrada
// Fecha de creación: 11/11/2026
//
// Parámetros:
// DEPTH     : Cantidad de palabras, valor predeterminado: 256, equivale a 1024 bytes de almacenamiento.

//
// Entradas:
// clk       : Reloj; la escritura ocurre en el flanco positivo.
// MemWrite  : Habilita la escritura cuando vale 1.
// Address   : Dirección en bytes, de 32 bits.
// WriteData : Palabra de 32 bits que se desea almacenar.
//
// Salidas:
// ReadData  : Palabra de 32 bits leída de la dirección indicada.
//
// Historial de modificaciones:
// ------------------------------------------------------------
// Fecha      | Autor               | Descripción
// ------------------------------------------------------------
// 11/11/2026 | Alberto Arce Estrada | Implementación inicial,
//            |                     | validación de direcciones
//            |                     | 
// ============================================================

`timescale 1ns/1ps

module data_memory #( // nombre del modulo.
    parameter int DEPTH = 256 // Cantidad de palabras.
)(
    input  logic        clk,// señal de reloj
    input  logic        MemWrite,//  cuando es 1 le da permiso a la memoria de guardad el dato
  input  logic [31:0] Address,// dirreccion de memopria de 32 bits
  input  logic [31:0] WriteData,// dato de 32 bits que se va a guardar
  output logic [31:0] ReadData//  dato leido de la memoria 
);

  logic [31:0] memory [0:DEPTH-1];// declaramos una memoria llamda "memory" de DEPTH numero de posiciones y cada una almacena 32 bits  
  
 
  logic [29:0] word_index;//es el indice de la posicion del arreglo que se quiere consultar, son 30 bits porque vienen de Adrress [31:2] 
  
  
    logic        address_valid;//indica si la dirreccion esta alineada y dentro de la memoria 

    
  assign word_index = Address[31:2];//divide la dirreccion en bytes entre 4 al quitar sus dos bits inferiores,  calcula que posición del arreglo memory corresponde a la dirección recibida

   
  assign address_valid = (Address[1:0] == 2'b00)// verifica que la dirrecion sea multiplo de 4 
    && (word_index < DEPTH);// se asegura de que la posicion exista en la memoria 

    
    always_comb begin// indica que es una lectura combinacional, o sea que no necesita señal de reloj 
      if (address_valid) begin// si la dirreccion es valida 
        ReadData = memory[word_index];//  entega el dato de la posicion seleccionada
        end else begin
            ReadData = 32'b0;// si en cambio es invalidad entrega cero son modificar la memoria 
        end
    end

  
  always_ff @(posedge clk) begin// escritura sincrona, se realiza cuando el reloj cambia de 0 a 1
    if (MemWrite && address_valid) begin// verifica que haya permiso de escritura y una dirreccion valida 
      memory[word_index] <= WriteData;// guarda el dato usando una asignacion no bloqueante, no bloqueante significa que la asignacion de la variable no bloquea la ejecucion de las lineas que vienen despues,  
        end// si no se cumple la condicion, la memoria conserva su contenido 
    end

endmodule