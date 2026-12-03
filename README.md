# QBits 506 — Procesador RISC-V uniciclo de 32 bits

**Proyecto final · Capítulo 3: Nuestro procesador**

Instituto Tecnológico de Costa Rica (TEC)  
Escuela de Ingeniería Electrónica  
EL-3310 — Diseño de Sistemas Digitales, grupo de curso 02  
Equipo QBits 506 — Grupo 03  
Profesor: Ing. Michael Alberto González Vega  
Fecha de entrega: 2 de diciembre de 2026

## 1. Descripción del proyecto

Este proyecto implementa un procesador uniciclo de 32 bits basado en un subconjunto de la arquitectura RISC-V RV32I, mediante SystemVerilog. El diseño integra el contador de programa, las memorias de instrucciones y datos, la unidad de control, el banco de registros, el generador de inmediatos, la ALU, el comparador sin signo y los multiplexores.

El Capítulo 3 amplía el datapath del Capítulo 2 con bifurcaciones condicionales y saltos incondicionales. La arquitectura permite completar las operaciones de cada instrucción dentro de un ciclo: las señales y los datos se propagan de forma combinacional y los elementos secuenciales actualizan su estado en el flanco positivo del reloj cuando corresponde.

## 2. Instrucciones soportadas

| Instrucción | Formato | Operación |
|---|---|---|
| `ADD` | R | `rd = rs1 + rs2` |
| `SUB` | R | `rd = rs1 - rs2` |
| `AND` | R | AND bit a bit entre registros |
| `OR` | R | OR bit a bit entre registros |
| `ADDI` | I | `rd = rs1 + imm` |
| `LW` | I | Carga una palabra desde la dirección `rs1 + imm` |
| `SW` | S | Almacena una palabra de `rs2` en la dirección `rs1 + imm` |
| `BEQ` | B | Bifurca si `rs1 == rs2` |
| `BLTU` | B | Bifurca si `rs1 < rs2` sin signo |
| `BGEU` | B | Bifurca si `rs1 >= rs2` sin signo |
| `JAL` | J | Salta a `PC + imm` y escribe `PC + 4` en `rd` |

Las primeras siete instrucciones corresponden al Capítulo 2; las cuatro restantes se incorporan en el Capítulo 3. No se implementa el conjunto RV32I completo.

## 3. Arquitectura y módulos

El módulo principal `processor.sv` realiza la integración del datapath. La Figura 1 del informe final presenta su interconexión.

| Módulo o bloque | Función | Cambio del Capítulo 3 |
|---|---|---|
| Program Counter (`program_counter`) | Mantiene el PC de 32 bits y calcula `PCPlus4`. | Selección del destino y detección de alineamiento. |
| Instruction Memory (`instruction_memory`) | Entrega la instrucción de 32 bits correspondiente al PC. | Programa de prueba ampliado con saltos y bifurcaciones. |
| `main_decoder` | Decodifica la instrucción y genera señales de control principales. | Reconocimiento de BEQ, BLTU, BGEU y JAL. |
| `alu_decoder` | Determina la operación de la ALU. | Selección de resta para bifurcaciones mediante `ALUOp = 01`. |
| `control_unit` | Integra los decodificadores y determina `PCSrc`. | Entradas `Zero` y `LessUnsigned`; selectores ampliados. |
| Register File (`register_file`) | 32 registros de 32 bits, dos puertos de lectura y uno de escritura. | Se conserva el módulo y la protección de x0. |
| Immediate Generator (`imm_gen`) | Extrae inmediatos y los extiende a 32 bits. | Incorpora los formatos B y J. |
| ALU | Suma, resta, AND, OR y detección de resultado cero. | Se conserva su lógica; `Zero` participa en BEQ. |
| `branch_compare` | Comparaciones de igualdad y magnitud sin signo. | Nuevo comparador para las bifurcaciones. |
| ALU Src MUX (2:1) | Selecciona `RD2` o `ImmExt` como segundo operando de la ALU. | Conserva la selección de operandos. |
| Result Src MUX (3:1) | Selecciona la fuente del dato escrito en el banco de registros. | Incorpora `PCPlus4` como tercera entrada. |
| Data Memory (`data_memory`) | Memoria de datos parametrizable con lectura combinacional y escritura síncrona. | Conserva las operaciones LW y SW y la validación de direcciones. |

### Contador de programa y bifurcaciones

El reset del PC es síncrono y activo en alto. La dirección siguiente se selecciona mediante `PCSrc`:

- `PCSrc = 0`: ejecución secuencial, `PCNext = PC + 4`.
- `PCSrc = 1`: salto o bifurcación, `PCNext = PC + ImmExt`.

La lógica de control activa `PCSrc` para BEQ cuando `Zero = 1`, para BLTU cuando `LessUnsigned = 1`, para BGEU cuando `LessUnsigned = 0` y siempre para JAL. BEQ utiliza la señal `Zero` de la ALU; el comparador independiente proporciona la comparación sin signo.

Si `PCNext[1:0]` es diferente de `00`, se activa `ErrorAlineacion` y el PC conserva su valor, salvo durante el reset. La integración bloquea las escrituras efectivas en el banco de registros y la memoria durante el reset o ante un error de alineamiento, de acuerdo con los casos T-60 a T-62 del informe.

### Generación de inmediatos y escritura de resultados

| `ImmSrc` | Formato | Rango del inmediato | Incremento mínimo |
|---|---|---|---|
| `00` | I | -2048 a 2047 | 1 |
| `01` | S | -2048 a 2047 | 1 |
| `10` | B | -4096 a 4094 | 2 bytes |
| `11` | J | -1048576 a 1048574 | 2 bytes |

El generador reconstruye los campos de la instrucción y aplica extensión de signo. En B y J, el bit menos significativo es cero. La comprobación de alineamiento de cuatro bytes corresponde al PC.

| `ResultSrc` | Fuente seleccionada | Uso |
|---|---|---|
| `00` | `ALUResult` | Operaciones aritméticas y lógicas |
| `01` | `ReadData` | LW |
| `10` | `PCPlus4` | JAL |

### Memorias y banco de registros

- Instruction Memory: 256 palabras de 32 bits; lectura combinacional, índice `PC[31:2]`; el testbench carga las instrucciones. Los accesos fuera de rango devuelven cero.
- Data Memory: `DEPTH = 256` por defecto, equivalente a 1024 bytes; direcciones válidas de inicio de palabra desde 0 hasta 1020, en incrementos de 4 bytes. Las lecturas inválidas devuelven cero y las escrituras inválidas se ignoran.
- Register File: dos lecturas combinacionales, escritura en el flanco positivo habilitada por `RegWrite` y protección arquitectónica de x0, cuya lectura siempre devuelve cero.

## 4. Ejecución y simulación

**Lenguaje:** SystemVerilog.  
**Entorno:** EDA Playground.

### Procedimiento de verificación

1. Abrir el proyecto correspondiente en [EDA Playground](https://www.edaplayground.com/).
2. Seleccionar SystemVerilog como lenguaje de diseño y testbench y un simulador compatible.
3. Para una prueba unitaria, cargar el módulo bajo prueba, sus dependencias si corresponde y su testbench asociado.
4. Para la prueba de integración, cargar `processor.sv` y todos los módulos del datapath, junto con el testbench general del procesador.
5. Ejecutar la simulación mediante **Run**. Revisar los mensajes PASS/FAIL y, cuando el testbench genere un archivo VCD, consultar las formas de onda.
6. Comparar los resultados con las tablas 3 y 4 del informe final.

El programa de prueba se carga en la memoria de instrucciones desde el testbench. No se requiere cargar un programa externo para reproducir esos casos si se dispone del testbench original.

**Enlaces específicos de simulación:** el PDF muestra hipervínculos al sistema integrado y a los módulos, pero no conserva sus destinos URL como enlaces recuperables. Deben añadirse los enlaces originales de EDA Playground desde los archivos del equipo.

## 5. Verificación de módulos

La verificación modular precede a la integración y permite aislar errores de diseño y comprobar las interfaces de cada componente. Los resultados siguientes se transcriben de la Tabla 3 del informe (págs. 15–16).

| Módulo | Pruebas | Cobertura principal | Resultado reportado |
|---|---:|---|---|
| Program Counter | 12 | Reset, secuencia, saltos ±, flanco positivo y alineamiento | PASS |
| Instruction Memory | 16 | Lectura de instrucciones y destinos, posiciones vacías y fuera de rango | PASS |
| Control Unit | 28 | Decodificación, siete señales de salida, bifurcaciones e instrucciones no soportadas | PASS |
| Register File | 4 | Escritura, lectura doble, x0 y bloqueo de escritura | PASS |
| Immediate Generator | 22 | Formatos I, S, B y J, signos, límites y desplazamientos | PASS |
| ALU | 7 | Operaciones aritméticas y lógicas | PASS |
| Branch Compare | 10 | Igualdad y comparación sin signo, valores extremos | PASS |
| MUX 3:1 | 11 | Selección de las tres fuentes, patrones y selectores inválidos | PASS |
| Data Memory | 15 | Lectura, escritura, flancos, independencia, alineamiento y rango | PASS |
| **Total** | **125** | | **PASS** |

## 6. Pruebas de integración

El testbench general verifica el comportamiento coordinado de los módulos mediante programas de regresión e integración, incluyendo instrucciones aritméticas y lógicas, accesos a memoria, saltos y bifurcaciones. La Tabla 4 del informe (págs. 17–19) registra 62 filas de verificación, todas con resultado PASS.

| Caso o grupo | Resultado esperado representativo | Resultado reportado |
|---|---|---|
| T-01 a T-15: regresión | ADD, SUB, AND, OR, ADDI, LW y SW; inmediatos negativos y protección de x0 | PASS |
| T-16 a T-34: programa integrador | BEQ, BLTU y BGEU tomadas y no tomadas; comparación sin signo y acceso a memoria | PASS |
| T-35 a T-45: saltos y bucle | JAL escribe `x10 = 96`; bucle con `x11 = 3`; JAL a x0 no lo modifica | PASS |
| T-46 a T-54: casos adicionales del programa | XOR no soportada no modifica x13; JAL negativo escribe `x16 = 160` | PASS |
| T-55 a T-58: estado final | `x20 = 0`, enlaces JAL correctos y bucle finito | PASS |
| T-59 a T-62: protección del estado | Reset síncrono, bloqueo de escrituras y destino desalineado | PASS |

### Resumen de resultados reportados

| Nivel de verificación | Casos registrados | PASS reportados |
|---|---:|---:|
| Módulos individuales | 125 | 125 |
| Integración (filas de la Tabla 4) | 62 | 62 |
| **Total de casos documentados** | **187** | **187** |

Los totales representan los casos o filas documentados en las matrices, no el número de comparaciones internas de señales ejecutadas por los testbenches. Los resultados PASS proceden del informe del equipo; este README no constituye una nueva ejecución de las simulaciones.

## 7. Alcance y limitaciones

- Se implementan únicamente las once instrucciones descritas; no es una implementación RV32I completa.
- El diseño trabaja con instrucciones de 32 bits y destinos alineados a cuatro bytes. Ante un error de alineamiento, el PC conserva su valor; no se documenta un sistema completo de excepciones.
- La memoria de datos implementa accesos de palabra, no instrucciones de carga y almacenamiento de otros tamaños.
- La verificación documentada corresponde a simulación funcional RTL. El informe no presenta resultados de implementación física, temporización o utilización de recursos.

## 8. Equipo de desarrollo

| Integrante | Rol |
|---|---|
| María Fernanda Morales Calderón | Team Leader |
| Alberto Arce Estrada | Dev1 |
| Krisdel Guido Porras | Dev2 |
| Nathalie Brown Gamboa | Dev3 |
| Andrés Obregón López | Q&C / Documentación |

## 9. Documentación y referencias

- Informe: *Proyecto Final Capitulo 3 Implementación Sistemas Digitales.pdf*, QBits 506, 2 de diciembre de 2026. Arquitectura: págs. 4–14; verificación: págs. 15–19.
- RISC-V International, *The RISC-V Instruction Set Manual, Volume I: Unprivileged Architecture*, versión 20260120, 2026. [Manual](https://docs.riscv.org/reference/isa/unpriv/unpriv-index.html).
- Harris, S. L. y Harris, D., *Digital Design and Computer Architecture: RISC-V Edition*, Morgan Kaufmann, 2021.
- IEEE Std 1800-2023, *IEEE Standard for SystemVerilog — Unified Hardware Design, Specification, and Verification Language*.
- Instituto Tecnológico de Costa Rica, guías del proyecto final EL-3310, capítulos 2 y 3, 2026.

### Notas de documentación

- La Tabla 4 contiene dos filas identificadas como T-42; la segunda corresponde por secuencia a T-43. Se mantienen las 62 filas contabilizadas, sin añadir ni eliminar pruebas.
- El párrafo de multiplexores de la pág. 12 intercambia las denominaciones ALU Src MUX y Result Src MUX. En este README se utilizan las funciones coherentes con el datapath de la Figura 1, la tabla de control de la pág. 8 y la prueba del MUX 3:1 de la pág. 16.
- No se presupone una estructura de carpetas, un simulador específico ni una licencia de distribución, porque el PDF no los establece. Las instrucciones de simulación son orientaciones para reproducir el proyecto con sus archivos originales.
