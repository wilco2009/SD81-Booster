`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date:    23:01:17 12/26/2022 
// Design Name: 
// Module Name:    SD81 
// Project Name: 
// Target Devices: 
// Tool versions: 
// Description: 
//
// Dependencies: 
//
// Revision: 
// Revision 0.01 - File Created
// Additional Comments: 
//
//////////////////////////////////////////////////////////////////////////////////
module SD81(
	 // Z80 Addr lines
	 input wire A0,
    input wire A1,
    input wire A2,
    input wire A3,
    input wire A4,
    input wire A5,
    input wire A6,
    input wire A7,
    input wire A8,
    input wire A9,
    input wire A10,
    input wire A11,
    input wire A12,
    input wire A13,
    input wire A14,
    input wire A15,
	 // Memory Addr lines
	 inout wire A0x,
    inout wire A1x,
    inout wire A2x,
    inout wire A3x,
    inout wire A4x,
    inout wire A5x,
    inout wire A6x,
    inout wire A7x,
    inout wire A8x,
    inout wire A9x,
    inout wire A10x,
    inout wire A11x,
    inout wire A12x,
    inout wire A13x,
    inout wire A14x,
    inout wire A15x,
    inout wire A16x,
    inout wire A17x,
    inout wire A18x,
    inout wire nWRx,
	 // DATA BUS
	 inout wire D0,		
	 inout wire D1,
	 inout wire D2,
	 inout wire D3,
	 inout wire D4,
	 inout wire D5,
	 inout wire D6,
	 inout wire D7,
	 // OTHER Z80 SIGNALS
	 input wire nCLOCK,
    input wire nIORQ,
    input wire nRD,
    input wire nWR,
    input wire nMREQ,
    input wire nM1,
    input wire nRFSH,
	 input wire nRESET,
	 inout wire nHALT,
	 output wire nBUSRQ,
	 output wire nBUSAK,
	 
	 output wire B0,
	 output wire B1,
	 output wire B2,
	 output wire B3,
	 output wire B4,
	 output wire B5,
	 output wire B6,
	 output wire B7,
	 input wire nOE_OL,
	 
	 input wire O0,
	 input wire O1,
	 input wire O2,
	 input wire O3,
	 input wire O4,
	 input wire O5,
	 input wire O6,
	 input wire O7,
	 
	 // VIDEO SIGNALS
	 output wire VRED,
	 output wire VGREEN,
	 output wire VBLUE,
	 output wire BRIGHT,
	 output wire CSYNC,
	 
	 // COMMS SIGNALS
    output wire GET_CTRL_REG,		// New control info ready on latch
    input wire nRST_CTRL_REG,		// Ctrl info readed 
    output wire GET_DATA_REG,		// New data ready on latch
    input wire nRST_DATA_REG,		// Data readed
    input wire CTRL_CLK,				// Output Enable CTRL Clock Latch
//	 input LE_IL,
//    output nMEM_CE,			// Chip Enable External MEM
	 output wire nMEM_OE,				// Output Enable External MEM
//    output RAMCS,				// Output Enable RAMCS latch
//    output ROMCS,				// Output Enable ROMCS latch
	 input wire nMEM_OEm,				// nMEMOE signal from microcontroler (conectar directamente en la siguiente version)
	 input wire CFG_RESET,
	 input wire CFG_CLK,
	 input wire CFG_DATA,
	 input wire UP,
	 input wire DOWN,
	 input wire LEFT,
	 input wire RIGHT,
	 input wire FIRE,
	 
	 output wire BCK,
	 output wire DIN,
	 output wire LRCK,
	 output wire DEBUG_RDY,
	 input wire MICRO_DB_CLK,
	 input wire SPARE0,
	 
	 input wire CLK100
	 
//	 output FLASH_SCLK,
//	 output FLASH_MISO,
//	 output FLASH_MOSI,
//	 output FLASH_CS
	 
    );
	 
		parameter CMD_BITS = 4;
		parameter MAX_CFG = 29+CMD_BITS;
	wire CLK104;
	clk104 clk104inst(
		.CLK_IN1  (CLK100), 
		.CLK_OUT1 (CLK104),              
		.RESET    (1'b0) 
//		.LOCKED   (locked_clk104)
    );
	 
	reg data_dir;	
	reg old_nCLOCK = 0;	
	wire newCLK6_5;
	wire newCLK3_25;
	assign nBUSRQ = GET_DATA_REG;
	assign nBUSAK = CTRL_CLK;
	
	wire SEL_SPI_FLASH = nRST_CTRL_REG;			// alternative use while RESET 
	

	wire clkflange = nCLOCK && ~old_nCLOCK;
	reg [5:0] pulse_cnt = 0;
	always @(posedge CLK104) begin
		old_nCLOCK <= nCLOCK;
		if (clkflange) pulse_cnt <= 0;
		else pulse_cnt<= pulse_cnt + 1;
//		if (~pulse_cnt[4]) newCLK <= 1'b1;
//		else newCLK <= 1'b0;
	end

	assign newCLK6_5 = pulse_cnt[4];
	assign newCLK3_25 = pulse_cnt[5];
		
	reg FULL_PAGING = 0;
	wire clk6_5;// = ~nclk6_5;
	// nMODE48K=1 ->32K mode - nMODE48K==0 -> 48/56K mode
	reg nMODE48K = 1'b0;		// initially enabled
	reg EN_MC45 = 1'b0;	// initially disabled
	reg sfast_mode_en  = 1'b0; 
	reg SEL_128CHARS = 1'b0;
	// 256 caracteres definibles, solo Superfast texto: char_latch_fast[6] no
	// se usa para nada en ese modo (el "isborder" por HALT que consume ese
	// bit en nativo es una rama de codigo totalmente distinta, ver
	// ishalt_delayed <= char_latch[6] mas abajo), asi que junto a bit 7 dan
	// 2 bits de seleccion -> 4 grupos de 64 = 256. Tiene prioridad sobre
	// SEL_128CHARS (ver scan_addr); Cmd64C/Cmd128C la apagan al activarse.
	reg SEL_256CHARS = 1'b0;
	// LOAD *ROMLOCK: algunos programas antiguos escriben en direcciones del
	// bloque 0 (2041-2062, 2090-2098, sprites) creyendo que no pasa nada
	// porque "es ROM" -- pero aqui SI pasa algo, son los puertos de
	// configuracion de este interface. Con PORTS_LOCKED=1, esas escrituras
	// vuelven a no tener ningun efecto, como en una ROM real. Se controla
	// solo por el canal MCU->FPGA (comm_cmd 7), nunca por el bus del Z80,
	// para que ningun programa pueda activarlo/desactivarlo sin querer.
	reg PORTS_LOCKED = 1'b0;


	reg [15:0] DFILE = 16'd0;
	reg [15:0] FRAMES = 16'd0;
	wire [15:0] DFILE_addr = 16'd16396;
	reg [15:0] HFILE = 16'd0;
	reg sfHR_en = 1'b0;
	wire cs_SPULA = sfSP_en && (nIORQ==1'b0) && (nWR==1'b0) && (Addr[7:0]==8'hfb); // Spectrum mode ULA port is here FBh (zxprinter port)
	reg sfSP_en = 1'b0;
	// PRUEBA: Superfast texto ancho (POKE 2045,173 / 174).
	// Color: los dos modos de Chroma funcionan. El 0 (por codigo de
	// caracter) no necesitaba nada, porque no depende de la geometria de
	// pantalla; el 1 (por posicion) reutiliza char_addr_80 -- ver
	// attr_addr_m1. Sin fila del hueco de scroll fino y sin sprites
	// comprobados en este modo todavia.
	// sf80_en    = modo ancho activo (pixel_clk a 13MHz, sync adelantado,
	//              ventana de 568 ciclos). Comun a los dos submodos.
	// sf80_char7 = caracteres de 7 pixeles -> 80 columnas (POKE 2045,174).
	//              Con 0, caracteres de 8 pixeles -> 70 columnas (173).
	//              80*7 = 70*8, asi que los dos ocupan el mismo ancho fisico
	//              y comparten la calibracion de SCR_START_X_80/shift/trim.
	reg sf80_en = 1'b0;
	// Modo 160x100 a 8 bpp con paleta y PDM (POKE 2045,175): usa la temporizacion de 80 columnas (sf80_en = 1)
	reg sf160_en = 1'b0;
	reg sf160_4bpp = 1'b0;		// POKE 2045,176: el mismo modo a 160x200 con 4 bits por pixel (solo cuenta con sf160_en)
	reg sf80_char7 = 1'b0;
	// Colgado de sf80_en para que al salir del modo ancho por cualquier via
	// (reset u otro POKE 2045) no haga falta apagar sf80_char7 en cada rama.
	wire char7_en = sf80_en & sf80_char7;
	reg [2:0] sp_border = 3'd7;

	// ----------------------------------------------------------------
	// DOUBLE BUFFER (present-blit) — POKE 2057
	//   POKE 2057,168+blk (10101BBB) -> enable AUTO (con blit), front = bloque BBB
	//   POKE 2057,200+blk (11001BBB) -> enable MANUAL (sin blit), front = bloque BBB
	//   POKE 2057,85                 -> disable
	// El video (Spectrum/HiRes) lee siempre el bloque front (BRAM privada,
	// enmascarada de escrituras CPU). En modo AUTO, en cada blanking una FSM
	// copia el bloque shadow (HFILE) -> front dentro de la BRAM: la pantalla
	// muestra siempre el snapshot del ultimo VSYNC (sin tearing, una sola
	// superficie de dibujo, mas simple para el Z80 pero con coste del blit).
	// En modo MANUAL no hay copia automatica: el Z80 escribe el frame entero
	// directamente en el bloque que en cada momento NO es front (el otro
	// bloque real, no HFILE) y solo conmuta front_blk tras cada VSYNC — sin
	// coste de copia, pero el redibujado completo corre por cuenta del Z80.
	// La mascara de escritura (dbuf_wr_mask) protege igual en ambos modos al
	// bloque actualmente front frente a escrituras CPU.
	// ----------------------------------------------------------------
	reg dbuf_en = 1'b0;
	reg [2:0] front_blk = 3'd5;
	reg auto_blit_en = 1'b0;		// 1=modo AUTO (blit automatico), 0=modo MANUAL

	// ----------------------------------------------------------------
	// WRX en los segundos 8KB — POKE 2058
	//   POKE 2058,170 -> ON: durante el refresh con A13=1 (I en $20-$3F) la
	//                    direccion I*256+R pasa TAL CUAL a la SRAM (RAM plana
	//                    en 8-16K, como un ZX81 con ampliacion en esa zona).
	//   POKE 2058,85  -> OFF (defecto): comportamiento actual, esa region se
	//                    trata como generador de caracteres en RAM (chr RAM).
	// Un ZX81 real con RAM en 8-16K hace WRX; uno con placa de chargen hace
	// tabla — son dos hardwares distintos sobre la misma region y no es
	// autodetectable: el propio emulador tambien lo pide como opcion (WRX +
	// RAM 8-16K). Ejemplo que lo necesita: Hi-res Chess de Psion (I=$2xxx).
	// ----------------------------------------------------------------
	reg wrx_en = 1'b0;
	reg blit_run = 1'b0;
	reg blit_phase = 1'b0;
	reg [12:0] blit_cnt = 13'd0;
	reg old_blit_start = 1'b0;
	wire [2:0] vpage = dbuf_en ? front_blk : HFILE[15:13];
	reg blit_hold = 1'b0;			// el blit espera a que acabe el motor de scroll
	// --- motor de movimiento del scroll (scroll_motor.v, claude/planning/scroll_hardware.md) ---
	wire [2:0] scr_cmd;				// orden (registro 9 del puerto $3FEF, dominio del Z80)
	wire scr_cmd_tog;				// cambia con cada orden aceptada
	wire mot_tstart;				// copia de scr_cmd_tog cuando el motor acepta la orden (pendiente -> en marcha)
	wire mot_tdone;					// ... y cuando acaba
	wire mot_run, mot_we, mot_done, mot_go;
	wire [4:0] scr_reg_top;			// region vertical (registros 10 y 11): la usan el video y el motor
	wire [4:0] scr_reg_bot;
	wire [15:0] mot_addr;
	wire [7:0] mot_wdata;
	wire [15:0] FRAMES_addr = 16'd16436;
	wire lFRAMES_read = (nMREQ==0) && (nRD==0) && (Addr==FRAMES_addr) && (sfast_mode_en==1) && (sfSP_en==0) && !block0Writable;
	wire hFRAMES_read = (nMREQ==0) && (nRD==0) && (Addr==FRAMES_addr+1) && (sfast_mode_en==1) && (sfSP_en==0) && !block0Writable;
	wire micro_wr = ~nRESET & ~nWRx; 
	wire micro_rd = ~nRESET & nWRx; 
	wire [15:0] Addr = {A15,A14,A13,A12,A11,A10,A9,A8,A7,A6,A5,A4,A3,A2,A1,A0};
	wire [15:0] Addrx = {A15x,A14x,A13x,A12x,A11x,A10x,A9x,A8x,A7x,A6x,A5x,A4x,A3x,A2x,A1x,A0x};
	wire [7:0] data = {D7,D6,D5,D4,D3,D2,D1,D0};
	wire pixel_clk = clk6_5;
		
	// Ensanchado a 10 bits para la PRUEBA de 80 columnas (necesita contar
	// hasta 827, no cabe en 9 bits). Sin efecto en los modos existentes,
	// que siguen usando valores muy por debajo de 511.
	reg [9:0] pixel_cnt = 0;
	// Ensanchado a 9 bits (antes [8:1]=8 bits) para llegar a la PRUEBA de
	// 80 columnas; sin efecto en los modos existentes (bit extra siempre 0).
	wire [8:0] HSYNCcnt = pixel_cnt[9:1];
	reg [7:0] shift_register_fast_debug;
	reg [15:0] shift_register_fast_addr_debug;
	reg [7:0] char_latch_fast_debug;
	reg [15:0] char_latch_fast_addr_debug;
	reg [7:0] attr_latch_fast_debug;
	reg [15:0] attr_latch_fast_addr_debug;
	reg [7:0] debug_data = 0;
	reg [7:0] debug_rdy_delayed = 0;
	
	reg [7:0] debug_param1 = 0;
	reg [7:0] debug_param2 = 0;
	reg [7:0] debug_param3 = 0;
	reg [7:0] debug_param4 = 0;
	wire debug_rdy_long;
	wire debug_mode;
	reg debug_capture_done;
	wire debug_capture_start;
	reg debug_capture_mode = 0;
	reg [7:0] debug_capture_command = 0;
	reg [7:0] debug_capture_value = 0;
	reg [7:0] debug_capture_param = 0;

	wire [2:0] col_cnt = {pixel_cnt+(pixel_cnt>31)}[2:0];
	reg forced_NOP_cycle=0;
	wire inverse_video;
	assign inverse_video = 1'b0;
	reg [7:0] shift_register;
	reg serial_output = 0;
	reg serial_output_fast = 0;
	reg old_load_enable = 0;
	reg old_load_enable_fast = 0;
	reg [7:0] char_latch = 0;			
	reg [7:0] char_latch_fast = 0;			
	reg [8:0] line_cnt = 0;
	
	
	wire char_latch_enable = ~nMREQ & nRFSH;
	wire forced_NOP_start = (~D6 & A15 & nHALT);
	wire NOP_en = forced_NOP_cycle & m1cycle_delayed;
	
	reg nQS_en = 1'b1; // initially QS interface disabled // test_NMI;
	
	reg block0Writable = 1'b0;

	// Depurador por hardware (ver sim_int.v y claude/planning/hw_debugger_plan.md)
	reg dbg_loaded = 1'b0;		// orden 9 del MCU: monitor cargado en la pagina 63 (y depurador armado)
	reg dbg_pause_tgl = 1'b0;	// orden 8 del MCU: pausa (la FPGA reacciona al cambio)
	wire dbg_win;				// el bloque 1 lleva la pagina 63 (ventana del monitor)
	wire dbg_mon;				// el monitor esta activo
	wire seg_en;				// segmentacion activa (registro 12 de $3FEF)
	wire seg_opnd, seg_stk, seg_rmw;	// seg_tracker
	wire dbg_bram_rd;			// IN del indice 2 de $3FEF: el puerto A de la BRAM lee en dbg_bram_ptr
	wire dbg_bram_wr;			// OUT del registro 7 de $3FEF: el puerto A de la BRAM escribe en dbg_bram_ptr
	wire [15:0] dbg_bram_ptr;
	wire [7:0] ay_sel_o[0:1];	// registro elegido de cada AY (indices 4/5 de $3FEF; ver los AY mas abajo)
	reg dbg_poke = 1'b0;		// orden 10 del MCU: el monitor escribe como el programa (carga de snapshots)
	reg dbg_dirty_clr = 1'b0;	// orden 11 del MCU: borrar las paginas escritas (mientras este a 1)
	reg dbg_trace = 1'b0;		// orden 12 del MCU: la traza (sim_int / trace_wr)
	wire [7:0] cfg_raw;			// byte bajo del registro de desplazamiento de configuracion (indice 14 de $3FEF)
	wire tr_skip;				// la M1 no se apunta: video (NOP forzado) o HALT (mas abajo, junto a MC45)
	wire tr_go;
	wire [15:0] tr_pc;
	wire [9:0] tr_ptr;
	wire tr_we;
	wire [15:0] tr_waddr;
	wire [7:0] tr_wdata;
	wire [5:0] sram_page;		// la pagina de la SRAM del acceso de ahora (ver mas abajo)
	// Mientras el monitor esta activo el bloque 0 se comporta como RAM, igual
	// que con POKE 2056 en CP/M: se puede escribir (breakpoints por software
	// en la ROM) y sus escrituras no disparan los registros de POKE. Con la
	// orden 10 (dbg_poke) el monitor escribe como el programa: el bloque 0
	// protegido, los POKEs disparan sus registros y se copia a la BRAM.
	wire dbg_mon_ram = dbg_mon & ~dbg_poke;
	// CP/M (POKE 2056) pone el bloque 0 en RAM, pero con la orden 10 el monitor escribe como el programa
	// antes de POKE 2056: ROM protegida y los POKEs de control activos. Sin esto, los POKEs de la pantalla
	// del depurador (2045, 2096-2098...) y los de la carga de un snapshot iban a la RAM de CP/M en vez de a
	// los registros.
	wire blk0_w_eff = block0Writable & ~dbg_poke;
	wire blk0_ram = blk0_w_eff | dbg_mon_ram;
	
		 
// ***************************************************
//      CLOCK GENERATION
// **************************************************
		wire clk_26;
		// Wires para conectar los DCMs y las señales de control
		wire clk_intermediate_13mhz; // Salida del primer DCM, entrada del segundo
		wire locked_stage1;
		wire locked_stage2;
		wire system_reset_n; // Señal de reset activa a nivel bajo

		// El reset del sistema se libera (pasa a '1') solo cuando AMBOS DCMs están estables
		assign system_reset_n = locked_stage1 & locked_stage2;
    //================================================================
    // ETAPA 1: DCM "Booster" para pasar de 3.25MHz a 13MHz
    // Instanciación manual de un DCM_SP
    //================================================================
    DCM_SP dcm_booster_inst (
        // Salidas
        .CLKFX     (clk_intermediate_13mhz), // Salida de 13 MHz
        .LOCKED    (locked_stage1),
        // Salidas no utilizadas
        .CLK0      (),
        .CLK180    (),
        .CLK270    (),
        .CLK2X     (),
        .CLK2X180  (),
        .CLK90     (),
        .CLKDV     (),
        .PSDONE    (),
        // Entradas
        .CLKIN     (nCLOCK),
        .CLKFB     (1'b0), // Feedback no necesario para síntesis de frecuencia simple
        .PSCLK     (1'b0),
        .PSEN      (1'b0),
        .PSINCDEC  (1'b0),
        .RST       (1'b0)  // reset global
    );
    // Definición de parámetros para el DCM_SP

    defparam dcm_booster_inst.CLKFX_DIVIDE    = 1;       // Divisor de la salida CLKFX
    defparam dcm_booster_inst.CLKFX_MULTIPLY  = 4;       // Multiplicador (3.25 * 4 = 13 MHz)
    defparam dcm_booster_inst.CLKIN_PERIOD    = 307.692; // Período de entrada en ns (1 / 3.25e6 * 1e9)
    //================================================================
    // ETAPA 2: DCM generado por el Wizard para pasar de 13MHz a 26MHz
    //================================================================
    wire system_clk;
    clk26 dcm_final_inst (
		.CLK_IN1  (clk_intermediate_13mhz), // Conecta la salida del primer DCM aquí
		.CLK_OUT1 (system_clk),              // Tu reloj final de 26 MHz
		.RESET    (1'b0), 
		.LOCKED   (locked_stage2)
    );
	 
	 
//	 reg [2:0] cnt26 = 3'b000;
	 reg [25:0] cnt26 = 0;
	 
	 always@(posedge system_clk) begin
			cnt26 <= cnt26+1'b1;
	 end
	 // PRUEBA 80 columnas: a 13MHz (cnt26[0]) en vez de 6.5MHz (cnt26[1]).
	 // Cambia de fase una vez al activar/desactivar el modo (sf80_en
	 // cambia con la escritura de la CPU, no con system_clk) -- aceptable
	 // para esta prueba, no para produccion.
	 assign clk6_5 = sf80_en ? cnt26[0] : cnt26[1];
	 
//	 wire iclock = ~cnt26[2];
//	 wire iclock = ~newCLK3_25;
	 wire iclock = nCLOCK;

	 
	wire flassing_period = cnt26[23]==1;	
//// ***************************************************
////		CHROMA 81 INTERFACE
//// ***************************************************
/*
Port $7FEF (01111111 11101111) - OUT:

+---+---+---+---+---+---+---+---+
| 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
+---+---+---+---+---+---+---+---+
  |   |   |   |   |   |   |   |
  |   |   |   |   |   +---+---+-------- Border colour (format: GRB).
  |   |   |   |   +-------------------- Border colour bright bit.
  |   |   |   +------------------------ Mode (0=Character code, 1=Attribute file).
  |   |   +---------------------------- 1=Enable colour mode.
  +---+-------------------------------- Reserved for future use (always set to 0).
Port $7FEF (01111111 11101111) - IN:

+---+---+---+---+---+---+---+---+
| 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
+---+---+---+---+---+---+---+---+
  |   |   |   |   |   |   |   |
  |   |   |   +---+---+---+---+-------- X=Not used (reserved for future use).
  |   |   +---------------------------- 0=Colour modes available, allways 0is set to ON.
  +---+-------------------------------- X=Not used (reserved for future use).	reg [7:0] attr_latch = 8'b11111100;
*/
	reg [7:0] attr_latch = 8'b11111100;
	reg [7:0] attr_latch_fast = 8'b11111100;
	wire [3:0] ink_active; // = 4'b1100;
	wire [3:0] paper_active; // = 4'b1111;
	reg [7:0] chroma_mode_reg = 8'b00101100;
	wire [3:0] border_color = chroma_mode_reg[3:0];
	wire color_mode = chroma_mode_reg[4];
	wire color_enable = chroma_mode_reg[5];
	
	// ------------------------------------------------------------------
	// CAPTURA DE ESCRITURAS DEL Z80 (POKEs de configuracion y puertos OUT)
	//
	// Todas se muestrean de forma SINCRONA en el flanco de SUBIDA del reloj
	// del Z80 (negedge iclock, iclock = nCLOCK invertido):
	//   - escritura en memoria (POKE): el unico flanco de subida con MREQ y
	//     WR bajos es el de T3 -- direccion estable desde T1, dato desde
	//     T1/T2, lejos de cualquier transicion;
	//   - escritura de E/S (OUT): TW y T3, las dos con el mismo dato.
	// Antes cada registro usaba su propia condicion combinacional como reloj
	// (always @(posedge xxx_wr)): se capturaba en el instante en que bajaba
	// /WR (dato quiza aun asentandose en el lado FPGA), y cualquier rebote o
	// glitch en /WR, /MREQ, /IORQ o las direcciones generaba flancos de mas
	// con datos transitorios. En el ZX81 caia del lado bueno por casualidad;
	// en un TS1500 (otra carga/forma del bus) se perdian o corrompian POKEs
	// de sprites, del mapper, de Superfast... (Mario sin sprites, CP/M+ sin
	// arrancar). Misma familia que la carrera del NOP forzado (ver
	// forced_NOP_cycle).
	// ------------------------------------------------------------------
	wire chroma_mode_wr = ~nIOWR & (Addr==16'h7FEF);
	wire chroma_mode_rd = ~nIORD & (Addr==16'h7FEF);
	always@(negedge iclock or negedge nRESET)
	begin
		if (nRESET==0) begin
			chroma_mode_reg <= 8'b00001100;
		end else if (chroma_mode_wr) begin
			chroma_mode_reg <= data;
		end
	end
	
	reg [7:0] border_char[0:7];
	initial begin
		 border_char[0] = 8'b00000000;
		 border_char[1] = 8'b00000000;
		 border_char[2] = 8'b00000000;
		 border_char[3] = 8'b00000000;
		 border_char[4] = 8'b00000000;
		 border_char[5] = 8'b00000000;
		 border_char[6] = 8'b00000000;
		 border_char[7] = 8'b00000000;
	end
	reg [3:0] border_ink = 4'b0000;
	reg bpattern_en = 1'b0;
	reg [2:0] border_pixel_cnt = 3'b000;

	wire poke_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr >= 16'd2041) && (Addr < 16'd2059);

	always@(negedge nMREQ)
		if (~nRFSH) ROMTABLE[15:8] = Addr[15:8];
	
	always@(negedge iclock or negedge nRESET) begin
		if (nRESET == 1'b0) begin
			border_char[0] <= 8'b00000000;
			border_char[1] <= 8'b00111100;
			border_char[2] <= 8'b01000010;
			border_char[3] <= 8'b01000010;
			border_char[4] <= 8'b01111110;
			border_char[5] <= 8'b01000010;
			border_char[6] <= 8'b01000010;
			border_char[7] <= 8'b00000000;
			bpattern_en <= 1'b0;
			border_ink <= 4'b1111;
			sfast_mode_en <= 1'b0;
			sfHR_en <= 1'b0;
			sfSP_en <= 1'b0;
			sf80_en <= 1'b0;
			sf160_en <= 1'b0;
			sf160_4bpp <= 1'b0;
			block0Writable <= 1'b0;		// reset: bloque 0 protegido (ROM)
			wrx_en <= 1'b0;
		end else if (poke_wr) begin
			// POKE 2041,ROMTABLE_low	-> set low part of ROMTABLE addr
			// POKE 2042,ROMTABLE_high	-> set high part of ROMTABLE addr
			// POKE 2043,HFILE_low		-> set low part of HFILE addr
			// POKE 2044,HFILE_high		-> set high part of HFILE addr
			// POKE 2045,170 				-> enable super fast text mode
			// POKE 2045,171 				-> enable super fast HiRes native mode
			// POKE 2045,172 				-> enable super fast HiRes spectrum mode
			// POKE 2045,85				-> disable super fast mode
			// POKE 2046,border_attr	-> change attributes for border 
			// POKE 2047,170 				-> enable border pattern
			// POKE 2047,85				-> disable border pattern
			// POKE 2048..2055			-> define border pattern (8 bytes)
//			if (Addr == 16'd2041) ROMTABLE[7:0] = data;
//			if (Addr == 16'd2042) ROMTABLE[15:8] = data;
			if (Addr == 16'd2043) HFILE[7:0] <= data;
			if (Addr == 16'd2044) HFILE[15:8] <= data;
			if ((Addr == 16'd2045) && (data==8'd170)) begin
				sfast_mode_en <= 1'b1;
				sfHR_en <= 1'b0;
				sfSP_en <= 1'b0;
				sf80_en <= 1'b0;
				sf160_en <= 1'b0;
			end;
			if ((Addr == 16'd2045) && (data==8'd171)) begin
				sfast_mode_en <= 1'b1;
				sfHR_en <= 1'b1;
				sfSP_en <= 1'b0;
				sf80_en <= 1'b0;
				sf160_en <= 1'b0;
			end
			if ((Addr == 16'd2045) && (data==8'd172)) begin
				sfast_mode_en <= 1'b1;
				sfSP_en <= 1'b1;
				sfHR_en <= 1'b0;
				sf80_en <= 1'b0;
				sf160_en <= 1'b0;
			end
			// POKE 2045,173 -> PRUEBA: super fast texto ancho, 70 columnas
			// de 8 pixeles
			if ((Addr == 16'd2045) && (data==8'd173)) begin
				sfast_mode_en <= 1'b1;
				sfHR_en <= 1'b0;
				sfSP_en <= 1'b0;
				sf80_en <= 1'b1;
				sf160_en <= 1'b0;
				sf80_char7 <= 1'b0;
			end
			// POKE 2045,174 -> PRUEBA: super fast texto ancho, 80 columnas
			// de 7 pixeles. Misma temporizacion que el de 173 (80*7 = 70*8),
			// solo cambia la cadencia y el paso de fila.
			if ((Addr == 16'd2045) && (data==8'd174)) begin
				sfast_mode_en <= 1'b1;
				sfHR_en <= 1'b0;
				sfSP_en <= 1'b0;
				sf80_en <= 1'b1;
				sf160_en <= 1'b0;
				sf80_char7 <= 1'b1;
			end
			// POKE 2045,175 -> super fast 160x100 a 8 bpp (mode160.v): 256 colores con paleta y PDM
			if ((Addr == 16'd2045) && (data==8'd175)) begin
				sfast_mode_en <= 1'b1;
				sfHR_en <= 1'b0;
				sfSP_en <= 1'b0;
				sf80_en <= 1'b1;
				sf80_char7 <= 1'b0;
				sf160_en <= 1'b1;
				sf160_4bpp <= 1'b0;
			end
			// POKE 2045,176 -> super fast 160x200 a 4 bpp (mode160.v, paleta de 16)
			if ((Addr == 16'd2045) && (data==8'd176)) begin
				sfast_mode_en <= 1'b1;
				sfHR_en <= 1'b0;
				sfSP_en <= 1'b0;
				sf80_en <= 1'b1;
				sf80_char7 <= 1'b0;
				sf160_en <= 1'b1;
				sf160_4bpp <= 1'b1;
			end
			if ((Addr == 16'd2045) && (data==8'd85)) begin
				sfast_mode_en <= 1'b0;
				sfHR_en <= 1'b0;
				sfSP_en <= 1'b0;
				sf80_en <= 1'b0;
				sf160_en <= 1'b0;
				sf80_char7 <= 1'b0;
			end
			if (Addr == 16'd2046) border_ink <= data[3:0];
			if ((Addr == 16'd2047) && (data==8'd170)) bpattern_en <= 1'b1;
			if ((Addr == 16'd2047) && (data==8'd85)) bpattern_en <= 1'b0;
			if ((Addr >= 16'd2048) && (Addr<2056)) border_char[Addr[2:0]] <= data;
			//if ((Addr == 16'd2047)) block0Writable <= 1'b0;
			if ((Addr == 16'd2056)) block0Writable <= 1'b1;	// CP/M: desproteger bloque 0
			// POKE 2058,170 -> WRX en 8-16K ON; POKE 2058,85 -> OFF
			if ((Addr == 16'd2058) && (data==8'd170)) wrx_en <= 1'b1;
			if ((Addr == 16'd2058) && (data==8'd85))  wrx_en <= 1'b0;
			// (POKE 2057 = double buffer: se decodifica en el bloque de
			//  control dbuf a system_clk, junto al pseudo-bloque 8 del mapper)
		end
	end

	// POKE 2090, offset (0-7, solo bits 2:0): scroll horizontal fino en
	// Superfast -- adelanta la secuencia de busqueda de caracter/atributo/
	// pixel esa cantidad de pixeles (ver col_cnt_b mas abajo). El software es
	// responsable de que haya contenido real que mostrar en la columna extra
	// que queda al final de la fila (p.ej. reaprovechando el byte de NEWLINE
	// del DFILE en modo texto, que la FPGA no trata como especial). Sin
	// efecto en modo nativo (no Superfast); ver sfast_mode_en en col_cnt_b.
	reg [2:0] sf_hscroll = 3'd0;
	wire sf_hscroll_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2090);
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) sf_hscroll <= 3'd0;
		else if (sf_hscroll_wr) sf_hscroll <= data[2:0];
	end

	// POKE 2094 (0-15): CALIBRACION de la PRUEBA de 80 columnas. Desplaza
	// SCR_START_X_80 en pasos de 8 ciclos de pixel_clk (1 caracter), para
	// no romper la congruencia modulo 8 con SCR_START_X que necesita
	// col_cnt_b. Por defecto 0 (valor de partida, 138).
	reg [3:0] sf80_x_shift = 4'd0;
	wire sf80_x_shift_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2094);
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) sf80_x_shift <= 4'd0;
		else if (sf80_x_shift_wr) sf80_x_shift <= data[3:0];
	end

	// POKE 2063 / 2064 / 2065: paleta del modo 160x100 (mode160.v): puntero, byte bajo {G,B} y byte alto {BRIGHT,R}
	// (este ultimo escribe la entrada y avanza el puntero)
	wire pal_idx_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2063);
	wire pal_lo_wr  = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2064);
	wire pal_hi_wr  = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2065);
	// POKE 2066,hi: byte alto de la paleta de 16 colores (modos que no son el 160x100): escribe pal16[puntero] y avanza el puntero
	// (usa el puntero 2063 y el byte bajo 2064 de la de 256). POKE 2067,1 / 0: paleta de 16 activa / desactivada (colores por defecto)
	wire pal16_hi_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2066);
	wire pal16_en_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2067);
	reg pal16_en = 1'b0;
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) pal16_en <= 1'b0;
		else if (pal16_en_wr) pal16_en <= data[0];
	end
	// POKE 2068: color del plano de texto del modo 160x168 a 4 bpp {papel, tinta}; POKE 2069: bit 0 = plano de texto activo (ver mode160.v)
	reg [7:0] txt_col = 8'h0F;
	reg txt_en = 1'b0;
	// POKE 2070 / 2071 (0-25): ventana de imagen del modo 160 a 4 bpp en filas de texto de 8 lineas, [primera, ultima + 1) (por defecto 0 y 25)
	reg [4:0] win_first = 5'd0;
	reg [4:0] win_last = 5'd25;
	wire win_first_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2070);
	wire win_last_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2071);
	wire txt_col_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2068);
	wire txt_ctl_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2069);
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) begin
			txt_col <= 8'h0F;
			txt_en <= 1'b0;
			win_first <= 5'd0;
			win_last <= 5'd25;
		end else begin
			if (win_first_wr) win_first <= data[4:0];
			if (win_last_wr) win_last <= data[4:0];
			if (txt_col_wr) txt_col <= data;
			if (txt_ctl_wr) txt_en <= data[0];
		end
	end
	// POKE 2072-2075: scroll en anillo de los modos 160 (ver mode160.v): 2072 fila de arriba, 2073 filas del anillo (0 = las visibles),
	// 2074 pixel de la izquierda, 2075 bytes por fila del anillo (0 = 160 / 80). A 0 tras el reset: sin scroll.
	reg [7:0] m160_vofs = 8'd0, m160_vring = 8'd0, m160_hofs = 8'd0, m160_hring = 8'd0;
	wire m160_scr_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr[15:2]==14'd518);	// 2072..2075
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) begin
			m160_vofs <= 8'd0;
			m160_vring <= 8'd0;
			m160_hofs <= 8'd0;
			m160_hring <= 8'd0;
		end else if (m160_scr_wr) begin
			case (Addr[1:0])
				2'd0: m160_vofs <= data;
				2'd1: m160_vring <= data;
				2'd2: m160_hofs <= data;
				default: m160_hring <= data;
			endcase
		end
	end
	// POKE 2099 (0-15): posicion horizontal de la imagen del modo 160x100, en ciclos de 13 MHz (3 por pixel); por defecto 8
	reg [3:0] m160_xadj = 4'd8;
	wire m160_xadj_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2099);
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) m160_xadj <= 4'd8;
		else if (m160_xadj_wr) m160_xadj <= data[3:0];
	end

	// POKE 2095 (0-15): recorta el ANCHO activo en caracteres (80-N), por
	// si los 640 ciclos completos no caben en el hueco real disponible
	// aunque se desplace el inicio -- permite separar "donde empieza" de
	// "cuanto mide" para saber cuantas columnas caben de verdad.
	reg [3:0] sf80_width_trim = 4'd0;
	wire sf80_width_trim_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2095);
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) sf80_width_trim <= 4'd0;
		else if (sf80_width_trim_wr) sf80_width_trim <= data[3:0];
	end

	// POKE 2091/2092/2093: mapa de bits de que filas de texto (0-23) aplican
	// el scroll horizontal fino -- bit a 1 = esa fila se desplaza, bit a 0 =
	// esa fila se queda fija (marcadores, puntuacion...). 2091=filas 0-7,
	// 2092=filas 8-15, 2093=filas 16-23, bit0=fila mas baja de cada byte. Por
	// defecto todo a 1 (todas las filas se desplazan), igual que antes de
	// tener este registro.
	reg [7:0] sf_hscroll_rows_l = 8'hFF;
	reg [7:0] sf_hscroll_rows_m = 8'hFF;
	reg [7:0] sf_hscroll_rows_h = 8'hFF;
	wire sf_hscroll_rows_l_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2091);
	wire sf_hscroll_rows_m_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2092);
	wire sf_hscroll_rows_h_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2093);
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) sf_hscroll_rows_l <= 8'hFF;
		else if (sf_hscroll_rows_l_wr) sf_hscroll_rows_l <= data;
	end
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) sf_hscroll_rows_m <= 8'hFF;
		else if (sf_hscroll_rows_m_wr) sf_hscroll_rows_m <= data;
	end
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) sf_hscroll_rows_h <= 8'hFF;
		else if (sf_hscroll_rows_h_wr) sf_hscroll_rows_h <= data;
	end

	// POKE 2096/2097 (16 bits, low/high) + POKE 2098: direccion de pantalla
	// ALTERNATIVA para los formatos Superfast de texto (32/70/80 columnas),
	// en vez de la que la FPGA toma automaticamente por snooping de la
	// variable de sistema D_FILE (16396/16397, ver DFILE mas arriba).
	//
	// Compatibilidad: escribir 2096/2097 NO tiene efecto por si solo, hace
	// falta activarlo con POKE 2098,170. Sin esa activacion (justo tras
	// reset, tras POKE 2098,85, o tras volver a video nativo con POKE
	// 2045,85) se sigue usando D_FILE exactamente igual que hasta ahora,
	// asi que el software existente no se entera de que este mecanismo
	// existe.
	//
	// Para que: permite separar "donde cree el BASIC/ROM que esta la
	// pantalla" (D_FILE, que el listado/editor siguen usando para lo suyo)
	// de "donde la lee de verdad el video", p.ej. para doble buffer de
	// pantallas de texto sin tener que mover D_FILE de un lado a otro en
	// cada frame.
	reg [15:0] DFILE_OVERRIDE = 16'd0;
	reg dfile_ovr_en = 1'b0;
	wire dfile_ovr_lo_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2096);
	wire dfile_ovr_hi_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2097);
	wire dfile_ovr_en_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2098);
	// Al volver a video NATIVO (POKE 2045,85) se apaga el override tambien:
	// "modo estandar" tiene que significar el comportamiento de siempre
	// (D_FILE), sin depender de si alguien activo el override antes y se
	// olvido de desactivarlo. dfile_ovr_en solo puede tener un always que
	// lo controle (regla de un solo driver), asi que esta condicion se
	// comprueba en su propio always en vez de en el bloque de POKE 2045
	// (que solo llega hasta la direccion 2058).
	wire dfile_ovr_clear = poke_wr && (Addr==16'd2045) && (data==8'd85);
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) DFILE_OVERRIDE[7:0] <= 8'd0;
		else if (dfile_ovr_lo_wr) DFILE_OVERRIDE[7:0] <= data;
	end
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) DFILE_OVERRIDE[15:8] <= 8'd0;
		else if (dfile_ovr_hi_wr) DFILE_OVERRIDE[15:8] <= data;
	end
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) dfile_ovr_en <= 1'b0;
		else if (dfile_ovr_clear) dfile_ovr_en <= 1'b0;	// POKE 2045,85: modo nativo
		else if (dfile_ovr_en_wr && data==8'd170) dfile_ovr_en <= 1'b1;	// POKE 2098,170: activa el override
		else if (dfile_ovr_en_wr && data==8'd85) dfile_ovr_en <= 1'b0;	// POKE 2098,85: vuelve a D_FILE
	end
	// Direccion de pantalla EFECTIVA que usan char_addr/char_addr_80/
	// attr_addr_m1: DFILE_OVERRIDE si esta activado, o el DFILE de siempre
	// (snoop de D_FILE) en caso contrario.
	wire [15:0] DFILE_eff = dfile_ovr_en ? DFILE_OVERRIDE : DFILE;

	// POKE 2059/2060 (16 bits, low/high) + POKE 2061: base INDEPENDIENTE
	// para la tabla de atributos de Chroma modo 1 (fichero de atributos),
	// pensada para usarse junto con el override de D_FILE de arriba.
	//
	// Sin esto, el modo 1 coloca los atributos en la misma direccion que
	// el caracter pero con el bit 15 a 1 (ver attr_addr_m1 mas abajo): un
	// truco que ata el color a vivir en el "espejo" de la pantalla, a
	// $8000 de distancia de donde apunte D_FILE/DFILE_OVERRIDE. Con este
	// registro activado, la tabla de color puede vivir en CUALQUIER
	// direccion de 16 bits, sin esa atadura ni el modulo 32K que impone
	// forzar el bit 15.
	//
	// Compatibilidad identica a la del override de D_FILE: sin activar (el
	// estado tras reset, tras POKE 2061,85, o tras volver a video nativo
	// con POKE 2045,85) el modo 1 funciona exactamente igual que siempre.
	reg [15:0] ATTR_BASE_OVERRIDE = 16'd0;
	reg attr_ovr_en = 1'b0;
	wire attr_ovr_lo_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2059);
	wire attr_ovr_hi_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2060);
	wire attr_ovr_en_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2061);
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) ATTR_BASE_OVERRIDE[7:0] <= 8'd0;
		else if (attr_ovr_lo_wr) ATTR_BASE_OVERRIDE[7:0] <= data;
	end
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) ATTR_BASE_OVERRIDE[15:8] <= 8'd0;
		else if (attr_ovr_hi_wr) ATTR_BASE_OVERRIDE[15:8] <= data;
	end
	// Mismo dfile_ovr_clear de arriba (POKE 2045,85): volver a nativo
	// desactiva los dos overrides a la vez, no solo el de D_FILE.
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) attr_ovr_en <= 1'b0;
		else if (dfile_ovr_clear) attr_ovr_en <= 1'b0;	// POKE 2045,85: modo nativo
		else if (attr_ovr_en_wr && data==8'd170) attr_ovr_en <= 1'b1;	// POKE 2061,170: activa el override
		else if (attr_ovr_en_wr && data==8'd85) attr_ovr_en <= 1'b0;	// POKE 2061,85: vuelve al de siempre
	end

	// Fila de texto actual (0-23), calculada directamente de line_cnt: es
	// estable durante las 8 lineas de raster de la fila, independiente del
	// estado del contador de columna (col_cnt_b). Con esto se evita cualquier
	// dependencia circular con el propio scroll horizontal.
	wire [4:0] sf_hscroll_row = {line_cnt-SCR_START_Y}[7:3];
	wire sf_hscroll_row_en = sf_hscroll_row[4:3]==2'b00 ? sf_hscroll_rows_l[sf_hscroll_row[2:0]] :
										sf_hscroll_row[4:3]==2'b01 ? sf_hscroll_rows_m[sf_hscroll_row[2:0]] :
										sf_hscroll_rows_h[sf_hscroll_row[2:0]];

	// ========================================================================
	// Sprites 8x8 (1 byte/scanline + mascara). Se guardan SOLO en la RAM de
	// sombra (sprites 0-31 en $0C00 + sprite*32 + campo, 32-63 en $1800 +
	// (sprite-32)*32 + campo, ver mas abajo) y sprite_engine.v los lee por
	// linea, durante el borde horizontal: carga en 12 slots de linea los
	// sprites que cortan la linea que empieza (los 12 de indice mas alto si hay
	// mas). Antes eran 32 slots con su propia memoria distribuida (sprite_slot.v,
	// que se conserva como referencia del banco de pruebas).
	//
	// Coordenadas libres por pixel en ambos ejes, desplazadas 32 pixeles
	// respecto a la pantalla para permitir entrar/salir con recorte suave:
	// la posicion 32 del sprite es el pixel 0 de la pantalla. Por eso X va de
	// 0 a 318 y necesita dos POKEs (parte baja + bit alto), mientras que Y va
	// de 0 a 255 y cabe en uno. Lo que caiga fuera de (0,0)-(255,191) no se
	// dibuja (ver spr_in_display mas abajo).
	//
	// POKE 2100,n           -> selecciona el sprite n (0..NUM_SPRITES-1 = 0..63)
	// POKE 2101,enable       -> activa/desactiva el sprite seleccionado
	// POKE 2102,x_low        -> X, 8 bits bajos
	// POKE 2103,x_high       -> X, bit 8 (bit 0). Nibble alto: color transparente
	//                           del sprite en formato B (se ignora en formato A)
	// POKE 2104,y_pos        -> Y (0-255), 32 = primera linea visible
	// POKE 2105..2112,byte   -> color por FILA, tinta*16+papel (0-15 cada
	//                           uno), una fila puede llevar un color distinto;
	//                           vale para CHROMA y SPECTRUM por igual (se
	//                           aplica despues de que attr_o resuelve el modo)
	// POKE 2113..2120,byte   -> 8 filas de pixel
	// POKE 2121..2128,byte   -> 8 filas de mascara (bit=1 -> pixel visible)
	// POKE 2129,base         -> bloque de 8 KB (0-7) de las hojas de graficos; se
	//                           latchea en el VSYNC, asi que cambiarlo anima todos
	//                           los sprites de formato B a la vez
	// POKE 2130,page         -> formato del sprite seleccionado. 0: formato A, lo
	//                           de arriba. Otro valor: formato B, 4 bits por pixel:
	//                           celda de 32 bytes (8 filas de 4 bytes, nibble alto =
	//                           pixel de la izquierda) en {POKE2129[2:0], page, fila,
	//                           byte}. 2105..2120 no se usan; la mascara (2121..2128)
	//                           si, y es de cada sprite aunque compartan celda
	// POKE 2131,M            -> M sprites extra (0-127), de los dos formatos, sin
	//                           POKE 2100: el extra j son los 32 bytes de la
	//                           pagina j de la hoja, con los mismos campos que la
	//                           tabla (Y = 0: no se ve). Menos prioridad que los
	//                           64 normales; ver sprite_engine.v
	// ========================================================================
	localparam NUM_SPRITES = 64;		// DEBE coincidir con SPR_COUNT en la ROM

	localparam SPR_SEL_ADDR  = 16'd2100;
	localparam SPR_BASE_ADDR = 16'd2101;
	localparam SPR_PAGE_ADDR = 16'd2130;	// campo 29 de la tabla

	wire sprite_poke_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) &&
								 (((Addr >= SPR_SEL_ADDR) && (Addr < SPR_BASE_ADDR+28)) || (Addr == SPR_PAGE_ADDR));

	// Todo se captura en el flanco de subida de T3 (ver "CAPTURA DE
	// ESCRITURAS DEL Z80" arriba) y se entrega a los sprite_slot (dominio
	// pixel_clk) como registros ESTABLES: campo, dato y sprite destino solo
	// cambian con una escritura nueva, y spr_we dura un ciclo de reloj del
	// Z80 (~307ns, 2 flancos de pixel_clk que escriben el mismo valor). Antes
	// los slots muestreaban a pixel_clk las lineas crudas de direccion/dato
	// mientras duraba /WR, y la ultima muestra podia caer justo en la subida
	// de /WR con la direccion o el dato cambiando: campo o valor equivocados.
	reg [7:0] spr_sel = 8'd0;
	reg       spr_we = 1'b0;
	reg [4:0] spr_field = 5'd0;
	reg [7:0] spr_data = 8'd0;
	reg [7:0] spr_dest = 8'd0;
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET == 1'b0) begin
			spr_sel <= 8'd0;
			spr_we <= 1'b0;
		end else begin
			spr_we <= sprite_poke_wr && (Addr >= SPR_BASE_ADDR);
			if (sprite_poke_wr) begin
				if (Addr == SPR_SEL_ADDR) spr_sel <= data;
				else begin
					spr_field <= Addr[4:0] - SPR_BASE_ADDR[4:0];
					spr_data <= data;
					spr_dest <= spr_sel;
				end
			end
		end
	end

	// Origen de coordenadas de los sprites: columna 0 / fila 0 = esquina
	// superior izquierda del area visible, para que el programador use las
	// mismas coordenadas que ve en pantalla.
	//
	// SPR_X_FUDGE / SPR_Y_FUDGE compensan el retardo del pipeline de video:
	// pixel_cnt/line_cnt van por delante de lo que sale por el pin (el propio
	// diseno ya usa offsets de este tipo, ver isborder_sp con SCR_START_X+20
	// y scr_col1 con -6). Son los numeros a retocar si el sprite sale
	// desplazado; ajustados sobre hardware real con EXAMPLES/SPRITES.
	localparam SPR_X_FUDGE = 9'd20;
	localparam SPR_Y_FUDGE = 9'd6;
	// El modo Spectrum (sfSP_en) tiene su propia latencia de pipeline,
	// distinta del modo nativo/texto (calibrado a ojo sobre hardware real:
	// en Spectrum recortaba 1px de menos por la izquierda y 6px de menos
	// por arriba respecto al modo nativo, que se dejo intacto).
	localparam SPR_X_FUDGE_SPECTRUM = 9'd21;
	localparam SPR_Y_FUDGE_SPECTRUM = 9'd0;
	// Superfast texto/HiRes nativo (sfast_mode_en, pero no Spectrum): calibrado
	// sobre hardware real con la herramienta de calibracion (cruz + cuadricula
	// de referencia + comparacion directa contra el emulador), confirmando que
	// la desviacion es la misma con Chroma activado o apagado -- es propia del
	// modo Superfast, no del color. En X necesita 1px mas que el modo nativo
	// (igual que Spectrum, 21 en vez de 20). En Y coincide EXACTAMENTE con
	// Spectrum (0), no con el modo nativo (6): los tres submodos Superfast
	// comparten la misma temporizacion en Y: solo el modo verdaderamente
	// nativo (sin Superfast) difiere.
	localparam SPR_X_FUDGE_SFTEXT = 9'd21;
	wire [8:0] spr_x_pixel_base = SCR_START_X + (sfSP_en ? SPR_X_FUDGE_SPECTRUM :
	                                              sfast_mode_en ? SPR_X_FUDGE_SFTEXT : SPR_X_FUDGE);
	wire [8:0] spr_y_line_base  = SCR_START_Y - (sfast_mode_en ? SPR_Y_FUDGE_SPECTRUM : SPR_Y_FUDGE);

	// Posicion de barrido en pixeles de PANTALLA (0,0 = esquina sup. izq. del
	// area visible). Si el barrido va por delante del area visible la resta da
	// la vuelta y queda un valor grande, con lo que las comparaciones de
	// recorte fallan solas -- no hacen falta comparaciones con signo.
	wire [8:0] spr_screen_x = pixel_cnt - spr_x_pixel_base;
	wire [8:0] spr_screen_y = line_cnt  - spr_y_line_base;

	// Sprites en el modo 160x100 a 8 bpp y en el 160x200 a 4 bpp: la posicion la da mode160 (ver mode160.v)
	wire m160_spr = sf160_en;
	wire [8:0] m160_spr_x, m160_spr_y;
	wire m160_row_ok;

	// Recorte: nada se dibuja fuera de (0,0)-(255,191). Se hace una sola vez
	// aqui, no dentro de cada slot de linea (1 puerta en vez de 8).
	// En 70/80 columnas (sf80_en sin los modos de 160) el ancho y la X los da spr_geom80 (cada pixel de sprite = 2 de texto)
	wire [8:0] spr80_pos_x;
	wire spr80_in;		// la instancia spr_g80 esta junto a SCR_END_X_80 (se declara mas abajo)
	wire spr_in_display = (sf80_en ? spr80_in : (spr_screen_x < 9'd256)) && (spr_screen_y < 9'd192);

	// Coordenadas de sprite = pixel de pantalla + 32 (ver cabecera del mapa
	// de POKEs y sprite_slot.v)
	wire [8:0] spr_pos_x = m160_spr ? m160_spr_x : sf80_en ? spr80_pos_x : spr_screen_x + 9'd32;
	wire [8:0] spr_pos_y = m160_spr ? m160_spr_y : spr_screen_y + 9'd32;

	// Sprite activo (POKE 2101): lo guarda aqui la FPGA, no la sombra (que tras
	// un reset conserva la ROM) y se borra con el reset, como el de cada slot
	// antiguo. Solo vale para los sprites 0..63.
	reg [NUM_SPRITES-1:0] spr_en = {NUM_SPRITES{1'b0}};
	always @(posedge system_clk) begin
		if (~nRESET) spr_en <= {NUM_SPRITES{1'b0}};
		else if (spr_we && spr_field == 5'd0 && spr_dest[7:6] == 2'd0)
			spr_en[spr_dest[5:0]] <= spr_data[0];
	end

	// Bloque de 8 KB de las hojas de graficos (POKE 2129), latcheado en el VSYNC
	wire spr_base_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2129);
	reg [2:0] spr_base_w = 3'd2;
	// POKE 2131: sprites extra (0-127), en la hoja (ver sprite_engine.v). Sin latch en el
	// VSYNC: el motor lo lee en cada linea. El reset lo deja a 0, sin ayuda de la ROM.
	wire spr_extra_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2131);
	reg [6:0] spr_extra = 7'd0;
	reg [2:0] spr_base   = 3'd2;
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET==1'b0) begin
			spr_base_w <= 3'd2;
			spr_extra  <= 7'd0;
		end else begin
			if (spr_base_wr) spr_base_w <= data[2:0];
			if (spr_extra_wr) spr_extra <= data[6:0];
		end
	end

	// Lo que dice el motor de sprites (ver sprite_engine, mas abajo)
	wire sprite_hit, sprite_pixel_final;
	wire [7:0] sprite_color_final;

	// Recorte final al area visible (ver spr_in_display)
	wire sprite_active_final = sprite_hit & (m160_spr | spr_in_display);		// en el 160x200 a 4 bpp recorta mode160 (img_on)

	wire isAttrMem = (nM1==1'b1)&&(nMREQ==1'b0) || (nRESET==1'b0);
		
	wire [7:0] shadowram_dout;
	reg [15:0] ROMTABLE = 16'h1c00;
	wire [7:0] v_dout;
	reg [15:0] v_addr;
	wire [15:0] v_addr_160;		// direccion del modo 160x100 (mode160.v)

	// Motor de sprites por linea: lee la tabla de la sombra por el puerto B
	// entre el sincronismo horizontal y el pixel 120 (el video empieza en el
	// 126; en 80 columnas, el 195 y el 206), cuando el video no lo usa, y no si
	// el doble bufer esta copiando. Va a system_clk, 4 pasos de lectura (2 en
	// 80 columnas) por cada reloj de pixel.
	wire        spr_ev_rd;
	wire [15:0] spr_ev_raddr;
	sprite_engine #(.K(12), .NSPR(NUM_SPRITES), .SB(6)) sprite_eng (
		.clk(system_clk),
		.reset(~nRESET),
		.spr_en(spr_en),
		.sheet_base(spr_base),
		.extra(spr_extra),
		.color_on(color_enable),
		.hsync(hsync),
		.pixel_cnt(pixel_cnt),
		.limit(sf80_en ? 10'd195 : 10'd120),
		.blit_busy(blit_run | mot_run | blit_hold),
		.pos_x(spr_pos_x),
		.pos_y(spr_pos_y),
		.row_ok(m160_spr ? m160_row_ok : spr_screen_y < 9'd192),
		.v_dout(v_dout),
		.ev_rd(spr_ev_rd),
		.ev_raddr(spr_ev_raddr),
		.hit(sprite_hit),
		.pixel(sprite_pixel_final),
		.color(sprite_color_final)
	);

	// --- double buffer: blit shadow->front por el puerto A (arbitrado con la CPU) ---
	wire cpu_sh_wr = isAttrMem & ~nWR & nRESET;					// escritura CPU en curso (puerto A ocupado)
	wire sh_busy = cpu_sh_wr | dbg_bram_rd | dbg_bram_wr | tr_we;	// puerto A ocupado (CPU, el depurador o la traza)
	wire blit_we = blit_run & blit_phase & ~sh_busy;
	wire [15:0] blit_raddr = {HFILE[15:13], blit_cnt};			// origen: bloque shadow (HFILE)
	wire [15:0] blit_waddr = {front_blk, blit_cnt};				// destino: bloque front (BRAM privada)
	wire dbuf_wr_mask = dbuf_en & (Addr[15:13]==front_blk);	// front: enmascarar escrituras CPU en BRAM

	// Depurador: no se copia a la BRAM lo que escribe el monitor (salvo con
	// dbg_poke) ni la carga de DEBUG.BIN que hace el MCU en $E000-$FFFF
	// (pagina 63); el registro 7 de $3FEF escribe la BRAM directamente
	wire dbg_load_blk = dbg_loaded & A15x & A14x & A13x;
	// Con el bloque 0 en RAM (CP/M, POKE 2056), lo que escribe la CPU en $0000-$1FFF es memoria de verdad y
	// no va a la sombra: ahi estan la fuente de la ROM (I = $1E, la pantalla del depurador), los POKEs de
	// control y las tablas de sprites, y CP/M los pisaria. La traza, el MCU (BRAMW) y el doble buffer
	// escriben por sus ramas y no se ven afectados.
	wire cpu_blk0_ram_wr = blk0_w_eff & ~Addr[15] & ~Addr[14] & ~Addr[13];
	wire shadowram_we = ~nRESET?(~nWRx & ~dbg_load_blk): tr_we?1'b1: blit_we?1'b1: mot_we?1'b1: dbg_bram_wr?1'b1: (isAttrMem & ~dbuf_wr_mask & ~dbg_mon_ram & ~spr_oob_wr & ~cpu_blk0_ram_wr)? ~nWR:1'b0;
	// Sprites: los POKEs 2101-2128 son los mismos para los 32 (2100 elige
	// cual), asi que en la sombra no se guardan en su direccion sino en
	// $0C00 + sprite*32 + campo: la copia de los 32 sprites, que la FPGA no
	// deja leer, para los snapshots del depurador. 2100 si va a su direccion.
	// Un sprite >= 64 no existe: su escritura no se copia (antes caia en el
	// sprite sel & 31 de la copia, que ahora SI lee el motor). Los sprites
	// 0-31 estan en $0C00 y los 32-63 en $1800.
	wire spr_mirror_wr = sprite_poke_wr && (Addr >= SPR_BASE_ADDR) && (spr_sel[7:6] == 2'd0);
	wire spr_oob_wr    = sprite_poke_wr && (Addr >= SPR_BASE_ADDR) && (spr_sel[7:6] != 2'd0);
	wire [4:0] spr_mirror_field = Addr[4:0] - SPR_BASE_ADDR[4:0];
	wire [15:0] cpu_sh_addr = spr_mirror_wr ? {spr_sel[5] ? 6'b000110 : 6'b000011, spr_sel[4:0], spr_mirror_field} : Addr[15:0];
	wire [15:0] shadowram_addr = ~nRESET?Addrx[15:0]: tr_we?tr_waddr: blit_we?blit_waddr: mot_we?mot_addr: (dbg_bram_rd|dbg_bram_wr)?dbg_bram_ptr: nRFSH?cpu_sh_addr:{6'b110000,char_latch[7],char_latch[5:0],line_cnt[2:0]};
	wire [7:0] shadowram_din = tr_we? tr_wdata: blit_we? v_dout: mot_we? mot_wdata: data;
	wire [8:0] SCR_START_Y = 62;
	wire [8:0] SCR_START_X = 122;
	wire [8:0] SCR_END_Y = SCR_START_Y+191;
	wire [8:0] SCR_END_X = SCR_START_X+33*8-1;

	// PRUEBA 80 columnas: linea de 828 ciclos (sync 64 + backporch 68 +
	// margen izq. 8 + activo 640 (80*8) + margen der./front porch 48 = 828,
	// el doble exacto de 414/PAL -- probado a alargarla para ganar mas
	// margen y se perdia el sincronismo sin ganar ni una columna mas, asi
	// que se deja en el doble exacto; el cuello de botella real no es este
	// presupuesto de ciclos, ver isborder_sp mas abajo).
	// Filas sin cambios (24, mismo SCR_START_Y/SCR_END_Y).
	// 202 = valor medido sobre hardware real (televisor Samsung) para que la
	// imagen quede centrada con shift=0. La zona util empieza en 154, justo
	// detras del back porch (que acaba en 153 con el sync adelantado, ver
	// hsync/backporch mas abajo), pero un televisor no muestra los primeros
	// ciclos de esa zona: 202 los salta y deja la ventana de 71 grupos
	// (568 ciclos) en 202..769, con 58 ciclos de sobra hasta el final de
	// linea (827).
	// El valor original (138) caia DENTRO del back porch, asi que los 7
	// primeros caracteres de cada fila se dibujaban donde el monitor no
	// muestra imagen.
	// col_cnt_b esta anclado a SCR_START_X modulo 8 (122 mod 8 = 2) para
	// TODOS los modos, no se resetea por modo -- SCR_START_X_80 tiene que
	// cumplir la misma congruencia (202 mod 8 = 2) para que la fase de
	// scr_col_80 coincida con cuando el estado 6 dispara de verdad.
	// POKE 2094 (0-15) desplaza en pasos de 8 (1 caracter) preservando
	// siempre esa congruencia; util de 0 a 7 antes de salirse por la
	// derecha. Solo desplaza hacia la derecha: si algun televisor necesitase
	// menos, hay que bajar esta constante base.
	wire [9:0] SCR_START_X_80 = 10'd202 + {sf80_x_shift,3'b0};
	// 70 columnas, no 80: 80*8=640 ciclos no caben en el area visible de un
	// televisor real (medido: ~620 ciclos utiles, unas 77.5 columnas de 8
	// pixeles). 70*8=560 ciclos deja 60 de margen de overscan, que es lo
	// que hace que el modo se vea entero tambien en televisores que
	// recorten mas. Ademas 70*8 = 80*7, asi que el futuro modo de 80
	// columnas con caracteres de 7 pixeles ocupara EXACTAMENTE el mismo
	// ancho y podra reutilizar esta misma calibracion de shift/trim.
	// POKE 2095 (0-15) recorta el ancho activo: (70-sf80_width_trim)
	// caracteres en vez de 70 fijos siempre.
	// 71 grupos y no 70 para mostrar 70 columnas, por la misma razon por la
	// que el modo de 32 columnas reserva 33 (SCR_END_X, arriba): la captura
	// del PRIMER grupo de cada fila se pierde en el calentamiento del
	// pipeline, porque su pulso de carga cae antes del umbral
	// SCR_START_X_80+12 (con shift=0 el estado 3 de ese grupo cae en
	// pixel_cnt 165 y el umbral es 166, por un solo ciclo). Sin este grupo
	// extra la ultima columna no llega a dibujarse nunca, se encuadre como
	// se encuadre.
	// Con caracteres de 7 pixeles: 81 grupos de 7 = 567 ciclos, practicamente
	// los mismos 568 que 71 grupos de 8, asi que el encuadre calibrado para
	// el modo de 70 columnas vale tal cual (un ciclo de diferencia).
	wire [9:0] SCR_END_X_80 = char7_en ? SCR_START_X_80+(81-sf80_width_trim)*7-1
													 : SCR_START_X_80+(71-sf80_width_trim)*8-1;
	spr_geom80 spr_g80 (.pixel_cnt(pixel_cnt), .start80(SCR_START_X_80), .end80(SCR_END_X_80), .char7(char7_en),
	                    .pos_x(spr80_pos_x), .in_disp(spr80_in));
	reg [6:0] scr_col_80;

	reg [4:0] scr_row;
	reg [4:0] scr_col;
	// Indice de ranura dentro de la fila (0..32). Se pone a 0 fuera de la
	// ventana de captacion y se incrementa una vez por caracter, asi que no
	// depende de la aritmetica de pixel_cnt. Ver scr_col_x mas abajo.
	reg [5:0] sf_col_idx;
	// La ventana de captacion se abre a mitad de la secuencia de 8 estados,
	// asi que puede haber un estado 0 antes de la primera lectura de caracter
	// (estado 6) de la fila. Sin esta marca ese estado 0 incrementaba el
	// indice y la fila entera salia desplazada una columna.
	reg sf_col_started;
	reg load_enable_fast;

	reg [4:0] scr_col_debug;
	reg [4:0] scr_row_debug;
	reg [7:0] char_latch_fast_cur;
	reg [15:0] char_latch_fast_addr_cur;
	reg [7:0] attr_latch_fast_cur;
	reg [15:0] attr_latch_fast_addr_cur;
	reg isborder_debug;
	reg isborder_cur;
	
	
	bramdp_w shadowram (
		.clka(system_clk),
		.wea(shadowram_we),
		.addra(shadowram_addr), 
		.dina(shadowram_din), 
		.douta(shadowram_dout),
		.clkb(system_clk),
		.web(1'b0),						// channel only for read
		.addrb(spr_ev_rd ? spr_ev_raddr : (blit_run ? blit_raddr : (mot_run ? mot_addr : (sf160_en ? v_addr_160 : v_addr)))),	// sprites (borde horizontal) o blit / motor de scroll (blanking) o video
		.doutb(v_dout)
	);

	// --- double buffer: FSM de blit (auto-present en cada blanking) ---
	// Copia 8KB {HFILE,offset} -> {front_blk,offset} en ~630us (2 ciclos/byte
	// a 26MHz + stalls por escrituras CPU). Ventana disponible: lineas 254..61
	// (~7.6ms). El video esta ocioso fuera del area activa, asi que el puerto B
	// es del blit; el puerto A se roba solo cuando la CPU no escribe.
	wire blit_start_line = (line_cnt == 9'd254);		// justo tras el area activa (SCR_END_Y=253)
	wire blit_edge = blit_start_line & ~old_blit_start;
	always @(posedge system_clk) begin
		old_blit_start <= blit_start_line;
		if (~dbuf_en | ~sfast_mode_en | ~auto_blit_en) begin
			blit_run <= 1'b0;
			blit_hold <= 1'b0;
		end else if (blit_edge) begin
			if (mot_go | mot_run) blit_hold <= 1'b1;		// el motor de scroll va primero
			else begin
				blit_run <= 1'b1;
				blit_cnt <= 13'd0;
				blit_phase <= 1'b0;
			end
		end else if (blit_hold & mot_done) begin
			blit_hold <= 1'b0;
			blit_run <= 1'b1;
			blit_cnt <= 13'd0;
			blit_phase <= 1'b0;
		end else if (blit_run) begin
			if (~blit_phase) blit_phase <= 1'b1;		// ciclo de direccion: doutb valido el siguiente
			else if (~sh_busy) begin						// puerto A libre: escribir y avanzar
				blit_phase <= 1'b0;
				blit_cnt <= blit_cnt + 1'b1;
				if (blit_cnt == 13'h1FFF) blit_run <= 1'b0;
			end
		end
	end
	
	// --- motor de movimiento del scroll (scroll_motor.v) ---
	// La orden (registro 9 del puerto $3FEF) se ejecuta en el borrado, desde la linea 254 como el blit, y el blit del
	// doble buffer espera a que acabe. El motor mueve el bloque HFILE (el que escribe el Z80), no el de delante.
	// La orden y el estado cruzan de dominio con tres toggles (orden de sim_int, empezar y acabar), ver scroll_sync.v.
	scroll_sync scroll_sync_inst (
		.clk(system_clk), .rst(~nRESET), .cmd_tog(scr_cmd_tog), .blit_edge(blit_edge),
		.mot_run(mot_run), .mot_done(mot_done), .mot_go(mot_go), .tstart(mot_tstart), .tdone(mot_tdone));
	// atributo de la fila 0, columna 0 del modo 1 (el de attr_addr_m1 sin fila ni columna)
	wire [15:0] mot_dfile_p1 = DFILE_eff + 16'd1;
	wire [15:0] mot_a1_base = attr_ovr_en ? (ATTR_BASE_OVERRIDE + 16'd1) : {1'b1, mot_dfile_p1[14:0]};
	scroll_motor scroll_motor_inst (
		.clk(system_clk), .rst(~nRESET), .start(mot_go), .dir(scr_cmd),
		.mode_sp(sfSP_en), .mode_hr(sfHR_en),
		.attr0_en(color_enable & ~color_mode), .attr1_en(color_enable & color_mode),
		.blk(HFILE[15:13]), .a1_base(mot_a1_base),
		.row_en({sf_hscroll_rows_h, sf_hscroll_rows_m, sf_hscroll_rows_l}),
		.reg_top(scr_reg_top), .reg_bot(scr_reg_bot),
		.sh_busy(sh_busy), .rdata(v_dout),
		.run(mot_run), .addr(mot_addr), .we(mot_we), .wdata(mot_wdata), .done(mot_done));

	// El offset solo se suma en Superfast (cualquier submodo); en nativo
	// col_cnt_b_offset es siempre 0 y todo queda exactamente igual que antes
	// de anadir el scroll horizontal fino.
	//
	// IMPORTANTE: el offset se aplica a TODA la maquina de busqueda (fase del
	// contador, ventana de captacion y numero de columna), no solo a la fase.
	// Si se adelanta solo la fase, la ventana sigue anclada a pixel_cnt
	// absoluto y el numero de ranuras por fila (y el indice de la primera)
	// cambia con el offset: con 3 y 5 la fila empezaba en la columna 1, y con
	// 7 se perdia una columna entera y se veia como sin scroll. Desplazando
	// tambien la ventana, cada fila tiene siempre las ranuras 0..32 y lo unico
	// que cambia es que los pixeles salen sf_hscroll antes.
	// hscroll_active tiene en cuenta tambien el mapa de filas (POKE
	// 2091/2092/2093): si la fila actual tiene su bit a 0, esta fila se
	// comporta exactamente como si sf_hscroll fuera 0 (marcadores/puntuacion
	// fijos aunque el resto de la pantalla se desplace).
	wire hscroll_active = sfast_mode_en && (sf_hscroll != 3'd0) && sf_hscroll_row_en;
	wire [8:0] col_cnt_b_offset = hscroll_active ? {6'b0,sf_hscroll} : 9'd0;
	wire [8:0] pixel_cnt_sf = pixel_cnt + col_cnt_b_offset;
	// Con scroll activo la ventana de captacion se alarga un grupo (8 px) por
	// la derecha: como el primer grupo de cada fila se pierde (ver
	// sf_col_started), hace falta un grupo 34 para que la columna 32 (el byte
	// de NEWLINE del DFILE) se capture y sus primeros sf_hscroll pixeles
	// salgan por el borde derecho. Con sf_hscroll==0 la ventana es la de
	// siempre.
	wire [8:0] scr_end_x_sf = SCR_END_X + (hscroll_active ? 9'd8 : 9'd0);
	// Contador de fase para caracteres de 7 pixeles (0..6) e indice de
	// columna explicito (0..80), que sustituyen al mod 8 y a la division
	// por 8 que en el modo de 8 pixeles salen gratis por truncamiento.
	// Ambos se reinician fuera de la ventana de captacion.
	reg [2:0] phase7 = 3'd0;
	reg [6:0] col80_idx = 7'd0;
	// Cadencia de la maquina de busqueda. En 8 pixeles sale gratis del
	// truncamiento a 3 bits (mod 8) y esta anclada a SCR_START_X para TODOS
	// los modos. Con 7 pixeles no hay truncamiento que valga: hace falta un
	// contador explicito de 0 a 6 (phase7, mas abajo) y una tabla que emita
	// los MISMOS estados que usa el case, saltandose el 4 -- que es el unico
	// de los ocho que no hace nada. Asi el case no se toca:
	//    phase7:  0  1  2  3  4  5  6
	//    estado:  6  7  0  1  2  3  5
	//             |  |  |  |  |  |  +-- load OFF
	//             |  |  |  |  |  +----- dir. bitmap + load ON
	//             |  |  |  |  +-------- dir. bitmap
	//             |  |  |  +----------- lee atributo
	//             |  |  +-------------- dir. atributo
	//             |  +----------------- lee caracter
	//             +-------------------- dir. caracter
	wire [2:0] col_cnt_b7 = (phase7==3'd0)? 3'd6:
									(phase7==3'd1)? 3'd7:
									(phase7==3'd2)? 3'd0:
									(phase7==3'd3)? 3'd1:
									(phase7==3'd4)? 3'd2:
									(phase7==3'd5)? 3'd3: 3'd5;
	wire [2:0] col_cnt_b = char7_en ? col_cnt_b7
										 : {pixel_cnt_sf+(pixel_cnt>31)-SCR_START_X}[2:0];
	wire [2:0] line_cnt_b = {line_cnt - SCR_START_Y}[2:0];
	reg [4:0]scr_col1=0;
	reg [4:0]scr_col2=0;
	// Como scr_col1 pero con el bit 5: 32 es la columna extra de la derecha del scroll fino (Spectrum)
	reg [5:0]scr_col1x=0;
	
	// Spectrum: direcciones del bitmap y del atributo con el scroll fino vertical y la columna / fila extra
	// (claude/planning/scroll_hardware.md). Sin scroll (fine_y = 0 y columna < 32) son las de siempre.
	wire [2:0] scr_fine_y;
	wire [12:0] sp_bm_addr;
	wire [12:0] sp_at_addr;
	spec_scroll_addr spec_scroll_addr_inst (
		.row(scr_row), .line(line_cnt_b), .col(scr_col1x), .fine_y(scr_fine_y),
		.reg_top(scr_reg_top), .reg_bot(scr_reg_bot), .bm_addr(sp_bm_addr), .at_addr(sp_at_addr));

	// HiRes nativo: direccion del bitmap lineal ({fila,linea,columna}) con el scroll fino vertical y la
	// columna / fila extra (claude/planning/scroll_hardware.md). hr_off vale para el bitmap ({vpage,hr_off})
	// y para el atributo de modo 0 ({3'b110,hr_off}); hr_src_row es la fila de origen del atributo de modo 1.
	// Sin scroll (fine_y = 0 y columna < 32) es la de siempre.
	wire [12:0] hr_off;
	wire [4:0] hr_src_row;
	wire hr_below;
	lin_scroll_addr lin_scroll_addr_inst (
		.row(scr_row), .line(line_cnt_b), .col(scr_col1x), .fine_y(scr_fine_y),
		.reg_top(scr_reg_top), .reg_bot(scr_reg_bot), .off(hr_off), .src_row(hr_src_row), .below(hr_below));
	wire [15:0] attr_addr_m0 = sfHR_en?{3'b110,hr_off}:	// attribute area for superfast Hires native mode (parallel al bitmap, bloque 6), con scroll fino: ver lin_scroll_addr.v
										sfSP_en?{vpage,sp_at_addr}:	// attribute area for superfast spectrum mode (front si dbuf), con scroll fino: ver spec_scroll_addr.v
										SEL_256CHARS?{5'b11000,char_latch_fast[7],char_latch_fast[6],char_latch_fast[5:0],line_cnt_b}: // 256 chars: tabla de color de 2K (0xC000-0xC7FF)
										{6'b110000,char_latch_fast[7],char_latch_fast[5:0],line_cnt_b}; // attr area for superfast text mode (128/64 chars, 0xC000-0xC3FF)
										
	// PRUEBA modo ancho: mismo DFILE y misma fila (scr_row, 0-23), pero con
	// paso de fila propio (caracteres + 1 byte de relleno, igual de no usado
	// por el hardware que el NEWLINE del modo de 32):
	//   8 pixeles -> 70 columnas, paso 71 = row*64+row*4+row*2+row
	//   7 pixeles -> 80 columnas, paso 81 = row*64+row*16+row
	// Descompuesto en sumas de potencias de 2 porque ni 71 ni 81 lo son.
	// Va aqui arriba, y no junto a char_addr, porque attr_addr_m1 lo usa.
	// DFILE_eff en vez de DFILE: usa el override de POKE 2096/2097/2098 si
	// esta activado, D_FILE de siempre si no (ver mas arriba).
	wire [15:0] row_stride_80 = char7_en ? {scr_row,6'b0}+{scr_row,4'b0}+scr_row
													 : {scr_row,6'b0}+{scr_row,2'b0}+{scr_row,1'b0}+scr_row;
	wire [15:0] char_addr_80 = DFILE_eff+16'd1+row_stride_80+scr_col_80;

	// Chroma modo 1 (atributo por POSICION de pantalla).
	//
	// attr_rel_addr = posicion dentro de la rejilla fila/columna (fila*paso
	// + columna), SIN base ni el +1 de relleno -- la misma aritmetica que
	// ya usa char_addr_80 para el modo ancho, factorizada aqui porque las
	// dos ramas de abajo la necesitan igual (antes estaba duplicada:
	// row_stride_80+scr_col_80 por un lado, {scr_row,5'b00000}+scr_row+
	// scr_col2 por otro, con la misma forma). En modo ancho no vale la
	// formula de 32 columnas (paso 33 fijo, y scr_col2 es de 5 bits: no
	// pasa de 31); scr_col_80 (7 bits) si vale para las dos.
	// EL INSTANTE NO CUADRA IGUAL EN LOS DOS ANCHOS. scr_col_80/scr_col2 se
	// fijan en el estado 6. Con 8 pixeles los estados van en su orden
	// natural (0,1,...,7), asi que al leer el atributo en los estados 0/1
	// scr_col_80 todavia vale el indice ANTERIOR -- que es justo el del
	// caracter que acompana, porque ese se leyo en el estado 7 del ciclo
	// anterior. Cuadra solo.
	//
	// Con 7 pixeles la tabla de col_cnt_b7 reordena los estados y pone el 6
	// el PRIMERO del grupo (6,7,0,1,2,3,5), asi que cuando se leen los
	// estados 0/1 el indice ya esta actualizado y el color sale UNA COLUMNA
	// ADELANTADO. Comprobado en hardware con colcal80_test.asm: el atributo
	// de la columna N se pintaba en la N-1 (el digito de la esquina salia
	// con el color del cuerpo, y el papel de la esquina aparecia en la
	// columna de al lado), y la ultima columna se quedaba leyendo el byte
	// 80 de la fila, que el software no rellena -> papel negro. En
	// monocromo no se notaba: esa franja negra era indistinguible del
	// borde, tambien negro.
	//
	// Se compensa leyendo el atributo con el indice anterior.
	//
	// En 70 COLUMNAS PASA LO MISMO, aunque por el orden de los estados
	// parecia que cuadraba solo (y en el emulador cuadra): comprobado en
	// hardware con el explorador de 70 columnas, la ultima cifra de la
	// fecha y la hora de la cabecera salian con el atributo de la columna
	// siguiente (negro sobre negro, invisibles) y la columna 69 con el
	// byte 70 de relleno de la fila (el blanco de fondo), igual que el
	// sintoma de 80 columnas. Asi que la compensacion vale para los dos
	// anchos del modo ancho; el de 32 columnas no se toca.
	wire [6:0] attr_col_80 = (scr_col_80!=7'd0) ? scr_col_80-7'd1
															 : scr_col_80;
	// HiRes nativo: fila de origen (fino Y) y columna 0-32 (la 32 es el hueco del NEWLINE, paso 33);
	// la fila 24 es la de entrada de abajo. Sin scroll es la misma cuenta de siempre.
	wire [15:0] attr_rel_addr = sf80_en ? (row_stride_80+attr_col_80)
													  : sfHR_en ? ({hr_src_row,5'b00000} + hr_src_row + scr_col1x)
													  : ({scr_row,5'b00000} + scr_row+scr_col2);
	// Sin override (de siempre): misma direccion que el caracter pero con
	// el bit 15 a 1, o sea $8000 + (direccion del caracter mod 32K) --
	// ata el color a vivir en el espejo de la pantalla, a $8000 de D_FILE.
	// Con el override de POKE 2059/2060/2061: base COMPLETAMENTE
	// independiente, direccion de 16 bits sin truncar ni forzar el bit 15.
	wire [15:0] attr_addr_m1 = attr_ovr_en
										 ? (ATTR_BASE_OVERRIDE+16'd1+attr_rel_addr)
										 : {1'b1,{DFILE_eff+16'd1+attr_rel_addr}[14:0]};
	
	// Con scroll horizontal fino la fila se lee una columna mas alla: la 32,
	// que en el DFILE es el byte de NEWLINE (la FPGA no lo trata como
	// especial, asi que el software puede poner ahi el relleno del hueco).
	// El indice de columna sale de un contador de ranura explicito
	// (sf_col_idx, 0..32) en vez de derivarlo de bits de pixel_cnt: asi no
	// depende de anchos ni de signos, que es donde fallaba antes (se colaba un
	// +32 en TODAS las ranuras y la pantalla entera se direccionaba una
	// columna antes y una fila mas tarde).
	// Con sf_hscroll==0, o en una fila con el scroll desactivado por POKE
	// 2091/2092/2093, se usa scr_col y queda exactamente como antes.
	wire [5:0] scr_col_x = hscroll_active ? sf_col_idx : {1'b0,scr_col};
	// DFILE_eff (no DFILE): ver POKE 2096/2097/2098 mas arriba.
	wire [15:0] char_addr = DFILE_eff+16'd1+{scr_row,5'b00000} + scr_row+scr_col_x;
	wire [15:0] scan_addr = sfHR_en? {vpage,hr_off}:	// superfast HR native mode (front si dbuf), con scroll fino: ver lin_scroll_addr.v
									sfSP_en?	{vpage,sp_bm_addr}: // superfast HR spectrum mode (front si dbuf), con scroll fino: ver spec_scroll_addr.v
									SEL_256CHARS? {ROMTABLE[15:11],char_latch_fast[7],char_latch_fast[6],char_latch_fast[5:0],line_cnt_b}: // 256 chars: tabla alineada a 2K
									{ROMTABLE[15:10],SEL_128CHARS?char_latch_fast[7]:ROMTABLE[9],char_latch_fast[5:0],line_cnt_b}; //superfast textmode
									
	reg [1:0] beeper_reg = 0;
	// Captura sincrona (TW/T3 del OUT), ver "CAPTURA DE ESCRITURAS DEL Z80".
	always@(negedge iclock or negedge nRESET)
	begin
		if (nRESET==0) begin
			sp_border <= 3'h7;
			beeper_reg <= 2'b0;
		end else if (cs_SPULA) begin
			sp_border <= data[2:0];
			beeper_reg <= data[4:3];
		end
	end
	
	always@(posedge pixel_clk)
	begin
		if (pixel_cnt_debug==pixel_cnt)
		begin
			// 3 = low attr address
			// 4 = high attr address
			// 5 = low char address
			// 6 = high high address
			// 7 = scr_col 
			// 8 = scr_row 
			// 9 = attr
			// 10 = char
			// 11 = isborder
			scr_col_debug <= scr_col;
			scr_row_debug <= scr_row;
			char_latch_fast_debug <= char_latch_fast_cur;
			char_latch_fast_addr_debug <= char_latch_fast_addr_cur;
			attr_latch_fast_debug <= attr_latch_fast_cur;
			attr_latch_fast_addr_debug <= attr_latch_fast_addr_cur;
			isborder_debug <= isborder_cur;
		end
		if ((sf80_en ? (((pixel_cnt-10'd4) >= SCR_START_X_80) && ((pixel_cnt-10'd4) <= SCR_END_X_80))
						: (((pixel_cnt_sf-4) >= SCR_START_X) && ((pixel_cnt_sf-4) <= scr_end_x_sf))) &&
			(line_cnt >= SCR_START_Y) && (line_cnt <= SCR_END_Y))
		begin
			case (col_cnt_b)
				6: begin
				   // cambiar por 7:3 para eliminar el warning
					scr_row = {line_cnt-SCR_START_Y}[8:3];
					scr_col = {pixel_cnt_sf+0-SCR_START_X}[8:3];
					scr_col1 = {pixel_cnt_sf-6-SCR_START_X}[8:3];
					scr_col1x = {pixel_cnt_sf-6-SCR_START_X}[8:3];
					scr_col2 = {pixel_cnt_sf-6-SCR_START_X}[8:3];
					// PRUEBA modo ancho: mismo indice de fila (scr_row), columna
					// aparte. Con 8 pixeles se saca dividiendo por 8 (gratis,
					// truncando); con 7 no hay division posible, se usa el
					// contador explicito col80_idx.
					scr_col_80 = char7_en ? col80_idx
												 : {pixel_cnt-SCR_START_X_80}[9:3];
					v_addr = sf80_en ? char_addr_80 : char_addr;
				end
				7: begin
					v_addr = sf80_en ? char_addr_80 : char_addr;
					char_latch_fast  = v_dout;
					char_latch_fast_cur = v_dout;
					char_latch_fast_addr_cur = sf80_en ? char_addr_80 : char_addr;
				end
				0: begin
					if (color_mode==1'b0) v_addr = attr_addr_m0;
					else v_addr = attr_addr_m1;
					// Avanzar el indice para la siguiente ranura, SALTANDO el
					// primer grupo de la fila: la captura del primer grupo se
					// pierde en el calentamiento del pipeline (su pulso de carga
					// cae antes del umbral SCR_START_X+12), asi que la pantalla
					// muestra las capturas 2..34. Releyendo la columna 0 en el
					// grupo perdido, lo mostrado queda 0,1,...,32 (comprobado
					// sobre hardware: sin este salto todo salia corrido una
					// columna, empezando en DFILE+2).
					if (sf_col_started) sf_col_idx = sf_col_idx + 1'b1;
					sf_col_started = 1'b1;
				end
				1: begin
					if (color_mode==1'b0) v_addr = attr_addr_m0;
					else v_addr = attr_addr_m1;
					attr_latch_fast = v_dout;
					attr_latch_fast_cur = v_dout;
					attr_latch_fast_addr_cur = v_addr;
				end
				2: v_addr = scan_addr;
				3: begin
					v_addr = scan_addr;
					if (sf80_en ? (pixel_cnt >= SCR_START_X_80+12) : (pixel_cnt_sf >= SCR_START_X+12)) load_enable_fast = 1'b1;
				end
				5: load_enable_fast = 1'b0;
			endcase
			// Avanzar la fase de 7 DESPUES del case, para que el case haya
			// visto la fase de este ciclo. Al envolver, siguiente columna.
			if (char7_en) begin
				if (phase7 == 3'd6) begin
					phase7 = 3'd0;
					col80_idx = col80_idx + 1'b1;
				end else phase7 = phase7 + 1'b1;
			end
		end else begin
			char_latch_fast = 0;
			sf_col_idx = 6'd0;		// fuera de la ventana: reinicia la fila
			sf_col_started = 1'b0;
			phase7 = 3'd0;				// idem para la cadencia de 7 pixeles
			col80_idx = 7'd0;
		end
	end

	wire [1:0] int_state;
`ifdef TRACE
//	parameter trace_depth = 32;
//	parameter trace_width = 4;
//
//	reg sending_trace = 0;
//	reg trace_data_rdy = 0;
//	reg prev_micro_db_clk = 1;
//	reg [7:0] trace [0:trace_depth*trace_width-1];
//	reg [8:0] trace_pos = 0;
//	reg trace_mode = 0;
//	reg [15:0] trace_ini_addr = 0;
//	
//	wire trace_start = ~nM1 && ~nMREQ && int_out_en;  //(Addr ==  trace_ini_addr);
//	reg old_nRD = 0;
//	
//	always@(posedge nCLOCK or negedge nRESET)
//	begin
//		if (~nRESET) begin
//			trace_mode <= 0;
//			trace_pos <= 0;
//			sending_trace <= 0;
//			trace_data_rdy <= 0;
//		end else begin
//			old_nRD <= nRD;
//			if (old_nRD & ~nRD) begin
//				if (trace_start) begin
//					trace_mode <= 1;
//					trace[0] <= Addr[15:8];
//					trace[1] <= Addr[7:0];
//					trace[2] <= data;
//					trace[3] <= {nM1,nRD,nWR,nRFSH,nIORQ,int_state};
//					trace_pos <= trace_width;
//				end else if (~nMREQ & trace_mode) begin
//					trace[trace_pos] <= Addr[15:8];
//					trace[trace_pos+1] <= Addr[7:0];
//					trace[trace_pos+2] <= data;
//					trace[trace_pos+3] <= {nM1,nRD,nWR,nRFSH,nIORQ,int_state};
//					if(trace_pos>=trace_depth*trace_width) begin
//						trace_mode<=0;
//						sending_trace <= 1;
//						trace_pos <= 0;
//						prev_micro_db_clk <= ~MICRO_DB_CLK;
//						trace_data_rdy <= 1;
//					end else trace_pos <= trace_pos+trace_width;
//				end
//			end
//			if (sending_trace) begin
//				if (trace_pos >= trace_depth*trace_width) begin
//					sending_trace <= 0;
//					trace_pos <= 0;
//					trace_data_rdy <= 0;
//				end else	if (MICRO_DB_CLK!=prev_micro_db_clk) begin 
//					prev_micro_db_clk <= MICRO_DB_CLK;
//					debug_data <= trace[trace_pos];
//					trace_pos <= trace_pos+1;
//					trace_data_rdy <= 1;
//				end else trace_data_rdy <= 0;
//			end
//			debug_rdy_delayed[7:0] <= {debug_rdy_delayed[6:0], DEBUG_RDY};
//			if (debug_mode)
//			begin
//				// POKE 1024,x
//				// x = 0 -> DFILE low
//				// x = 1 -> DFILE high
//				// x = 2 -> char_latch fast addr low
//				// x = 3 -> char_latch fast addr high
//				// x = 4 -> char_latch fast
//				// x = 5 -> shift register fast addr low
//				// x = 6 -> shift register fast addr high
//				// x = 7 -> shift register fast 
//				if (Addr==1024)
//				begin
//					if (data==0) debug_data <= DFILE[7:0];
//					if (data==1) debug_data <= DFILE[15:8];
//					if (data==2) debug_data <= char_latch_fast_addr_debug[7:0];
//					if (data==3) debug_data <= char_latch_fast_addr_debug[15:8];
//					if (data==4) debug_data <= char_latch_fast_debug;
//					if (data==5) debug_data <= shift_register_fast_addr_debug[7:0];
//					if (data==6) debug_data <= shift_register_fast_addr_debug[15:8];
//					if (data==7) debug_data <= shift_register_fast_debug;
//					if (data==8) debug_data <= attr_latch_fast_debug;
//					if (data==9) debug_data <= attr_latch_fast_addr_debug[7:0];
//					if (data==10) debug_data <= attr_latch_fast_addr_debug[15:8];
//				end
//			end
//			// 1100/1 = pixel_cnt, 1102/3=line_cnt
//			if ((Addr==1100)&&(nMREQ==0)&&(nWR==0)) debug_param1 <= data;
//			if ((Addr==1101)&&(nMREQ==0)&&(nWR==0)) debug_param2 <= data;
//			if ((Addr==1102)&&(nMREQ==0)&&(nWR==0)) debug_param3 <= data;
//			if ((Addr==1103)&&(nMREQ==0)&&(nWR==0)) debug_param4 <= data;
//		end
//	end
//	
//	assign debug_mode = ((Addr==1024) &&(nMREQ==0)&&(nWR==0))||debug_capture_done;  
//	assign DEBUG_RDY = debug_mode || trace_data_rdy;
//	
//	assign debug_rdy_long = |(debug_rdy_delayed);
`else 
assign DEBUG_RDY = 1'b0;
`endif
	// char counters
	reg [5:0] nM1_clk_cnt = 0;
	reg nM1_falling;
	reg prev_nM1;
	always @(posedge system_clk)
	begin
		if ((nM1==0) && (prev_nM1==1))
		begin
			nM1_falling <= 1;
			prev_nM1 <= 0;
		end else begin
			if (nM1==1) prev_nM1 <= 1;
			nM1_falling <= 0;
		end
	end

	always @(posedge clk6_5 or posedge nM1_falling) 
	begin
		if (nM1_falling==1) nM1_clk_cnt <= 1'b0;
		else nM1_clk_cnt <= nM1_clk_cnt+1'b1;
	end
	
	wire m1_cycle = ~(nMREQ | nM1);
	reg m1cycle_delayed = 0;
	reg m1_cycle_T3 = 0;
	reg m1_cycle_T4 = 0;

	always@(posedge iclock)
	begin
		m1cycle_delayed <= m1_cycle;
	end
	
	always@(posedge iclock)
	begin
		m1_cycle_T3 <= m1cycle_delayed;
		m1_cycle_T4 <= m1_cycle_T3;
	end

//*************** nRFSH *******************************
//	wire M1clk = nM1 & iclock;
//	reg [1:0] rfsh_cnt;
//	always @(posedge M1clk or negedge nM1) begin
//		if (~nM1) rfsh_cnt <= 0;
//		else if (rfsh_cnt != 3) rfsh_cnt <= rfsh_cnt + 1'b0;
//	end  
//	wire rfsh = rfsh_cnt[1] ^ rfsh_cnt[0]; // CNT == 1 or CNT == 2
//	wire nrfsh = ~rfsh;
	
	// IO-READ-WRITE
	wire nIORD = nRD | nIORQ;
	wire nIOWR = nWR | nIORQ;

	reg NMIon = 0;
	
	wire hsync;
	wire nHSYNC = ~hsync;
	reg VSYNC_zx81 = 1;
	wire VSYNC_gen = line_cnt < 8;
	wire vsync = ~sfast_mode_en ? VSYNC_zx81 : VSYNC_gen;
	// las hojas de sprites cambian de bloque solo durante el VSYNC (ver POKE 2129)
	always @(posedge system_clk) if (vsync) spr_base <= spr_base_w;
	wire backporch;

	// HSYNC GENERATOR
	wire HSYNCcnt_reset = sfast_mode_en?1'b1:(nM1 | nIORQ);
	wire HSYNCcnt_clk =  ~iclock;
	
	// PRUEBA 80 columnas: linea de 828 ciclos de pixel_clk (el doble de 414)
	// para mantener la misma duracion real de linea a 13MHz que a 6.5MHz.
	always @(posedge pixel_clk or negedge HSYNCcnt_reset)
	begin
		if (HSYNCcnt_reset==0) pixel_cnt <= 0;
		else pixel_cnt <= (pixel_cnt == (sf80_en?10'd827:10'd413))? 10'd0: pixel_cnt + 1'b1;
	end
	
	// PRUEBA 80 columnas: 64 ciclos de sync (misma duracion real que los 32
	// a 6.5MHz), pero ADELANTADOS en la linea. El modo de 32 columnas deja
	// 32 ciclos de front porch antes del sync (4.9us a 6.5MHz), tres veces
	// mas de lo que pide PAL (1.65us); al doblarlo para 80 columnas ese
	// despilfarro se convertia en 64 ciclos y dejaba la zona util en solo
	// 632 ciclos (196..827), menos que los 640 que ocupan 80 caracteres.
	// Empezando el sync en HSYNCcnt 11 (pixel_cnt 22) el front porch queda
	// en 22 ciclos (1.7us, correcto para PAL) y la zona util pasa a 674
	// ciclos (154..827), suficientes para los 640 mas borde a los dos
	// lados. La duracion total de la linea NO cambia (828), asi que el
	// sincronismo se mantiene igual de estable.
	assign hsync = sf80_en ? ((HSYNCcnt>=11) && (HSYNCcnt<=42)) : ((HSYNCcnt>=16) &&  (HSYNCcnt<=31));
	// VSYNC & NMI CONTROL
	wire nFE_port_RD = nIORD | A0;
	wire VSYNCset = ~(nFE_port_RD | NMIon);
	wire VSYNCreset = ~nIOWR;
	always @(posedge VSYNCset or posedge VSYNCreset)
	begin 
		if (VSYNCreset == 1) VSYNC_zx81 <= 0;
		else VSYNC_zx81 <= 1;
	end
	
	wire NMIset = ~A0 & ~nIOWR;
	wire NMIreset = ~A1 & ~nIOWR;
	always @(posedge NMIset or posedge NMIreset)
	begin
		if (NMIreset==1) NMIon  <= 0;
		else NMIon <= 1;
	end
	
	reg old_vsync;
	reg old_hsync;
	always @(posedge system_clk)
	begin
		old_vsync <= VSYNC_zx81;	
		if (old_vsync & ~VSYNC_zx81) begin
			if (~sfast_mode_en) line_cnt <= 9'b0;
		end else begin
			old_hsync <= hsync;
			if (~old_hsync & hsync)
			begin
				line_cnt <= (line_cnt == 9'd311)?9'b0:line_cnt + 9'b1; 
			end;
		end
	end

	// normal video
	always @(posedge system_clk)
	begin
		if (char_latch_enable)
		begin
			if (~NOP_en) begin
				char_latch <= data;
				attr_latch <= shadowram_dout;
			end
		end
	end

	// NOP forzado: se muestrea UNA sola vez por M1, en el flanco de bajada
	// de T2 (subida de iclock = nCLOCK, reloj invertido). Es el unico flanco
	// con MREQ y M1 bajos y RFSH alto: en T1 MREQ aun no ha bajado y en T3
	// RFSH ya esta activo. Direccion estable y opcode en el bus. Antes se
	// muestreaba a system_clk todo el tiempo que MREQ estaba bajo, y la
	// ultima muestra pillaba el paso a la direccion de refresco I*256+R: con
	// I >= $80 (WRX en memoria alta, p.ej. H.E.R.O. con I=$AE-$C6) A15 salia
	// a 1 y codigo normal en $4xxx cargaba el registro de desplazamiento con
	// el dato de refresco -> trozos de la pantalla en el borde, moviendose
	// con R.
	always @(posedge iclock)
	begin
		if (~nMREQ & ~nM1 & nRFSH) begin
			forced_NOP_cycle <= forced_NOP_start;
		end
	end

	wire forced_NOP_T4 = forced_NOP_cycle & m1_cycle_T4;
	wire load_enable = forced_NOP_T4 & nMREQ;
	
	// border is active 7 pixelclocks after NOP cycle
	reg [7:0] forced_nop_delayed = 0;
	always@(posedge pixel_clk)
	begin
		forced_nop_delayed[0] <= forced_NOP_T4; 
		forced_nop_delayed[1] <= forced_nop_delayed[0]; 
		forced_nop_delayed[2] <= forced_nop_delayed[1]; 
		forced_nop_delayed[3] <= forced_nop_delayed[2]; 
		forced_nop_delayed[4] <= forced_nop_delayed[3]; 
		forced_nop_delayed[5] <= forced_nop_delayed[4]; 
		forced_nop_delayed[6] <= forced_nop_delayed[5]; 
		forced_nop_delayed[7] <= forced_nop_delayed[6]; 
	end
	
	reg isborder = 1;
	wire isborder_sp;
	reg [7:0] ishalt_delayed = 0;
	always@(posedge pixel_clk)
	begin
		ishalt_delayed[0] <= char_latch[6]; 
		ishalt_delayed[1] <= ishalt_delayed[0]; 
		ishalt_delayed[2] <= ishalt_delayed[1]; 
		ishalt_delayed[3] <= ishalt_delayed[2]; 
		ishalt_delayed[4] <= ishalt_delayed[3]; 
		ishalt_delayed[5] <= ishalt_delayed[4]; 
		ishalt_delayed[6] <= ishalt_delayed[5]; 
		ishalt_delayed[7] <= ishalt_delayed[6]; 
	end
	
	wire border_area = ~forced_nop_delayed[5];
	
	// Los fudges no son magicos: son el ciclo exacto en que sale el primer
	// pixel y aquel en que sale el ultimo, contados desde SCR_START_X_80.
	// La ventana se abre en +4; a partir de ahi la maquina recorre sus
	// estados y el primer grupo se pierde por el umbral +12 (ver mas
	// arriba), asi que carga el grupo 1:
	//   8 px: grupo 1 carga en su estado 3 (+19) -> primer pixel en +20;
	//         70*8 = 560 pixeles despues -> +580 = SCR_END_X_80(+567) + 13.
	//   7 px: grupo 1 carga en su estado 3 (+16) -> primer pixel en +18;
	//         80*7 = 560 pixeles despues -> +578 = SCR_END_X_80(+566) + 12.
	// El +18 (y no +17, que es lo que salia contando estados) esta medido
	// sobre hardware: con +17/+11 la ventana tenia el ancho correcto (560
	// en los dos casos) pero un ciclo adelantada, asi que gastaba un pixel
	// de mas por la izquierda -- invisible, cae en el borde -- y recortaba
	// uno por la derecha. Entre que el estado 3 dispara la carga y que el
	// shift_register empieza a sacar el bit 7 hay un ciclo mas.
	assign isborder_sp = sf80_en ?
					!((pixel_cnt>=SCR_START_X_80+(char7_en?10'd18:10'd20)) &&
					(pixel_cnt<SCR_END_X_80+(char7_en?10'd12:10'd13)) &&
					(line_cnt >=SCR_START_Y) && (line_cnt<=SCR_END_Y))
					: !((pixel_cnt>=SCR_START_X+20) && (pixel_cnt<SCR_END_X+13) &&
					(line_cnt >=SCR_START_Y) && (line_cnt<=SCR_END_Y));
					
	wire sp_inv = inverse_video || (sfSP_en && flassing_period && current_attr [7]);
	wire [3:0] sp_paper = {current_attr [5:3]!=0?current_attr [6]:0,current_attr [5:3]};
	wire [3:0] sp_ink = {current_attr [2:0]!=0?current_attr [6]:0,current_attr [2:0]};
	
	// OJO: "isborder" es un registro que SOLO se actualiza dentro de la rama
	// ~sfast_mode_en del generador de video (ver mas abajo), asi que en modo
	// Superfast se queda congelado con su ultimo valor (inicial = 1). Usarlo
	// ahi hacia que attr_cond creyera que TODA la pantalla es borde y pintara
	// con border_color, ignorando el atributo leido -> el color de Chroma no
	// se veia en Superfast texto ni en HiRes nativo (en Spectrum si, porque
	// ese si usaba isborder_sp). isborder_sp es combinacional y vale para los
	// tres submodos Superfast: el area activa es la misma.
	wire isborder_b = sfast_mode_en? isborder_sp: isborder;
	wire inv_b = sfSP_en? sp_inv: inverse_video;

	wire [4:0] attr_cond = {sfSP_en,sfast_mode_en,isborder_b,bpattern_en,inv_b};
	reg [7:0] attr_o;
	always@(posedge pixel_clk) begin
		casex (attr_cond) 
			// native/superfast mode paper area
			5'b0x0x0: attr_o <= {current_attr [3:0], 	current_attr [7:4]}; // normal
			5'b0x0x1: attr_o <= {current_attr [7:4], 	current_attr [3:0]};	// inverse
			// native/superfast mode border area
			5'b0x10x: attr_o <= {border_color, 			border_color};			// no pattern
			5'b0x110: attr_o <= {border_ink, 			border_color};			// pattern, normal
			5'b0x111: attr_o <= {border_ink, 			border_color};			// pattern, inverse
			// spectrum mode paper area
			5'b1x0x0: attr_o <= {sp_ink, 					sp_paper}; 				// normal
			5'b1x0x1: attr_o <= {sp_paper, 				sp_ink};					// inverse
			// spectrum mode border area
			5'b1x10x: attr_o <= {sp_border, 				sp_border};				// no pattern
			5'b1x110: attr_o <= {border_ink, 			sp_border};				// pattern, normal
			5'b1x111: attr_o <= {border_ink, 			sp_border};				// pattern, inverse
		endcase
	end
	// Color de sprites: se aplica DESPUES de que attr_o resuelva el modo
	// (CHROMA o SPECTRUM), asi que vale para los dos sin logica adicional.
	assign {ink_active,paper_active} = sprite_active_final ? sprite_color_final : attr_o;
						
	
	reg [7:0] current_attr;
	always @(posedge pixel_clk)
	begin
		if (~sfast_mode_en)											// standard zx81 video mode
		begin	
			serial_output <= inverse_video?shift_register[7]:~shift_register[7];
			shift_register <= {shift_register[6:0],1'b0};
			old_load_enable <= load_enable;	
			if (~old_load_enable & load_enable) begin
				if (char_latch[7]) shift_register <= ~data;
				else shift_register <= data;
				if (color_mode==1'b0) current_attr <= shadowram_dout;
				else current_attr <= attr_latch;
				isborder <= 0;
				border_pixel_cnt <= 1;
			end else begin
				if (ishalt_delayed[5]) begin
					isborder <= 1;
				end
				if (bpattern_en) begin
					if ((isborder || ishalt_delayed[5]) && (border_pixel_cnt==3'b000))
						shift_register <= border_char[line_cnt[2:0]];
				end
				if (HSYNCcnt==16'd31) border_pixel_cnt <= border_pixel_cnt + 2'd2;
				else border_pixel_cnt <= border_pixel_cnt + 1'd1;
			end
		end
		// super fast mode
		else begin
			serial_output <= inverse_video?shift_register[7]:~shift_register[7];
			shift_register <= {shift_register[6:0],1'b0};
			old_load_enable_fast <= load_enable_fast;	
			if (~old_load_enable_fast & load_enable_fast) begin
				current_attr <= attr_latch_fast;
				
				if (char_latch_fast[7] && !sfSP_en && !sfHR_en) shift_register <= ~v_dout;	// inverse solo en TEXTO; en Spectrum/HiRes v_dout es pixel raw
				else shift_register <= v_dout;
				border_pixel_cnt <= 0;
			end else begin
				if (bpattern_en) begin
					if ((isborder_sp/* || ishalt_delayed[5]*/) && (border_pixel_cnt==3'b111))
						shift_register <= border_char[line_cnt_b[2:0]];
				end
				// PRUEBA 80 columnas: este pulso de resincronizacion de fase
				// (+2 en vez de +1) cae en el ULTIMO ciclo del pulso de
				// HSYNC, igual que en 32 columnas (ahi es 31 porque hsync es
				// 16-31). En 80 columnas hsync es 11-42, asi que el ultimo
				// ciclo es 42.
				if (sf80_en ? (HSYNCcnt==16'd42) : (HSYNCcnt==16'd31)) border_pixel_cnt <= border_pixel_cnt + 2'd2;
				else border_pixel_cnt <= border_pixel_cnt + 1'd1;
			end
		end
	end
	
	// PRUEBA 80 columnas: mismos 68 ciclos de back porch (5.2us, igual que
	// los 34 a 6.5MHz), justo detras del sync adelantado -> HSYNCcnt 43-76
	// (pixel_cnt 86..153). La zona util empieza por tanto en 154.
	assign backporch = sf80_en ? ((HSYNCcnt>=43) && (HSYNCcnt<=76)) : (HSYNCcnt >=  32 && HSYNCcnt <= 48); //HSYNCcnt[7:4]==7'b0010;
	// sprites: se dibujan encima de fondo/borde, en cualquier modo de video.
	// Ojo con la polaridad: aqui video=1 es PAPEL y video=0 es TINTA (ver
	// serial_output = ~shift_register[7] y cred = ~video? ink: paper mas
	// abajo), asi que el bit del sprite se invierte -- un bit a 1 en los datos
	// del sprite debe pintar tinta, igual que un bit a 1 en el char/HiRes.
	wire video = sprite_active_final ? ~sprite_pixel_final : serial_output; //~sfast_mode_en?serial_output:serial_output_fast;
	wire luminance =  ~(hsync | vsync );
	
	wire cred = ~video? ink_active[1]: paper_active[1];
	wire cgreen = ~video? ink_active[2]: paper_active[2];
	wire cblue = ~video? ink_active[0]: paper_active[0];
	wire cbright = ~video? ink_active[3]: paper_active[3];
//	wire cred = ~video;
//	wire cgreen = ~video;
//	wire cblue = ~video;
//	wire cbright = ~video;

	wire ncsync = ~vsync&~hsync&~backporch;
	// Modo 160x100 a 8 bpp: los cuatro pines salen de mode160 (PDM a 104 MHz); en los demas modos, como siempre
	wire m160_r, m160_g, m160_b, m160_w;
	wire pal16_use = pal16_en & color_enable;			// la paleta de 16 solo cuenta con el color encendido
	mode160 mode160_inst (
		.clk(system_clk), .clk104(CLK104), .rst(~nRESET), .en(sf160_en), .m4(sf160_4bpp), .win_first(win_first), .win_last(win_last),
		.spr_hit(sprite_hit), .spr_x(m160_spr_x), .spr_y(m160_spr_y), .spr_row_ok(m160_row_ok),
		.txt_en(txt_en), .txt_col(txt_col), .txt_font(ROMTABLE[15:11]),
		.vofs(m160_vofs), .vring(m160_vring), .hofs(m160_hofs), .hring(m160_hring),
		.pixel_cnt(pixel_cnt), .line_cnt(line_cnt), .x_start(SCR_START_X_80 + 10'd36 + {6'b0,m160_xadj}), .base_blk(HFILE[15:13]),
		.v_dout(v_dout), .v_addr(v_addr_160),
		.wclk(iclock), .pal_idx_wr(pal_idx_wr), .pal_lo_wr(pal_lo_wr), .pal_hi_wr(pal_hi_wr), .pal16_hi_wr(pal16_hi_wr), .wdata(data),
		.blank_n(ncsync), .border(border_color), .pal16_en(pal16_use), .c4({cbright, cgreen, cred, cblue}),
		.vred(m160_r), .vgreen(m160_g), .vblue(m160_b), .vbright(m160_w),
		.img_on_o(), .idx_cur_o(), .lvl_o(), .lvl16_o());
	wire m160_sel = sf160_en | pal16_use;				// salida de mode160: el modo 160x100 o la paleta de 16 colores
	assign VRED = m160_sel ? m160_r : color_enable? cred &ncsync: video&ncsync;
	assign VGREEN = m160_sel ? m160_g : color_enable? cgreen&ncsync: video&ncsync;
	assign VBLUE = m160_sel ? m160_b : color_enable? cblue&ncsync: video&ncsync;
	assign BRIGHT = m160_sel ? m160_w : color_enable? cbright&ncsync:1'b0&ncsync;
	
	assign CSYNC = luminance;
/********************************************/


// ***************************************************
//    INTERRUPTS SIMULATION
// ***************************************************

	// POKE 2040: se registra en el flanco de subida de T3 (ver "CAPTURA DE
	// ESCRITURAS DEL Z80") y sim_int recibe un pulso limpio de un ciclo de
	// reloj del Z80, en vez de la condicion combinacional cruda (con D0
	// muestreado a system_clk mientras duraba /WR).
	reg enable_int = 1'b0;
	reg disable_int = 1'b0;
	always @(negedge iclock or negedge nRESET) begin
		if (nRESET == 1'b0) begin
			enable_int <= 1'b0;
			disable_int <= 1'b0;
		end else begin
			enable_int <= !blk0_ram && ~nMREQ && ~nWR && (Addr==16'd2040) && D0;
			disable_int <= !blk0_ram && ~nMREQ && ~nWR && (Addr==16'd2040) && ~D0;
		end
	end
	reg [15:0] int_addr = 16514;
	wire [7:0] int_data_out;
	wire int_out_en;
	wire int_enabled;
	wire int_dataout_en = int_out_en & ~nRD & ~nMREQ;
	reg int_mode = 1'b0;
	wire int_signal;
	wire vborder = !((line_cnt >=SCR_START_Y) && (line_cnt<=SCR_END_Y));

	assign int_signal = (int_mode==1'b0)? vsync:vborder;

	wire poke_wr_int = !blk0_ram && (nMREQ==1'b0) && (nWR==1'b0) && (Addr >= 16'd2038) && (Addr <= 16'd2039);

	// POKE 2038,int_addr_low	-> set low part of la rutina de interrupciones simuladas
	// POKE 2039,int_addr_high	-> set high part de la rutina de interrupciones simuladas
	// POKE 2040,1/0			-> enable_int / disable_int (interrupciones simuladas en Superfast, con DI:
	//							RST 38h inyectado en un limite de instruccion con cada VSYNC; los HALT
	//							esperan al VSYNC, ver sim_int.v)
	always@(negedge iclock or negedge nRESET) begin
		if (nRESET == 1'b0) begin
			int_mode <= 0;
		end else if (poke_wr_int) begin
			if (Addr == 16'd2038) int_addr[7:0] <= data;
			if (Addr == 16'd2039) int_addr[15:8] <= data;
		end
	end
	
	
	// Detector de limites de instruccion: sigue las M1 y sabe si la
	// siguiente empieza una instruccion, que es donde sim_int puede inyectar
	// su RST 38h. Puerto del depurador $3FEF (ver sim_int.v).
	wire [7:0] m1t_data;
	wire [63:0] mouse_vec;		// el raton (mouse_regs.v) para el indice 20 de $3FEF
	wire m1t_boundary;
	wire m1t_index;
	wire m1t_rd = ~nIORD & (Addr == 16'h3FEF);
	m1_tracker m1_tracker_inst (
		.iclock(iclock),
		.nreset(nRESET),
		.nM1(nM1),
		.nMREQ(nMREQ),
		.nRFSH(nRFSH),
		.data(data),
		.boundary(m1t_boundary),
		.index_prefix(m1t_index)
	);

	seg_tracker seg_tracker_inst (
		.iclock(iclock), .nreset(nRESET),
		.nM1(nM1), .nMREQ(nMREQ), .nRFSH(nRFSH), .nRD(nRD), .nIORQ(nIORQ),
		.skip(tr_skip), .data(data),
		.opnd(seg_opnd), .stk(seg_stk), .rmw(seg_rmw)
	);

	sim_int sim_int_inst (
		.iclock(iclock),
		.nreset(nRESET),
		.enable_int(enable_int),
		.disable_int(disable_int),
		.superfast_mode(sfast_mode_en),
		.vsync(vsync),
		.boundary(m1t_boundary),
		.index_prefix(m1t_index),
		.int_addr(int_addr),
		.addr(Addr),
		.data(data),
		.nRD(nRD),
		.nWR(nWR),
		.nM1(nM1),
		.nMREQ(nMREQ),
		.nIORQ(nIORQ),
		.nRFSH(nRFSH),
		.dbg_loaded(dbg_loaded),
		.dbg_pause_tgl(dbg_pause_tgl),
		.joy_up_n(UP),
		.joy_down_n(DOWN),
		.data_out(int_data_out),
		.enable_out(int_out_en),
		.enabled(int_enabled),
		.state(int_state),
		.dbg_win(dbg_win),
		.dbg_mon(dbg_mon),
		.seg_en(seg_en),
		.port_out(m1t_data),
		.bram_rd(dbg_bram_rd),
		.bram_wr(dbg_bram_wr),
		.bram_ptr(dbg_bram_ptr),
		.bram_data(shadowram_dout),
		.chroma_reg(chroma_mode_reg),
		.ay_sel_a(ay_sel_o[1]),
		.ay_sel_b(ay_sel_o[0]),
		.sram_wr(nRESET & ~nWRx),		// paginas escritas: una escritura de la CPU en la SRAM
		.sram_page(sram_page),
		.dirty_clr(dbg_dirty_clr),
		.trace_en(dbg_trace),
		.tr_skip(tr_skip),
		.tr_ptr(tr_ptr),
		.vid_status({dbuf_en, attr_ovr_en, dfile_ovr_en, sf80_char7, sf80_en, sfSP_en, sfHR_en, sfast_mode_en}),
		.vid_front(front_blk),
		.blk0_w(block0Writable),
		.cfg_flags({dbg_loaded, PORTS_LOCKED, SEL_256CHARS, SEL_128CHARS, FULL_PAGING, nQS_en, nMODE48K, EN_MC45}),
		.cfg_raw(cfg_raw),
		.tr_go(tr_go),
		.tr_pc(tr_pc),
		.scr_fine_y(scr_fine_y),
		.scr_reg_top(scr_reg_top),
		.scr_reg_bot(scr_reg_bot),
		.scr_cmd(scr_cmd),
		.scr_cmd_tog(scr_cmd_tog),
		.scr_tstart(mot_tstart),
		.scr_tdone(mot_tdone),
		.mouse_regs(mouse_vec)
	);

	// Traza: escribe en la sombra lo que decide sim_int
	trace_wr trace_wr_inst (
		.clk(system_clk),
		.tr_go(tr_go),
		.tr_pc(tr_pc),
		.ptr(tr_ptr),
		.we(tr_we),
		.waddr(tr_waddr),
		.wdata(tr_wdata)
	);


// ***************************************************
//		MEMORY MAPPER
// ***************************************************
		wire mapper_port_wr = A7&A6&A5&~A4&~A3&A2&A1&A0&~nIORQ&~nWR;
		wire mapper_port_rd = A7&A6&A5&~A4&~A3&A2&A1&A0&~nIORQ&~nRD;
	 
		reg [5:0] block[0:7];
		reg [2:0] rowcnt;
		reg [6:0] ram_data_latch;
		
		// Pseudo-bloque 8 (data=08h, D3=1) = control del double buffer por puerto.
		// Solo con FULL_PAGING o tras $2056 (block0Writable), para no colisionar
		// con escrituras legitimas de half paging (pagina impar -> bloque 0
		// comparte el patron x8h).
		wire dbuf_port_wr = mapper_port_wr && (D3&~D2&~D1&~D0) && (FULL_PAGING || block0Writable);

		// mapper port -- captura sincrona en TW/T3 del OUT (ver "CAPTURA DE
		// ESCRITURAS DEL Z80"); las dos muestras escriben el mismo valor.
		always @(negedge iclock or negedge nRESET)
		begin
			if (nRESET==1'b0)
			begin
				block[0] <= 6'd0;
				block[1] <= 6'd1;
				block[2] <= 6'd2;
				block[3] <= 6'd3;
				block[4] <= 6'd4;
				block[5] <= 6'd5;
				block[6] <= ~nMODE48K?6'd6:6'd2;
				block[7] <= ~nMODE48K?6'd7:6'd3;
			end else if (mapper_port_wr) begin
				// pseudo-bloque 8: no tocar la tabla de bloques
				if (!((D3&~D2&~D1&~D0) && (FULL_PAGING || block0Writable)))
					block[{D2,D1,D0}] <= FULL_PAGING ? {A13,A12,A11,A10,A9,A8} : {1'b0,D7,D6,D5,D4,D3};
			end
		end

		wire [7:0] mapper_data = block[{A10,A9,A8}];

		// SEGMENTOS (claude/planning/segmentos_z80.md)
		// OUT (C),A con BC = $C0EF + 256*r: r = 0 CS, 1 DS, 2 ES, 3 SEGMASK, 4 SS
		reg [5:0] seg_cs = 6'd0, seg_ds = 6'd0, seg_es = 6'd0, seg_ss = 6'd0;
		reg [7:0] seg_mask = 8'd0;
		wire seg_port = (Addr[7:0] == 8'hEF) && (Addr[15:11] == 5'b11000) && (Addr[10:8] <= 3'd4);	// $C0EF-$C4EF
		wire seg_port_wr = seg_port & ~nIOWR;
		wire seg_port_rd = seg_port & ~nIORD;
		always @(negedge iclock or negedge nRESET) begin
			if (nRESET == 1'b0) begin
				seg_cs <= 6'd0; seg_ds <= 6'd0; seg_es <= 6'd0; seg_ss <= 6'd0; seg_mask <= 8'd0;
			end else if (seg_port_wr) begin
				case (Addr[10:8])
					3'd0: seg_cs <= data[5:0];
					3'd1: seg_ds <= data[5:0];
					3'd2: seg_es <= data[5:0];
					3'd3: seg_mask <= data;
					default: seg_ss <= data[5:0];
				endcase
			end
		end
		wire [7:0] seg_rd_data = (Addr[10:8] == 3'd0) ? {2'b00, seg_cs} :
		                         (Addr[10:8] == 3'd1) ? {2'b00, seg_ds} :
		                         (Addr[10:8] == 3'd2) ? {2'b00, seg_es} :
		                         (Addr[10:8] == 3'd3) ? seg_mask : {2'b00, seg_ss};
		wire map_or_seg_rd = mapper_port_rd | seg_port_rd;
		wire [7:0] map_or_seg_data = seg_port_rd ? seg_rd_data : mapper_data;

		// --- DOUBLE BUFFER: registro de control (unico driver de dbuf_en/front_blk/auto_blit_en) ---
		// Dos vias de escritura:
		//  a) POKE 2057 via MMIO (muere tras $2056):
		//       168+blk (10101BBB) = ON modo AUTO (con blit),   85 = OFF
		//       200+blk (11001BBB) = ON modo MANUAL (sin blit)
		//  b) pseudo-bloque 8 del mapper: OUT (C),A con A=08h y B=valor
		//     valor: bit5 (32) = enable, bit4 (16) = modo MANUAL (1) / AUTO (0),
		//     bits2:0 = front_blk;  B=0 = OFF
		reg old_poke2057 = 1'b0;
		reg old_dbufport = 1'b0;
		// Las dos vias se registran en el flanco de subida de T3 (ver
		// "CAPTURA DE ESCRITURAS DEL Z80"): poke2057/dbuf_port_s son pulsos
		// limpios de un ciclo del Z80 y dbuf_val/dbuf_port_val guardan el
		// valor estable. Antes se detectaba el flanco de la condicion cruda a
		// system_clk y se leia 'data' en la primera muestra, justo al bajar /WR.
		reg poke2057 = 1'b0;
		reg dbuf_port_s = 1'b0;
		reg [7:0] dbuf_val = 8'd0;
		reg [4:0] dbuf_port_val = 5'd0;		// {A13,A12,A10,A9,A8}
		always @(negedge iclock) begin
			poke2057 <= poke_wr && (Addr == 16'd2057);
			dbuf_port_s <= dbuf_port_wr;
			if (poke_wr && (Addr == 16'd2057)) dbuf_val <= data;
			if (dbuf_port_wr) dbuf_port_val <= {A13,A12,A10,A9,A8};
		end
		always @(posedge system_clk) begin
			old_poke2057 <= poke2057;
			old_dbufport <= dbuf_port_s;
			if (~nRESET) begin
				dbuf_en <= 1'b0;
				auto_blit_en <= 1'b0;
			end else begin
				if (poke2057 & ~old_poke2057) begin
					if (dbuf_val[7:3]==5'b10101) begin		// 168+blk: AUTO
						dbuf_en      <= 1'b1;
						front_blk    <= dbuf_val[2:0];
						auto_blit_en <= 1'b1;
					end
					if (dbuf_val[7:3]==5'b11001) begin		// 200+blk: MANUAL
						dbuf_en      <= 1'b1;
						front_blk    <= dbuf_val[2:0];
						auto_blit_en <= 1'b0;
					end
					if (dbuf_val==8'd85) begin
						dbuf_en      <= 1'b0;
						auto_blit_en <= 1'b0;
					end
				end
				if (dbuf_port_s & ~old_dbufport) begin
					if (dbuf_port_val[4]) begin							// bit5 del valor (B) = enable
						dbuf_en      <= 1'b1;
						front_blk    <= dbuf_port_val[2:0];		// bits2:0 del valor = front_blk
						auto_blit_en <= ~dbuf_port_val[3];					// bit4 del valor (B): 0=AUTO, 1=MANUAL
					end else begin
						dbuf_en      <= 1'b0;
						auto_blit_en <= 1'b0;
					end
				end
			end
		end
// ************************************************
// 	CHAR GENERATOR
// ************************************************
		wire row_rst;
		wire sync;
		reg sync_clr;
		reg IC19B;
		reg IC18A;
		
// ************************************************
// 	MC45/M1NOT
// ************************************************
		// El circuito real que fuerza NOPs esta en el ZX81 (o en la tarjeta
		// de expansion), no aqui: cuando /M1=0, A15=1 y /HALT=1, ese circuito
		// pone a 0 el bus de datos. Es necesario para el modo NATIVO, que
		// genera video saltando a DFILE+$8000 y ejecutando NOPs hasta un
		// HALT real (el propio DFILE, en su espejo alto). MC45 (la senal
		// FISICA nHALT que sale de aqui) engaña a ese circuito forzando
		// /HALT=0, para poder ejecutar codigo de verdad en zonas de memoria
		// que se sepa que NUNCA van a coincidir con DFILE+$8000 -- de ahi
		// que solo cubra los bloques 4/5 (A14=0): DFILE nunca cae ahi en uso
		// normal, así que es seguro.
		//
		// POKE 2062,170 / 2062,85: extiende MC45 (con EN_MC45 tambien
		// activo) a TODA la zona alta, incluidos los bloques 6/7 -- pensado
		// para codigo propio en modos Superfast, donde nadie hace el salto a
		// DFILE+$8000 (el video se genera aparte, ver char_addr_80/
		// DFILE_eff) y por tanto los bloques 6/7 son seguros para ejecutar
		// codigo de verdad.
		//
		// PROBADO EN HARDWARE Y DESCARTADO: activarlo automaticamente con
		// sfast_mode_en (en vez de por POKE explicito) cuelga el BASIC
		// nativo en cuanto se activa Superfast, incluso en modo FAST. Causa
		// mas probable: en el mapeo por defecto (sin RAM48), los bloques 6/7
		// son ESPEJO FISICO de los bloques 2/3 (ver el reset de block[] en
		// el mapper: block[6]<=~nMODE48K?6:2, block[7]<=~nMODE48K?7:3), que
		// es donde vive el sistema de variables, el DFILE real y el propio
		// programa BASIC -- activar la extension en CUALQUIER Superfast
		// (incluida la demo estandar del sistema, no solo codigo propio)
		// mete la señal ahi sin que nadie lo haya pedido. Por eso el control
		// es un registro EXPLICITO, para que solo se active cuando el
		// programador sepa con certeza que va a ejecutar codigo propio en
		// 6/7 y que nada mas del sistema va a tocar esa zona mientras tanto.
		reg mc45_ext67 = 1'b0;
		wire mc45_ext67_wr = !blk0_ram && !PORTS_LOCKED && (nMREQ==1'b0) && (nWR==1'b0) && (Addr==16'd2062);
		always @(negedge iclock or negedge nRESET) begin
			if (nRESET==1'b0) mc45_ext67 <= 1'b0;
			else if (mc45_ext67_wr && data==8'd170) mc45_ext67 <= 1'b1;
			else if (mc45_ext67_wr && data==8'd85) mc45_ext67 <= 1'b0;
		end
		wire M1NOT_signal = ~nM1 & ~nMREQ & ~nRD & A15 & (mc45_ext67 | ~A14);
		assign nHALT = M1NOT_signal & EN_MC45? 1'b0: 1'bz;
		// Traza: no se apuntan las M1 del video (las que el ZX81 cambia por
		// NOP) ni las de un HALT de verdad (nHALT bajo sin que lo baje MC45)
		assign tr_skip = forced_NOP_start | (~nHALT & ~(M1NOT_signal & EN_MC45));

		// Forzar /HALT no basta para ejecutar en los bloques 6/7: el
		// direccionamiento fisico tiene ADEMAS un caso especial que, en modo
		// 48/56K, manda los ciclos M1 de $C000-$FFFF a las paginas de los
		// bloques 2/3 en vez de a las de 6/7 (ver mas abajo, en ADDRESSING).
		// Es el equivalente en modo 48K del espejo que en modo 32K hacen los
		// propios registros del mapper, y existe por la misma razon: que el
		// video NATIVO pueda leer el DFILE (bloques 2/3) al saltar a
		// DFILE+$8000. Sin quitarlo, el poke que escribes en el bloque 7 no
		// es el que la CPU acaba leyendo: lee el mismo offset de la pagina
		// del bloque 3.
		//
		// Los dos mecanismos van SIEMPRE juntos, de ahi este wire: encender
		// solo uno deja la maquina en un estado que no sirve para nada. Con
		// mc45_ext67 sin EN_MC45 se quitaria el espejo (rompiendo el video
		// nativo en modo 48K) sin forzar /HALT, asi que seguiria sin poder
		// ejecutarse nada ahi. Y con EN_MC45 solo (MC45 clasico, bloques
		// 4/5) el espejo tiene que seguir activo: A14=0 en $8000-$BFFF, asi
		// que ese caso especial ni los mira.
		wire mc45_exec67 = EN_MC45 & mc45_ext67;


// ************************************************
// 	ADDRESSING
// ************************************************

	reg old_vsync2;
	always@(posedge nCLOCK or negedge nRESET)
	begin
		if (nRESET == 0) begin
			DFILE <= 0;
			FRAMES <= 0;
		end else begin
			if ((nMREQ==0) && (nWR==0))
			begin
				if (Addr==DFILE_addr) DFILE[7:0] <= data;
				if (Addr==(DFILE_addr+1)) DFILE[15:8] <= data;
				if (Addr==FRAMES_addr) FRAMES[7:0] <= data;
				if (Addr==(FRAMES_addr+1)) FRAMES[15:8] <= data;
			end;
			old_vsync2 <= vsync;
			if (~old_vsync2 & vsync & sfast_mode_en) FRAMES<={FRAMES[15],FRAMES[14:0]-15'b1};
		end
	end

	wire[7:0] ram_Dlatch = char_latch[7:0];
		// lines are directly connected except for the case /nRESET==0
	assign {A12x,A11x,A10x} = 
		~nRESET?3'bzzz:				// access to RAM from micro on boot
		~nQS_en & ~nRFSH? 3'b001:	// access to char table on QS mode
		{A12,A11,A10}; 				// normal access
	assign {A9x,A8x,A7x,A6x,A5x,A4x,A3x,A2x,A1x,A0x} =
		~nRESET?10'bzzzzzzzzzz:																						// access to RAM from micro on boot
		(nQS_en & (nRFSH | A14 | A15 | (wrx_en & A13)) || (~nQS_en & nRFSH))? {A9,A8,A7,A6,A5,A4,A3,A2,A1,A0}:  // normal access (wrx_en: WRX con I en $20-$3F, POKE 2058)
		(~nQS_en & ~nRFSH)||SEL_128CHARS?{ram_Dlatch[7],ram_Dlatch[5:0],line_cnt[2:0]}:			// access  to char table on 128CHAR or QS mode
		{A9,ram_Dlatch[5:0],line_cnt[2:0]};																		// access to char table on 64CHAR mode
	// SEGMENTOS CS/DS/ES (claude/planning/segmentos_z80.md): en los bloques de
	// SEGMASK, la pagina del mapper MAS el segmento de la clase del acceso:
	//   M1 y operandos (seg_tracker)          -> CS, solo donde el ZX81 puede
	//                                            ejecutar (seg_cs_ok, como MC45):
	//                                            las M1 del eco del D-file no
	//   lecturas de datos                     -> DS
	//   escrituras                            -> ES
	//   escrituras de lectura-modif.-escritura -> DS (INC (HL), CB, RLD...)
	//   pila (PUSH, POP, CALL, RET, RST, EX (SP),HL, respuesta a INT) -> SS
	//                                            (SS = 0 al reset: la pila sin segmento)
	// Nada con seg_en a 0 (registro 12 de $3FEF), ni en el refresco, ni con el
	// monitor del depurador activo. En medio paginado la suma da la vuelta en 32.
	// La NMI no se distingue: en SLOW la pila no puede estar en la ventana.
	wire [2:0] cur_blk = {A15,A14,A13};
	wire [5:0] blk_page = block[cur_blk];
	wire seg_code = ~nM1 | seg_opnd;						// opcode u operando: CS
	wire seg_cs_ok = ~A15 | (EN_MC45 & (~A14 | mc45_ext67));	// donde el ZX81 puede ejecutar
	wire seg_on = seg_en & ~dbg_mon & nRFSH & seg_mask[cur_blk] & (~seg_code | seg_cs_ok);
	wire [5:0] seg_off = seg_code ? seg_cs : seg_stk ? seg_ss : ((nRD & ~seg_rmw) ? seg_es : seg_ds);
	wire [5:0] seg_sum = blk_page + seg_off;
	wire [5:0] seg_page = FULL_PAGING ? seg_sum : {1'b0, seg_sum[4:0]};
	assign sram_page =
		(~nQS_en & ~nRFSH)?block[3'b100]:								// access to char table on QS mode
		(dbg_win & nRFSH & ~A15 & ~A14 & A13)? 6'd63:						// depurador: ventana del monitor en el bloque 1
		(~nMODE48K &~nM1 & A15 & A14 & ~mc45_exec67)? block[{1'b0,A14,A13}]:		// access to execute at C000-FFFF in 48K mode (mc45_exec67 lo quita: ver MC45/M1NOT)
		seg_on ? seg_page :												// segmentos
		blk_page;														// normal access
	// Con el Z80 en reset las escribe el MCU, que solo tiene 16 lineas de
	// direccion. Con el monitor cargado (orden 9), la FPGA pone A16-A18 a 1
	// en el bloque 7: asi el MCU escribe DEBUG.BIN en la pagina 63
	// escribiendo en $E000-$FFFF, y el resto de bloques no cambia.
	assign {A18x,A17x,A16x} = ~nRESET?(dbg_loaded?{3{A15x&A14x&A13x}}:3'bzzz): sram_page[5:3];
	assign {A15x,A14x,A13x} = ~nRESET?3'bzzz: sram_page[2:0];		// access to RAM from micro on boot

		// Con el monitor del depurador cargado, la pagina 63 es suya: solo la
		// escribe el propio monitor (y el MCU al cargarlo, con el Z80 en
		// reset). Un programa con FULLPAG que la mapee la puede leer, pero
		// sus escrituras no llegan a la SRAM.
		wire p63_lock = dbg_loaded & ~dbg_mon & (sram_page == 6'd63);

		// LOW ROM is write protected (salvo como RAM: CP/M o el monitor del depurador)
		assign nWRx =~nRESET?1'bz:(nWR | nMREQ | ((~A13&~A14&~A15)&~blk0_ram) | p63_lock );

		// Paginas escritas (snapshots del depurador): sim_int.v lleva un bit
		// por pagina, a 1 cuando una escritura de la CPU llega de verdad a la
		// SRAM (nWRx). Las del MCU con el Z80 en reset no cuentan. El MCU las
		// borra con la orden 11 al cargar un programa o un snapshot y en el
		// reset.
		
		//external MEM active for RAM and ROM
		// La SRAM se apaga cuando es la FPGA la que sirve el dato: el JP de las
		// interrupciones simuladas y la lectura de FRAMES en Superfast (16436/
		// 16437, contador que decrementa la FPGA). Sin lFRAMES_read/
		// hFRAMES_read aqui, la SRAM y la FPGA conducian el bus a la vez y
		// se leia el valor de la RAM (o una mezcla): FRAMES parecia parado.
		assign nMEM_OE = ~nRESET?nMEM_OEm:(int_dataout_en|lFRAMES_read|hFRAMES_read)?1'b1:&nRD&nRFSH|nMREQ&nRFSH;
		
// ************************************************
//		AY-8912
// ************************************************

	// decoding scheme *x0xc11x  * reg/data, c = chip number
	// distinto de A7, AF y E7
	// A7=selector reg/data, A3 selector de chip

//--   BDIR  BC1     State
//--     0    0    Inactive
//--     0    1    Read from PSG
//--     1    0    Write to PSG
//--     1    1    Latch address
	wire [1:0] ay_cs;
	wire [1:0] ay_bc1;
	wire [1:0] ay_bdir;
	wire [1:0] ay_port[0:1];
	wire ay_port_access;
	assign ay_port_access = (~A5&A2&A1) && ~(nIORQ | (nWR & nRD));
	wire [1:0] ay_psg_read;
	wire [1:0] ay_psg_write;
	wire [1:0] ay_latch;
	
	wire [13:0] pcm14s[0:1];
	wire clock_ym2149 = cnt26[3:0] == 0;
	wire signed [13:0] cha_s[0:1];
	wire signed [13:0] chb_s[0:1];
	wire signed [13:0] chc_s[0:1];
	wire [11:0] ay_cha_o[0:1];
	wire [11:0] ay_chb_o[0:1];
	wire [11:0] ay_chc_o[0:1];	
	wire [7:0] ay_data_o[0:1];
	wire [1:0] ay_oe_n;
	wire [7:0] port_a_dout[0:1];
	wire [1:0] port_a_oe_n;
	genvar j;
	generate
		for (j=0;j<=1;j=j+1) begin: aychips
			assign ay_cs[j] = ay_port_access && (A3 == j);
			assign ay_bc1[j] = A7 & ay_cs[j];
			assign ay_bdir[j] = nRD & ay_cs[j];
			assign ay_psg_read[j] 	= ~ay_bdir[j] &  ay_bc1[j];
			assign ay_psg_write[j] 	=  ay_bdir[j] & ~ay_bc1[j];
			assign ay_latch[j] 		=  ay_bdir[j] &  ay_bc1[j];
			ay_3_8192 ay(
			  .clk(system_clk),
			  .clken(clock_ym2149),
			  .rst_n(nRESET),
			  .a8(1'b1),
			  .bdir(ay_bdir[j]),
			  .bc1(ay_bc1[j]),
			  .bc2(1'b1),
			  .din(data),
			  .dout(ay_data_o[j]),
			  .regaddr_o(ay_sel_o[j]),
			  .oe_n(ay_oe_n[j]),
			  .channel_a(cha_s[j]),
			  .channel_b(chb_s[j]),
			  .channel_c(chc_s[j]),
			  .port_a_din(8'd0),
			  .port_a_dout(port_a_dout[j]),
			  .port_a_oe_n(port_a_oe_n[j])
			  );
		end
	endgenerate	
	
	wire signed [12:0] beeper_dout;
	
	beeper beeper_inst(
		.clk(clock_ym2149),
		.nreset(nRESET),
		.cs(cs_SPULA),
		.data_in(data[4:3]),
		.data_out(beeper_dout)
	);
	
	wire bclk;
	wire lrclk;
	wire sdata;
	
//	wire signed [15:0] cha_s[0:1];// = {4'd0, ay_cha_o[0]} - 16'd2048;
//	wire signed [15:0] chb_s[0:1];// = {4'd0, ay_chb_o[0]} - 16'd2048;
//	wire signed [15:0] chc_s[0:1];// = {4'd0, ay_chc_o[1]} - 16'd2048;
	
//	assign cha_s[0] = $signed(ay_cha_o[0]);
//	assign cha_s[1] = $signed(ay_cha_o[1]);
//	assign chb_s[0] = $signed(ay_chb_o[0]);
//	assign chb_s[1] = $signed(ay_chb_o[1]);
//	assign chc_s[0] = $signed(ay_chc_o[0]);
//	assign chc_s[1] = $signed(ay_chc_o[1]);
//	assign cha_s[0] = {4'd0, ay_cha_o[0]};
//	assign cha_s[1] = {4'd0, ay_cha_o[1]};
//	assign chb_s[0] = {4'd0, ay_chb_o[0]};
//	assign chb_s[1] = {4'd0, ay_chb_o[1]};
//	assign chc_s[0] = {4'd0, ay_chc_o[0]};
//	assign chc_s[1] = {4'd0, ay_chc_o[1]};
	

//	// Mezcla de canales y centrado en cero
	wire signed [15:0] beeper_s = beeper_dout;	// extension de signo 13->16 bits
												// (dentro de {} la concatenacion es unsigned y
												// los valores negativos del beeper se corrompian)
	wire signed [15:0] sample_l = {cha_s[0] + chc_s[0] + chc_s[1] + cha_s[1]+beeper_s+15'sd0};
	wire signed [15:0] sample_r = {chb_s[0] + chc_s[0] + chc_s[1] + chb_s[1]+beeper_s+15'sd0};

	i2s_tx DAC(
		.clk(system_clk),
		.rst(~nRESET),
		.sample_l(sample_l),
		.sample_r(sample_r),
		.sample_valid(1'b1),
		.bclk(bclk),
		.lrclk(lrclk),
		.sdata(sdata)
	);
	
	assign DIN = sdata;
	assign BCK = bclk;
	assign LRCK = lrclk;
//	assign test_NMI = int_enabled;
//	assign test2 = nM1;
//	assign test1 = int_out_en;
	
	

// ************************************************
// 	COMMS WITH MICROCONTROLER
// ************************************************
 
		reg DATA_REG = 1'b0;			// Data LATCH ready
///		reg DATA_REG_in = 1'b0;
		reg CTRL_REG = 1'b0;			// CTRL LATCH ready
		wire port_CTRL_REG;			// Control I/O Port
		wire port_DATA_REG;			// Data I/O Port
		wire DATA_in_out;				// in/out 0xA7 detected
		
		wire DATA_out;					// out 0xA7 detected
	   wire DATA_in;					// in 0xA7 detected
		 
		wire CTRL_out;					// out 0xAF detected
		wire CTRL_in;					// in 0xA7 detected
			 
		assign port_CTRL_REG = A7 & ~A6 & A5 & ~A4 & A3 & A2 & A1 & ~nIORQ ;  	// 0xAF
		assign port_DATA_REG = A7 & ~A6 & A5 & ~A4 & ~A3 & A2 & A1 & ~nIORQ ;  	// 0xA7
		
		assign DATA_out = port_DATA_REG  & ~nWR;
		assign DATA_in  = port_DATA_REG  & ~nRD;
		assign DATA_in_out = DATA_in | DATA_out;
		 
		assign CTRL_out = port_CTRL_REG  & ~nWR;
		assign CTRL_in  = port_CTRL_REG  & ~nRD;

		// D Reg
		// Reset = nRST_CTRL_REG
		// CLK =  A7 & A5 & A2 & A1 & !nWR & !IORQ & !A6 & !A4 & A3
		// D = Vcc
		always @(posedge CTRL_out or negedge nRST_CTRL_REG) begin  
			if (nRST_CTRL_REG==1'b0)
				CTRL_REG = 1'b0;
			else
				CTRL_REG = 1'b1;
		end 

		// D Reg
		// Reset = nRST_DATA_REG
		// CLK =  A7 & A5 & A2 & A1 & !nWR & !IORQ & !A6 & !A4 & !A3
		// D = Vcc
		always @(posedge DATA_in_out or negedge nRST_DATA_REG) begin
			if (nRST_DATA_REG==1'b0)
				DATA_REG = 1'b0;
			else
				DATA_REG = 1'b1;
		end
			
		wire LE_OL;					// Latch Enable Output Latch
		wire nOE_IL;					// Output Enable Input Latch

		// OUTPUT LATCH FROM DATABUS TO MICRO
		reg [7:0] output_latch = 0;
		always@(posedge LE_OL) begin
			output_latch <= data;
		end

		// INPUT LATCH FROM MICRO TO DATABUS 
		wire [7:0] input_latch = {O7,O6,O5,O4,O3,O2,O1,O0};

		assign {B7,B6,B5,B4,B3,B2,B1,B0} = debug_rdy_long? debug_data:micro_rd? data:!nOE_OL? output_latch: 8'bz;
		
		
		//* CONFIGURATION STRING
		reg [MAX_CFG:0] cfg_reg = 0;
		reg [5:0] cfg_cnt;
		wire [CMD_BITS-1:0]comm_cmd = cfg_reg[CMD_BITS-1:0];
		assign cfg_raw = cfg_reg[7:0];
		reg [29:0] joy_cnf = {
			3'd4,3'd3, 
			3'd4,3'd4, 
			3'd3,3'd4, 
			3'd4,3'd2, 
			3'd4,3'd0};
		wire [2:0] row_UP 	= joy_cnf[2:0]; 	//{4}
		wire [2:0] col_UP 	= joy_cnf[5:3];   //{3}; 
		wire [2:0] row_DOWN 	= joy_cnf[8:6];   //{4};
		wire [2:0] col_DOWN	= joy_cnf[11:9];  //{4};
		wire [2:0] row_LEFT	= joy_cnf[14:12]; //{4};
		wire [2:0] col_LEFT	= joy_cnf[17:15]; //{2};
		wire [2:0] row_RIGHT	= joy_cnf[20:18]; //{3};
		wire [2:0] col_RIGHT	= joy_cnf[23:21]; //{4};
		wire [2:0] row_FIRE 	= joy_cnf[26:24]; //{4};
		wire [2:0] col_FIRE	= joy_cnf[29:27]; //{0};
		
		reg [8:0]pixel_cnt_debug = 0;
		reg [8:0]line_cnt_debug = 0;
		reg [CMD_BITS-1:0] cmd_debug = 0;
		reg cmd_debug_rdy = 1;
		

		always @(posedge CFG_CLK or negedge CFG_RESET) begin
			if (CFG_RESET==0) begin
				cfg_cnt <= 0;
				if 		(comm_cmd==0) joy_cnf <= cfg_reg[MAX_CFG:CMD_BITS]; 	// JOYSTICK CONFIGURATION
				else if 	(comm_cmd==1) EN_MC45 <= cfg_reg[CMD_BITS];				// MC45 alias M1NOT
				else if 	(comm_cmd==2) nMODE48K <= cfg_reg[CMD_BITS];				// 1=32K mode - 0=48/56 mode
				else if 	(comm_cmd==3) nQS_en <= cfg_reg[CMD_BITS];				// Quick Silva 1=disabled, 0=enabled
				else if 	(comm_cmd==4) FULL_PAGING <= cfg_reg[CMD_BITS];		// 1=HIGHER HALF RAM, 0=LOWER HALF RAM			end else begin
				else if 	(comm_cmd==5) SEL_128CHARS <= cfg_reg[CMD_BITS];		// 1=HIGHER HALF RAM, 0=LOWER HALF RAM			end else begin
				else if 	(comm_cmd==6) SEL_256CHARS <= cfg_reg[CMD_BITS];		// 1=256 caracteres (solo Superfast texto), 0=normal
				else if 	(comm_cmd==7) PORTS_LOCKED <= cfg_reg[CMD_BITS];		// 1=ROMLOCK (puertos POKE de bloque 0 apagados), 0=normal
				else if 	(comm_cmd==8) dbg_pause_tgl <= cfg_reg[CMD_BITS];		// depurador: pausa (al conmutar)
				else if 	(comm_cmd==9) dbg_loaded <= cfg_reg[CMD_BITS];			// depurador: monitor cargado en la pagina 63 (y armado)
				else if 	(comm_cmd==10) dbg_poke <= cfg_reg[CMD_BITS];			// depurador: el monitor escribe como el programa (POKEs y BRAM)
				else if 	(comm_cmd==11) dbg_dirty_clr <= cfg_reg[CMD_BITS];		// depurador: borrar las paginas escritas
				else if 	(comm_cmd==12) dbg_trace <= cfg_reg[CMD_BITS];			// depurador: la traza
			end else begin
				cfg_reg[cfg_cnt]<=CFG_DATA;
				if (cfg_cnt < MAX_CFG) cfg_cnt <= cfg_cnt+1'b1;
				else cfg_cnt <= 1'b0;
			end
		end
		
		//* JOYSTICK CONTROL
		wire kbdint = ~nIORQ & ~nRD & ~A0;
		wire [15:8] A = {A15,A14,A13,A12,A11,A10,A9,A8};
		reg [4:0] kbd_data = 5'b11111;
		
		// teclado virtual: las teclas que pulsa el MCU (vkeys.v), sumadas a las del joystick
		wire [4:0] vk_pressed;
		vkeys vkeys_inst (
			.cfg_rst_n(CFG_RESET),
			.cmd(comm_cmd),
			.data(cfg_reg[CMD_BITS+7:CMD_BITS]),
			.a_hi(A),
			.pressed(vk_pressed)
		);

		// raton Bluetooth: lo que el MCU ha empujado (ordenes 14 y 15); el Z80 lo lee por el indice 20 de $3FEF (sim_int.v)
		mouse_regs mouse_regs_inst (
			.cfg_rst_n(CFG_RESET),
			.cmd(comm_cmd),
			.data(cfg_reg[CMD_BITS+28:CMD_BITS]),
			.regs(mouse_vec)
		);

		integer i;
		always@(posedge kbdint) begin
			kbd_data = 5'b11111;
			for (i=7;i>=0;i=i-1) begin
				if (!A[8+i]) begin
					// AND-NOT para borrar solo el bit de esta tecla, sin tocar
					// los que ya hubiera puesto a 0 una tecla anterior de la
					// misma semifila (con ~(kbd_data & mascara) se perdian:
					// el AND con una mascara de un solo bit pone a 0 TODOS
					// los demas, y el ~ los devolvia a "no pulsado").
					if (!UP && (row_UP==i)) kbd_data = kbd_data & ~(1'b1 << col_UP);
					if (!DOWN && (row_DOWN==i)) kbd_data = kbd_data & ~(1'b1 << col_DOWN);
					if (!LEFT && (row_LEFT==i)) kbd_data = kbd_data & ~(1'b1 << col_LEFT);
					if (!RIGHT && (row_RIGHT==i)) kbd_data = kbd_data & ~(1'b1 << col_RIGHT);
					if (!FIRE && (row_FIRE==i)) kbd_data = kbd_data & ~(1'b1 << col_FIRE);
				end
			end
			kbd_data = kbd_data & ~vk_pressed;
		end

		assign LE_OL = DATA_out; 
		assign nOE_IL = ~DATA_in;
		
		wire nOE_CTRL_CLOCK = ~CTRL_in; // Enable D7 if in 0xAF detected

		assign GET_CTRL_REG = CTRL_REG;

		assign GET_DATA_REG = DATA_REG;

		// VSYNC edge counter for port $AF (D6..D1)
		reg [5:0] vsync_cnt = 6'b0;
		reg vsync_af_prev   = 1'b0;
		reg ctrl_in_prev    = 1'b0;

		always @(posedge system_clk) begin
			vsync_af_prev <= vsync;
			ctrl_in_prev  <= CTRL_in;
			if (ctrl_in_prev & ~CTRL_in)        // flanco bajada de lectura $AF: reset
				vsync_cnt <= 6'b0;
			else if (vsync & ~vsync_af_prev)    // flanco subida de VSYNC: incrementa
				vsync_cnt <= vsync_cnt + 1'b1;
		end
		
		wire kbd_data_out =  {1'bz,1'bz,1'bz,
			!kbd_data[4]?0:1'bz,
			!kbd_data[3]?0:1'bz,
			!kbd_data[2]?0:1'bz,
			!kbd_data[1]?0:1'bz,
			!kbd_data[0]?0:1'bz};

//		assign {D7,D6,D5,D4,D3,D2,D1,D0} = 
//			lFRAMES_read?FRAMES[7:0]:
//			hFRAMES_read?FRAMES[15:8]:
//			ay_psg_read[0]?ay_data_o[0]:
//			ay_psg_read[1]?ay_data_o[1]:
//			micro_wr?{O7,O6,O5,O4,O3,O2,O1,O0}:
//			micro_rd?8'bz:
//			~nOE_CTRL_CLOCK? {CTRL_CLK,1'b0,1'b0,1'b0,1'b0,1'b0,CTRL_CLK,int_signal}:
//			!nOE_IL? input_latch :
//			mapper_port_rd? mapper_data: 
//			kbdint ? kbd_data_out:
//			chroma_mode_rd? 8'bzz0zzzzz:					// Colour modes availables, chroma switch 6 allways on
//			int_dataout_en? int_data_out:
//			8'bz;

		always @(*) begin
			if (lFRAMES_read || hFRAMES_read || ay_psg_read[0] || ay_psg_read[1] ||
				micro_wr) data_dir <= 1'b0;
			else if (micro_rd) data_dir<= 1'b1;
			else if (~nOE_CTRL_CLOCK || !nOE_IL || map_or_seg_rd || kbdint || 
				chroma_mode_rd || int_dataout_en || m1t_rd) data_dir <= 1'b0;
			else data_dir<= 1'b1;
		end
		
			
		assign D7 = 
						!nOE_IL? input_latch[7] :
						~nOE_CTRL_CLOCK? CTRL_CLK:
						lFRAMES_read?FRAMES[7]:
						hFRAMES_read?FRAMES[15]:
						ay_psg_read[0]?ay_data_o[0][7]:
						ay_psg_read[1]?ay_data_o[1][7]:
						micro_wr?O7:
						micro_rd?1'bz:
						m1t_rd? m1t_data[7] :
						map_or_seg_rd? map_or_seg_data[7] : 
						int_dataout_en? int_data_out[7]:
						1'bz;
		assign D6 =
						!nOE_IL? input_latch[6] :
						~nOE_CTRL_CLOCK? vsync_cnt[5]:
						lFRAMES_read?FRAMES[6]:
						hFRAMES_read?FRAMES[14]:
						ay_psg_read[0]?ay_data_o[0][6]:
						ay_psg_read[1]?ay_data_o[1][6]:
						micro_wr?O6:
						micro_rd?1'bz:
						m1t_rd? m1t_data[6] :
						map_or_seg_rd? map_or_seg_data[6] : 
						int_dataout_en? int_data_out[6]:
						1'bz;
		assign D5 =
						!nOE_IL? input_latch[5] :
						~nOE_CTRL_CLOCK? vsync_cnt[4]:
						lFRAMES_read?FRAMES[5]:
						hFRAMES_read?FRAMES[13]:
						ay_psg_read[0]?ay_data_o[0][5]:
						ay_psg_read[1]?ay_data_o[1][5]:
						micro_wr?O5:
						micro_rd?1'bz:
						m1t_rd? m1t_data[5] :
						map_or_seg_rd? map_or_seg_data[5] : 
						chroma_mode_rd? 1'b0:					// Colour modes availables, chroma switch 6 allways on
						int_dataout_en? int_data_out[5]:
						1'bz;
		assign D4 =
						!nOE_IL? input_latch[4] :
						~nOE_CTRL_CLOCK? vsync_cnt[3]:
						lFRAMES_read?FRAMES[4]:
						hFRAMES_read?FRAMES[12]:
						ay_psg_read[0]?ay_data_o[0][4]:
						ay_psg_read[1]?ay_data_o[1][4]:
						micro_wr?O4:
						micro_rd?1'bz:
						m1t_rd? m1t_data[4] :
						map_or_seg_rd? map_or_seg_data[4] : 
						kbdint & !kbd_data[4]?  1'b0:
						int_dataout_en? int_data_out[4]:
						1'bz;
		assign D3 =
						!nOE_IL? input_latch[3] :
						~nOE_CTRL_CLOCK? vsync_cnt[2]:
						lFRAMES_read?FRAMES[3]:
						hFRAMES_read?FRAMES[11]:
						ay_psg_read[0]?ay_data_o[0][3]:
						ay_psg_read[1]?ay_data_o[1][3]:
						micro_wr?O3:
						micro_rd?1'bz: 
						m1t_rd? m1t_data[3] :
						map_or_seg_rd? map_or_seg_data[3] : 
						kbdint & !kbd_data[3]?  1'b0:
						int_dataout_en? int_data_out[3]:
						1'bz;
		assign D2 =
						!nOE_IL? input_latch[2] :
						~nOE_CTRL_CLOCK? vsync_cnt[1]:
						lFRAMES_read?FRAMES[2]:
						hFRAMES_read?FRAMES[10]:
						ay_psg_read[0]?ay_data_o[0][2]:
						ay_psg_read[1]?ay_data_o[1][2]:
						micro_wr?O2:
						micro_rd?1'bz:
						m1t_rd? m1t_data[2] :
						map_or_seg_rd? map_or_seg_data[2] : 
						kbdint & !kbd_data[2]?  1'b0:
						int_dataout_en? int_data_out[2]:
						1'bz;
		assign D1 =
						!nOE_IL? input_latch[1] :
						~nOE_CTRL_CLOCK? vsync_cnt[0]:
						lFRAMES_read?FRAMES[1]:
						hFRAMES_read?FRAMES[9]:
						ay_psg_read[0]?ay_data_o[0][1]:
						ay_psg_read[1]?ay_data_o[1][1]:
						micro_wr?O1:
						micro_rd?1'bz:
						m1t_rd? m1t_data[1] :
						map_or_seg_rd? map_or_seg_data[1] : 
						kbdint & !kbd_data[1]?  1'b0:
						int_dataout_en? int_data_out[1]:
						1'bz;

		assign D0 =
						!nOE_IL? input_latch[0] :
						~nOE_CTRL_CLOCK? int_signal:
						lFRAMES_read?FRAMES[0]:
						hFRAMES_read?FRAMES[8]:
						ay_psg_read[0]?ay_data_o[0][0]:
						ay_psg_read[1]?ay_data_o[1][0]:
						micro_wr?O0:
						micro_rd?1'bz:
						m1t_rd? m1t_data[0] :
						map_or_seg_rd? map_or_seg_data[0] : 
						kbdint & !kbd_data[0]?  1'b0:
						int_dataout_en? int_data_out[0]:
						1'bz;
						
//		reg D0_en;
//		reg D0_reg = 0;
//		always@(*)begin
//			if		  (!nOE_IL)	begin
//				D0_reg <= input_latch[0];
//				D0_en <= 1'b1;
//			end else if (~nOE_CTRL_CLOCK) begin
//				D0_reg <= int_signal;
//				D0_en <= 1'b1;
//			end else if (lFRAMES_read) begin
//				D0_reg <= FRAMES[0];
//				D0_en <= 1'b1;
//			end else if (hFRAMES_read) begin
//				D0_reg <= FRAMES[8];
//				D0_en <= 1'b1;
//			end else if (ay_psg_read[0]) begin
//				D0_reg <= ay_data_o[0][0];
//				D0_en <= 1'b1;
//			end else if (ay_psg_read[1]) begin
//				D0_reg <= ay_data_o[1][0];
//				D0_en <= 1'b1;
//			end else if (micro_wr) begin
//				D0_reg <= O0;
//				D0_en <= 1'b1;
//			end else if (micro_rd) begin
//				D0_reg <= 1'bz;
//				D0_en <= 1'b0;
//			end else if (mapper_port_rd) begin
//				D0_reg <= mapper_data[0]; 
//				D0_en <= 1'b1;
//			end else if (kbdint & !kbd_data[0])	begin
//				D0_reg <= 1'b0;
//				D0_en <= 1'b1;
//			end else if (int_dataout_en) begin
//				D0_reg <= int_data_out[0];
//				D0_en <= 1'b1;
//			end else begin
//				D0_reg <= 1'bz;
//				D0_en <= 1'b1;
//			end
//		end
//		
//		assign D0 = D0_en? D0_reg : 1'bz;


//		assign D0 = 
//						!nOE_IL? input_latch[0] :
//						~nOE_CTRL_CLOCK? int_signal:
//						lFRAMES_read?FRAMES[0]:
//						hFRAMES_read?FRAMES[8]:
//						ay_psg_read[0]?ay_data_o[0][0]:
//						ay_psg_read[1]?ay_data_o[1][0]:
//						micro_wr?O0:
//						micro_rd?1'bz:
//						map_or_seg_rd? map_or_seg_data[0] : 
//						kbdint & !kbd_data[0]?  1'b0:
//						int_dataout_en? int_data_out[0]:
//						1'bz;
//						
						
						

endmodule
