#pragma once
#include <stdint.h>

// SD81 Booster - Protocolo UART STM32 <-> modulo WiFi (ESP32-C3)
//
// Sincrono peticion/respuesta: el ESP32 pide, el STM32 responde, el ESP32
// no manda la siguiente trama hasta tener respuesta (o timeout + reintento).
//
// Framing:
//   [SOF 0xAA][CMD 1B][LEN 2B LE][PAYLOAD LEN bytes][CRC8 1B]
//
// El CRC8 se calcula sobre CMD+LEN+PAYLOAD (NO incluye el SOF ni el propio
// byte de CRC). Si el CRC no cuadra, el STM32 responde CMD_FRAME_ERROR
// (payload vacio) para que el ESP32 reenvie la misma peticion.
//
// IMPORTANTE: este fichero debe mantenerse IDENTICO en los dos proyectos
// (SD81BoosterV2_039_STM32 y Wifi_module_01) - copiar, no reinventar.

#define WIFI_PROTO_SOF          0xAA
#define WIFI_PROTO_CHUNK_SIZE   256   // tamano de trozo para READ_CHUNK/WRITE_CHUNK
#define WIFI_PROTO_MAX_PATH     128   // longitud maxima de path (incluye '\0' logico, ver LIST_DIR/STAT/etc.)
#define WIFI_PROTO_MAX_SSID     32    // limite estandar 802.11 (uso del lado ESP32 al parsear WIFI.CFG)
#define WIFI_PROTO_MAX_PASS     64    // limite estandar WPA2-PSK ASCII (uso del lado ESP32 al parsear WIFI.CFG)
#define WIFI_PROTO_MAX_NETWORKS 4     // maximo de redes que el ESP32 recuerda al parsear WIFI.CFG (ver mas abajo)

// Puente de red (CMD_NET_POLL). 128 y no 256: la trama lleva los DOS sentidos
// a la vez, y 128+128 mas cabeceras entra en WIFI_PROTO_MAX_FRAME_PAYLOAD sin
// tener que tocarlo (ese define dimensiona buffers fijos en ambos lados).
// A 10 ms de sondeo son 12,8 KB/s por sentido; un BBS a 2400 baudios son 240 B/s.
#define WIFI_PROTO_NET_CHUNK    128

// Depurador (CMD_DBG): la orden y la salida, por trama
#define WIFI_PROTO_DBG_CMD      120
#define WIFI_PROTO_DBG_OUT      240
// Captura de pantalla (CMD_DBG_CAP): trozos del documento, por trama. Peticion:
// op (0 = leer, 1 = empezar), arg (leer: desplazamiento de 16 bits; empezar:
// banderas, bit 0 = con sprites). Respuesta: estado (ST_OK), estado de la
// captura (0 ninguna, 1 en curso, 2 lista, 3 error, 4 el depurador no esta),
// total (16 bits), desplazamiento (16 bits), n, datos
#define WIFI_PROTO_CAP_CHUNK    240
// Teclado virtual (CMD_DBG_KEYS): las 8 filas de la matriz del teclado del ZX81, 5 bits cada una
// (bit 0 = D0, 1 = tecla pulsada). Respuesta: ST_OK

// Raton BLE (CMD_MOUSE): el ESP32 (cliente BLE HID) manda, cada vez que el raton se mueve o cambia un boton, lo ACUMULADO desde la ultima trama.
//   req:  botones(1B: bit0 izq, bit1 der, bit2 centro...), dx(2B LE, con signo), dy(2B LE, con signo), rueda(1B, con signo)   = 6 B
//   resp: status(1B), x(2B LE), y(2B LE), botones(1B)    (la posicion ABSOLUTA que lleva el STM32, ya recortada a la pantalla)
// El STM32 integra dx/dy en una posicion (x, y) con un divisor de sensibilidad y la recorta al rango de la pantalla (ver MOUSE.cpp).
// Los deltas son ACUMULADOS (no el ultimo): si el STM32 tarda en contestar no se pierde movimiento.

// Prueba de latencia del raton (CMD_MOUSE_TEST), solo para medir: el ESP32 manda un informe de raton FALSO a 100 Hz y mide la ida y vuelta.
//   req:  seq(2B LE), botones(1B), dx(2B LE, con signo), dy(2B LE, con signo), reservado(1B)      = 8 B
//   resp: status(1B), seq(2B LE, eco), gap_us(4B LE), proc_us(4B LE)                                = 11 B
//   gap_us  = tiempo entre la vuelta anterior de wifi_handler_poll() y la que ve el SOF: cota superior de lo que la trama esperó
//             en el bufer del UART (es lo que tarda loop() en volver, ver LATSTATS)
//   proc_us = desde que se ve el SOF hasta que se manda la respuesta (incluye recibir el resto de la trama, ~0,1 ms a 921600)

// Control del raton BLE desde el Z80 (CMD_BLE). El STM32 no puede iniciar tramas, asi que la orden del Z80 (comando 77, ops 3 y 4) se queda
// pendiente en el STM32 y el ESP32 la recoge en su siguiente CMD_BLE (cada ~0,5 s, y en cuanto cambia su estado).
//   req:  estado(1B), segundos(1B)
//         estado: bit0 conectado, bit1 emparejando (ventana abierta), bit2 activado, bit3 hay un raton guardado
//         segundos: lo que queda de la ventana de emparejado (0..255)
//   resp: status(1B), orden(1B), argumento(1B)
//         orden: 0 ninguna, 1 pair (argumento = segundos, 0 = los de por defecto), 2 connect, 3 forget, 4 on, 5 off
// La orden se entrega UNA vez (el STM32 la borra al contestar). Pair, connect, forget, on y off son repetibles sin dano.
//
// Ampliacion para teclado y gamepad BLE (claude/planning/teclado_gamepad_plan.md). Compatible en los dos sentidos:
//   req nuevo (9 B): estado y segundos del raton (como arriba), estado y segundos del teclado, estado y segundos del gamepad,
//        clave(3B LE): la clave de 6 cifras que hay que teclear en el teclado para emparejarlo (0 = ninguna)
//        (el estado de cada dispositivo usa los mismos bits; un STM32 viejo solo lee los 2 primeros bytes)
//   resp nueva (4 B): status, orden, argumento, dispositivo(1B: 0 raton, 1 teclado, 2 gamepad)
//        (un ESP32 viejo ignora el 4o byte; un STM32 viejo contesta 3 bytes y el ESP32 nuevo lo toma como dispositivo 0)
//        ordenes nuevas (teclado): 6 modo texto, 7 modo juego, 8 distribucion espanola, 9 distribucion US
//   El STM32 guarda UNA orden pendiente por dispositivo y entrega una por trama.

// Teclado BLE (CMD_KEYB): la matriz del ZX81 ya traducida por el ESP32 (KEYMAP_ZX81), en cuanto cambia y cada 100 ms como latido.
//   req:  filas[8] (5 bits cada una, bit 0 = D0, 1 = pulsada; como CMD_DBG_KEYS), flags(1B: bit0 conectado, bit1 modo juego, bit2 distribucion US)   = 9 B
//   resp: status(1B)
//   El STM32 la suma (OR) a las demas fuentes del teclado virtual y la suelta si pasan 300 ms sin trama.

// Gamepad BLE (CMD_PAD): el estado crudo normalizado, en cuanto cambia y cada 100 ms como latido.
//   req:  botones(2B LE), cruceta(1B), lx, ly, rx, ry (4 x 1B con signo, -127..127, y hacia abajo positivo), lt, rt (2 x 1B, 0..255), flags(1B: bit0 conectado) = 10 B
//         botones: bit0 A (sur), 1 B (este), 2 X (oeste), 3 Y (norte), 4 LB, 5 RB, 6 LT digital, 7 RT digital, 8 SELECT/Back/View,
//                  9 START/Menu, 10 L3, 11 R3, 12 HOME/Guia, 13-15 libres
//         cruceta: bit0 arriba, bit1 abajo, bit2 izquierda, bit3 derecha (el ESP32 convierte el hat 0-7 a estos bits)
//   resp: status(1B)
//   El STM32 lo guarda (comando 78) y, si esta activado, lo convierte a teclas con la configuracion de LOAD *JOY; lo suelta si pasan 300 ms sin trama.

// Tamano maximo de PAYLOAD de una trama (CMD+LEN no cuentan) - dimensiona los buffers
// fijos en ambos lados, deben usar la MISMA constante para no desbordar el lado contrario.
// Margen sobre WIFI_PROTO_CHUNK_SIZE para cabeceras de comando (handle, len, offset, etc.)
#define WIFI_PROTO_MAX_FRAME_PAYLOAD  (WIFI_PROTO_CHUNK_SIZE + 8)

// Comandos (campo CMD de la trama)
enum WifiProtoCmd : uint8_t {
  CMD_FRAME_ERROR  = 0x00,  // reservado: respuesta ante CRC invalido, no es una peticion real
  CMD_PING         = 0x01,
  CMD_LIST_DIR     = 0x02,
  CMD_STAT         = 0x03,
  CMD_READ_OPEN    = 0x04,
  CMD_READ_CHUNK   = 0x05,
  CMD_READ_CLOSE   = 0x06,
  CMD_WRITE_OPEN   = 0x07,
  CMD_WRITE_CHUNK  = 0x08,
  CMD_WRITE_CLOSE  = 0x09,
  CMD_DELETE       = 0x0A,  // fichero O directorio (vacio) - el STM32 decide segun el tipo
  CMD_MKDIR        = 0x0C,
  CMD_SET_TIME     = 0x0D,
  CMD_WRITE_SYNC   = 0x0E,  // fuerza el tamano en disco de un handle abierto SIN cerrarlo
  CMD_NET_POLL     = 0x0F,  // puente de datos de red (BBS/telnet) - ver mas abajo
  CMD_DBG          = 0x10,  // depurador: una orden de la consola y su salida - ver mas abajo
  CMD_DBG_VIEW     = 0x11,  // depurador: un trozo de la vista estructurada - ver mas abajo
  CMD_DBG_KEYS     = 0x13,  // depurador: teclado virtual, la matriz de teclas pulsadas - ver arriba
  CMD_DBG_CAP      = 0x12,  // depurador: la captura de la pantalla del programa - ver arriba (WIFI_PROTO_CAP_CHUNK)
  CMD_MOUSE       = 0x15,  // raton BLE: el ESP32 manda los movimientos y botones, el STM32 acumula la posicion - ver mas abajo
  CMD_MOUSE_TEST  = 0x14,  // prueba sintetica de latencia del raton BLE (planning/raton_bluetooth.md) - ver mas abajo
  CMD_BLE         = 0x16,  // raton BLE: el ESP32 cuenta su estado y recoge la orden pendiente del BASIC/Z80 (emparejar, conectar, olvidar...)
  CMD_KEYB        = 0x17,  // teclado BLE: la matriz del ZX81 ya traducida - ver mas arriba
  CMD_PAD         = 0x18,  // gamepad BLE: botones, cruceta y ejes - ver mas arriba
  // 0x0B (antiguo CMD_GET_WIFI_CFG) retirado - ver nota mas abajo sobre WIFI.CFG
};

// Status - primer byte de payload en casi todas las respuestas
enum WifiProtoStatus : uint8_t {
  ST_OK             = 0x00,
  ST_NOT_FOUND      = 0x01,
  ST_IO_ERROR       = 0x02,
  ST_NO_HANDLE_FREE = 0x03,
  ST_BAD_HANDLE     = 0x04,
};

// Flags de entrada (LIST_DIR) / STAT
#define WIFI_PROTO_FLAG_DIR   0x01

// --- Puente de red: estado de la conexion (byte `status` de NET_POLL) -------
enum WifiProtoNetStatus : uint8_t {
  NET_ST_IDLE       = 0x00,   // sin conexion
  NET_ST_CONNECTING = 0x01,
  NET_ST_CONNECTED  = 0x02,
  NET_ST_ERROR      = 0x03,   // el ultimo intento fallo / la conexion se cayo
};

// Flags de NET_POLL. El bit de secuencia (alternating bit) hace el sondeo
// IDEMPOTENTE, que no es un lujo: wifi_handler_poll() se llama desde loop(),
// asi que mientras el Z80 esta dentro de un comando MCU largo el loop() del
// STM32 no corre, el ESP32 hace timeout y reintenta. Con sondeo cada 10-20 ms
// eso pasa constantemente. El receptor solo consume los datos si el bit
// CAMBIO respecto a la trama anterior, y el emisor no descarta lo suyo hasta
// ver el ack: un reintento repite la trama tal cual, sin duplicar ni perder.
#define WIFI_PROTO_NET_SEQ    0x01   // secuencia de los datos que van EN esta trama
#define WIFI_PROTO_NET_ACK    0x02   // eco de la secuencia recibida en el otro sentido

// --- Formato de payload por comando (referencia) ---------------------------
// PING          req: (vacio)                          resp: fw_version(1B)
// LIST_DIR      req: path(str), start_index(1B)        resp: status,
//                                                       entry_count(1B), has_more(1B),
//                                                       entradas x entry_count:
//                                                         name_len(1B), name(name_len),
//                                                         size(4B LE), flags(1B)
// STAT          req: path(str)                         resp: status, size(4B LE), flags(1B)
// READ_OPEN     req: path(str)                         resp: status, handle(1B), file_size(4B LE)
// READ_CHUNK    req: handle(1B), offset(4B LE)          resp: status, len(2B LE), data(len), eof(1B)
// READ_CLOSE    req: handle(1B)                         resp: status
// WRITE_OPEN    req: path(str)                          resp: status, handle(1B)
// WRITE_CHUNK   req: handle(1B), len(2B LE), data(len)  resp: status   (ack por trozo)
// WRITE_CLOSE   req: handle(1B)                         resp: status, total_bytes(4B LE)
// DELETE        req: path(str)                          resp: status
//                                                        (si path es un directorio, debe
//                                                        estar VACIO - equivale a rmdir, no
//                                                        borrado recursivo)
// MKDIR         req: path(str)                          resp: status
// SET_TIME      req: year(1B, 2 digitos, 0-99),          resp: status
//               month(1B, 1-12), day(1B, 1-31),
//               hour(1B, 0-23), minute(1B, 0-59),
//               second(1B, 0-59)
//               (hora local ya calculada por el ESP32 - offset UTC + DST
//               aplicados alli, el STM32 solo ajusta su RTC tal cual)
// WRITE_SYNC    req: handle(1B)                         resp: status
//               (fuerza el tamano/contenido en disco de un handle que se
//               mantiene abierto mucho tiempo sin cerrarlo - WRITE_CHUNK
//               por si solo NO actualiza el tamano visible del fichero
//               hasta el WRITE_CLOSE; util para logs u otros escritores de
//               larga duracion que quieren que el fichero sea legible por
//               otros antes de terminar)
//
// NET_POLL      req: flags(1B), len(1B), data(len)      resp: status(1B), flags(1B),
//                    (lo que va del socket al Z80)             rx_free(1B), len(1B), data(len)
//                                                              (lo que va del Z80 al socket)
//               flags: bit0 = secuencia de los datos de ESTA trama,
//                      bit1 = ack de la secuencia recibida del otro lado.
//               rx_free: hueco libre en el buffer de entrada del STM32, en
//                      trozos de 16 bytes (control de flujo por credito: el
//                      ESP32 nunca manda mas de lo que cabe; sin esto, un Z80
//                      que no lee a tiempo pierde datos en silencio).
//               len <= WIFI_PROTO_NET_CHUNK en los dos sentidos.
//
//               Este comando es el UNICO que el ESP32 manda de forma
//               PERIODICA aunque no tenga nada que decir (~250 ms en reposo,
//               ~10-20 ms con conexion abierta). Hace falta porque el STM32
//               no puede iniciar tramas: es la unica via por la que sale lo
//               que el Z80 escribe, incluido el propio "ATDT host:puerto" del
//               intérprete de modem. La cadencia en reposo se mantiene baja a
//               proposito: el loop() del STM32 lo comparte con el AY, la voz y
//               el WAV.
//
//               El STM32 NO interpreta nada de lo que pasa por aqui: solo son
//               dos buffers circulares. Socket, destino y comandos AT viven en
//               el ESP32.
//
// DBG           req: id(1B), seq(4B LE), cmd_len(1B), cmd(cmd_len, <= 120)
//               resp: status(1B), state(1B), from(4B LE), view_ver(2B LE), len(2B LE),
//                     data(len, <= 240)
//               La consola del depurador (DEBUGGER.cpp) desde la web. cmd es
//               una orden como las de la consola USB ("s", "d 4000"...); se
//               ejecuta si id no es 0 y no es el de la anterior (un
//               reintento no la repite). Lo que escribe el depurador va a un
//               anillo de 4 KB con un contador que solo crece: seq es por
//               donde va el ESP32; vuelve lo que haya desde ahi (o desde el
//               mas antiguo que quede: from > seq, se ha perdido algo).
//               Siguiente seq = from + len. state: bit 0 monitor cargado,
//               1 parado, 2 pantalla del depurador puesta, 3 historial
//               (tron), 4 traza lenta en curso, 5 snapshot o carga en curso.
//               La pagina lo sondea mientras esta abierta. view_ver: la
//               version de la vista estructurada (cambia al recomponerla).
//               Una orden que empieza por @ es de la vista (@d dir, @d,
//               @m dir) y no va al terminal.
//
// DBG_VIEW      req: part(1B)                          resp: status(1B), ver(2B LE),
//                                                            total(2B LE), len(1B), data(len)
//               La vista estructurada (lineas de texto, ver DEBUGGER.cpp),
//               en trozos de WIFI_PROTO_DBG_OUT: el trozo part. Si ver cambia
//               entre trozos, se vuelve a empezar.
//
// "path(str)": length-prefixed, 1 byte de longitud + bytes UTF-8/ASCII (NO terminador nulo
// en el cable), maximo WIFI_PROTO_MAX_PATH-1 bytes de nombre.
//
// Todas las peticiones las inicia SIEMPRE el ESP32 - el STM32 nunca manda una trama sin
// que se la hayan pedido, para no necesitar arbitraje en el UART.
//
// --- Configuracion WiFi (/SYS/WIFI.CFG) -------------------------------------
// NO hay comando dedicado para esto (hubo uno, CMD_GET_WIFI_CFG, retirado por un bug de
// concurrencia SD dificil de depurar - ver memoria del proyecto). El STM32 no sabe nada
// de "redes WiFi": /SYS/WIFI.CFG es un fichero de texto mas, servido por los comandos
// genericos READ_OPEN/READ_CHUNK/READ_CLOSE ya existentes (los mismos que usan la
// descarga y la actualizacion de firmware). El ESP32 lo descarga entero al arrancar y lo
// interpreta el mismo: pares de lineas de texto SSID/password, repetidos uno tras otro
// para soportar varias redes (prueba cada una en orden hasta conectar), ej:
//   CasaWifi
//   passwordcasa
//   TrabajoWifi
//   passwordtrabajo
// WIFI_PROTO_MAX_NETWORKS/MAX_SSID/MAX_PASS son limites de parseo del lado ESP32
// unicamente - el STM32 ni los conoce ni los necesita.
//
// --- Sincronizacion horaria NTP (/SYS/NTP.CFG) ------------------------------
// Mismo patron que WIFI.CFG: no hay comando de lectura dedicado, el ESP32
// descarga /SYS/NTP.CFG via READ_OPEN/READ_CHUNK/READ_CLOSE y lo interpreta
// el mismo. Formato clave=valor, una por linea:
//   SERVER=pool.ntp.org
//   MODE=SERVER
//   UTCOFFSET=1
//   DST=1
// SERVER: host del servidor NTP. MODE=LOCAL desactiva la sincronizacion por
// completo (o si el fichero no existe/no se puede leer - comportamiento por
// defecto, no rompe nada para quien no lo configure). UTCOFFSET: horas
// enteras respecto a UTC (puede ser negativo). DST: 0/1, suma +1h extra en
// horario de verano - interruptor manual, el usuario lo cambia el mismo dos
// veces al ano, no hay deteccion automatica de DST/zona horaria.
//
// Cuando MODE=SERVER y consigue conectar al servidor NTP, el ESP32 calcula
// la hora local final (UTC + UTCOFFSET + DST) y se la envia al STM32 con
// CMD_SET_TIME - UNA sola vez, justo despues de conectar al WiFi (el RTC con
// bateria del STM32 ya mantiene bien la hora entre medias, no hace falta
// resincronizar periodicamente). Si no hay Internet o el fichero dice
// MODE=LOCAL, simplemente no se manda CMD_SET_TIME y el RTC sigue con lo que
// ya tenia.

// CRC8 (poli 0x07, sin reflejar, init 0x00) - identico en ambos lados
static inline uint8_t wifi_proto_crc8(const uint8_t* data, uint16_t len) {
  uint8_t crc = 0x00;
  for (uint16_t i = 0; i < len; i++) {
    crc ^= data[i];
    for (uint8_t b = 0; b < 8; b++) {
      crc = (crc & 0x80) ? (uint8_t)((crc << 1) ^ 0x07) : (uint8_t)(crc << 1);
    }
  }
  return crc;
}
