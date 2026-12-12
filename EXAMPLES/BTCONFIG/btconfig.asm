; =====================================================================
;  BTCONFIG.ASM - configura los dispositivos Bluetooth del SD81 Booster (raton, teclado y mando) y el joystick DB9.
;
;  Pantalla: Superfast HiRes Spectrum (POKE 2045,172) con color (Chroma81, un atributo por celda de 8x8). Arriba, cuatro
;  pestanas con icono: RATON, TECLADO, MANDO y JOYSTICK. Debajo, el panel de la pestana elegida.
;
;      RATON, TECLADO, MANDO   el estado (op 5, refrescado cada medio segundo) y las ordenes EMPAREJAR, CONECTAR, OLVIDAR,
;                              ACTIVAR y PARAR (op 3 del comando 78; para el raton, op 3 del 77)
;      RATON                   prueba en directo: posicion y botones
;      TECLADO                 MODO TEXTO / JUEGO (op 6) y DISTRIBUCION ES / US (op 8)
;      MANDO                   COMO TECLAS SI / NO (op 2), DEFECTO (op 7 con n = 0) y la tecla de cada direccion y boton (op 7,
;                              como LOAD *PAD "cadena"). El boton que se pulsa en el mando se ve en rojo. Mientras se esta en esta
;                              pestana el mando NO pulsa teclas (para que START no haga de ENTER); al salir se deja como diga SI / NO.
;      JOYSTICK                las 5 teclas de LOAD *JOY (comando 21): arriba, abajo, izquierda, derecha y fuego
;
;  Manejo: teclado (1-4 pestana, 5/6/7/8 mover, ENTER elegir, ESPACIO salir) y, si lo hay, raton (clic en pestanas y botones).
;  Para cambiar una tecla: ENTER (o clic) en la casilla y pulsar la tecla del ZX81 (SHIFT sola = SHIFT). En el mando, N = ninguna y
;  J = la de LOAD *JOY (o los botones NINGUNA y JOY de la linea de abajo, con el raton).
;
;  El firmware no deja LEER las teclas del mando, las del joystick ni el modo y la distribucion del teclado: el programa
;  empieza con los valores por defecto y ensena lo ultimo que se ha mandado.
;
;  Memoria: $6000- programa (muy por debajo de 32768);  $7E00- buzon del raton (28 bytes);  $A000-$BAFF pantalla (bitmap y atributos).
;  Entrada: RAND USR 24576 (en FAST; BTCONFIG.B81). Corre con DI. No toca IX, IY, I ni los registros alternativos.
;  Ensamblar: pasmo -I ..\MOUSE btconfig.asm btconfig.bin btconfig.sym   (compila.bat; icons.inc lo genera gen_icons.py)
; =====================================================================

MS_BASE     equ 7E00h
ML_CLOCK    equ tick

HFILE       equ 0A000h
ATTRB       equ HFILE+1800h
ROMFONT     equ 1E00h
CHROMA_P    equ 07FEFh
CHROMA_ON   equ 020h                ; color, modo 0, borde negro
CHROMA_OFF  equ 00Ch

CMD_JOY     equ 21
CMD_BTDEV   equ 78

; colores (formato Spectrum: bit6 brillo, bits 5-3 papel, bits 2-0 tinta)
A_BG        equ 04Fh                ; panel: blanco sobre azul
A_TITLE     equ 046h                ; titulo: amarillo sobre negro
A_HELP      equ 047h                ; ayuda: blanco sobre negro
A_TABOFF    equ 045h                ; pestana no elegida: cian sobre negro
A_MSG       equ 04Eh                ; mensajes: amarillo sobre azul
A_BTN       equ 078h                ; boton: negro sobre blanco
A_SEL       equ 070h                ; boton elegido: negro sobre amarillo (+2 = tinta roja si la opcion esta puesta)
A_LIVE      equ 057h                ; boton del mando pulsado: blanco sobre rojo
A_EDIT      equ 05Fh                ; casilla esperando tecla: blanco sobre magenta
A_STOK      equ 04Ch                ; estado conectado: verde sobre azul
A_STWAIT    equ 04Eh                ; emparejando / sin modulo: amarillo sobre azul

; acciones de los elementos del panel
ACT_BT      equ 1                   ; orden del BLE (arg = orden 1-5)
ACT_KBMODE  equ 2                   ; arg 0 texto / 1 juego
ACT_KBLAY   equ 3                   ; arg 0 ES / 1 US
ACT_PADKEYS equ 4                   ; arg 0 no / 1 si
ACT_PADDEF  equ 5
ACT_PADSLOT equ 6                   ; arg = posicion 0-16
ACT_JOYSLOT equ 7                   ; arg = posicion 0-4

; campos de un elemento (9 bytes)
IT_ROW      equ 0
IT_COL      equ 1
IT_W        equ 2
IT_ACT      equ 3
IT_ARG      equ 4
IT_UP       equ 5
IT_DOWN     equ 6
IT_LEFT     equ 7
IT_RIGHT    equ 8
NONE        equ 0FFh

K_NL        equ 19                  ; codigos de tecla (los del ZX81, como LOAD *JOY): NEW LINE
K_SHIFT     equ 23
K_DOT       equ 27
K_SPACE     equ 128                 ; ESPACIO (en LOAD *JOY se manda como 0)
K_1         equ 29
K_5         equ 33
K_6         equ 34
K_7         equ 35
K_8         equ 36
K_J         equ 47
K_N         equ 51

            org 24576

start:      di
            call gfx_on
            ld   bc,191*256+255
            call ml_init
            call ml_cur_init
            call draw_tabbar
            xor  a
            call set_tab

; ---------------------------------------------------------------------
;  Bucle principal: un fotograma por vuelta
; ---------------------------------------------------------------------
main:       call waitvs
            ld   hl,tick
            inc  (hl)
            call ml_poll
            ld   a,(mouse_ok)       ; el estado BLE dice que esta conectado
            or   a
            jr   z,m_nomouse
            call ml_connected       ; y el MCU ha recibido algo de el
            jr   z,m_nomouse
            call ml_cur_show
            call do_mouse
            jr   m_nocur
m_nomouse:  call ml_cur_hide        ; sin raton (o parado): ni cursor ni clics; todo va con el teclado
m_nocur:    ld   a,(tab)
            cp   2
            call z,pad_poll
            call do_keys
            ld   a,(quitf)
            or   a
            jp   nz,quit
            ld   hl,stat_t          ; estado del dispositivo cada 25 fotogramas
            dec  (hl)
            jr   nz,m_nost
            ld   (hl),25
            call mouse_state
            call status_refresh
            call kb_query
            call joy_refresh
m_nost:     ld   hl,msg_t           ; borrar el mensaje cuando se acaba su tiempo
            ld   a,(hl)
            or   a
            jr   z,m_nomsg
            dec  (hl)
            call z,msg_clear
m_nomsg:    call paint_items
            call paint_live
            jp   main

quit:       call pad_keys_apply     ; si estaba en MANDO, el mando vuelve a pulsar teclas (si asi se dejo)
            call ml_cur_hide
            ld   a,85
            ld   (2045),a           ; modo ZX81 normal
            ld   bc,CHROMA_P
            ld   a,CHROMA_OFF
            out  (c),a
            ld   bc,0
            ret

; waitvs: espera el flanco de subida del VSYNC (bit 0 del puerto $AF)
waitvs:     in   a,(0AFh)
            rrca
            jr   c,waitvs
wvs2:       in   a,(0AFh)
            rrca
            jr   nc,wvs2
            ret

; ---------------------------------------------------------------------
;  Modo de video
; ---------------------------------------------------------------------
gfx_on:     xor  a
            ld   (2043),a           ; HFILE
            ld   a,HFILE/256
            ld   (2044),a
            ld   hl,HFILE
            ld   de,HFILE+1
            ld   bc,17FFh
            ld   (hl),0
            ldir
            ld   hl,ATTRB
            ld   de,ATTRB+1
            ld   bc,2FFh
            ld   (hl),A_BG
            ldir
            ld   b,0                ; titulo y ayuda
            ld   a,A_TITLE
            call fill_row
            ld   b,23
            ld   a,A_HELP
            call fill_row
            ld   bc,CHROMA_P
            ld   a,CHROMA_ON
            out  (c),a
            ld   a,172              ; Superfast HiRes Spectrum
            ld   (2045),a
            ret

; ---------------------------------------------------------------------
;  Pestanas
; ---------------------------------------------------------------------
draw_tabbar:
            ld   hl,st_frame
            call draw_statics
            ld   de,icons           ; los 4 iconos, en las filas 1-3, columnas t*8+2
            ld   c,2
dt_ic:      ld   b,1
dt_cy:      push bc
            call cell_addr          ; HL = primera linea de la celda
            ld   b,8
dt_ln:      push hl
            ld   a,(de)
            ld   (hl),a
            inc  de
            inc  l
            ld   a,(de)
            ld   (hl),a
            inc  de
            inc  l
            ld   a,(de)
            ld   (hl),a
            inc  de
            inc  l
            ld   a,(de)
            ld   (hl),a
            inc  de
            pop  hl
            inc  h                  ; siguiente linea de pixeles
            djnz dt_ln
            pop  bc
            inc  b
            ld   a,b
            cp   4
            jr   nz,dt_cy
            ld   a,c
            add  a,8
            ld   c,a
            cp   34
            jr   nz,dt_ic
            ret

; tab_attrs: colorea las 4 pestanas (filas 1-4) segun la elegida
tab_attrs:  ld   c,0
ta_t:       ld   a,(tab)
            add  a,a
            add  a,a
            add  a,a
            cp   c
            ld   a,A_BG
            jr   z,ta_s
            ld   a,A_TABOFF
ta_s:       ld   b,1
            call ta_row
            call ta_row
            call ta_row
            call ta_row
            ld   a,c
            add  a,8
            ld   c,a
            cp   32
            jr   nz,ta_t
            ret
ta_row:     push af
            ld   e,8
            call fill_attr
            pop  af
            inc  b
            ret

; set_tab: A = pestana 0-3. Redibuja el panel.
set_tab:    push af
            call pad_keys_apply     ; al salir de MANDO, el mando vuelve a pulsar teclas (si SI)
            pop  af
            ld   (tab),a
            xor  a
            ld   (sel),a
            ld   (edit),a
            ld   (msg_t),a
            ld   a,1
            ld   (stat_t),a         ; el estado, en el siguiente fotograma
            call tab_attrs
            ld   b,5                ; panel en blanco
pn_clr:     ld   a,A_BG
            call clear_row
            inc  b
            ld   a,b
            cp   23
            jr   nz,pn_clr
            ld   b,22
            ld   a,A_MSG
            call fill_row
            ld   a,(tab)
            cp   3
            call z,joy_read         ; JOYSTICK: las teclas que tiene ahora
            ld   a,(tab)
            cp   2
            call z,pad_read         ; MANDO: idem
            ld   a,(tab)            ; textos fijos de la pestana
            ld   hl,tab_statics
            call tab_word
            call draw_statics
            call draw_values
            ld   a,(tab)
            cp   2
            ret  nz
            xor  a                  ; en MANDO, el mando no pulsa teclas
            jp   pad_keys_send

; tab_word: HL = tabla de palabras, A = indice -> HL = la palabra
tab_word:   add  a,a
            ld   e,a
            ld   d,0
            add  hl,de
            ld   a,(hl)
            inc  hl
            ld   h,(hl)
            ld   l,a
            ret

; ---------------------------------------------------------------------
;  Elementos del panel
; ---------------------------------------------------------------------
; item_ptr: A = elemento -> HL = su registro de 9 bytes en la tabla de la pestana actual
item_ptr:   push de
            ld   e,a
            ld   d,0
            ld   l,a
            ld   h,0
            add  hl,hl
            add  hl,hl
            add  hl,hl
            add  hl,de              ; *9
            push hl
            ld   a,(tab)
            ld   hl,tab_items
            call tab_word
            pop  de
            add  hl,de
            pop  de
            ret

; nitems: A = numero de elementos de la pestana actual
nitems:     ld   a,(tab)
            ld   e,a
            ld   d,0
            ld   hl,tab_nitems
            add  hl,de
            ld   a,(hl)
            ret

; paint_items: colorea todos los elementos (elegido, opcion puesta, boton del mando pulsado, esperando tecla)
paint_items:
            call nitems
            ld   b,a
            ld   c,0
pi_l:       push bc
            ld   a,c
            call item_attr          ; A = color
            push af
            ld   a,c
            call item_ptr
            ld   b,(hl)             ; fila
            inc  hl
            ld   c,(hl)             ; columna
            inc  hl
            ld   e,(hl)             ; ancho
            pop  af
            call fill_attr
            pop  bc
            inc  c
            djnz pi_l
            ret

; item_attr: A = elemento -> A = su color
item_attr:  ld   d,a
            ld   a,(edit)
            or   a
            jr   z,ia_ne
            ld   a,(sel)
            cp   d
            ld   a,A_EDIT
            ret  z
ia_ne:      ld   a,d
            call item_ptr
            inc  hl
            inc  hl
            inc  hl
            ld   e,(hl)             ; accion
            inc  hl
            ld   l,(hl)             ; argumento
            ld   a,e
            cp   ACT_PADSLOT
            jr   nz,ia_nl
            ld   a,l
            push de
            call slot_live
            pop  de
            ld   a,A_LIVE
            ret  c
ia_nl:      ld   h,0                ; H = 2 si la opcion esta puesta
            ld   a,e
            push hl
            ld   hl,kbmode
            cp   ACT_KBMODE
            jr   z,ia_opt
            ld   hl,kblay
            cp   ACT_KBLAY
            jr   z,ia_opt
            ld   hl,padkeys
            cp   ACT_PADKEYS
            jr   z,ia_opt
            pop  hl
            jr   ia_c
ia_opt:     ld   a,(hl)
            pop  hl
            cp   l
            jr   nz,ia_c
            ld   h,2
ia_c:       ld   a,(sel)
            cp   d
            ld   a,A_BTN
            jr   nz,ia_x
            ld   a,A_SEL
ia_x:       or   h
            ret

; slot_live: A = posicion del mando (0-16) -> CARRY si ese boton o direccion esta pulsado ahora
slot_live:  cp   4
            jr   nc,sl_b
            ld   b,a
            ld   a,(dirbits)
            jr   sl_t
sl_b:       sub  4
            cp   8
            jr   nc,sl_h
            ld   b,a
            ld   a,(padbuf)
            jr   sl_t
sl_h:       sub  8
            ld   b,a
            ld   a,(padbuf+1)
sl_t:       inc  b
sl_r:       rrca
            djnz sl_r
            ret

; draw_values: las teclas de las casillas del mando o del joystick
draw_values:
            ld   a,(tab)
            cp   2
            jr   z,dv_pad
            cp   3
            ret  nz
            ld   c,0                ; joystick: elementos 0-4
            ld   b,5
            ld   de,joycodes
            jr   dv_l
dv_pad:     ld   c,8                ; mando: elementos 8-24
            ld   b,17
            ld   de,padcodes
dv_l:       push bc
            push de
            ld   a,(de)
            push af
            ld   a,c
            call item_ptr
            ld   b,(hl)
            inc  hl
            ld   a,(hl)
            add  a,7
            ld   c,a
            pop  af
            call put_key
            pop  de
            pop  bc
            inc  de
            inc  c
            djnz dv_l
            ret

; draw_value_sel: redibuja la tecla de la casilla elegida
draw_value_sel:
            ld   a,(sel)
            call item_ptr
            ld   b,(hl)
            inc  hl
            ld   a,(hl)
            add  a,7
            ld   c,a
            inc  hl
            inc  hl
            inc  hl
            ld   e,(hl)             ; argumento = posicion
            ld   d,0
            ld   hl,padcodes
            ld   a,(tab)
            cp   2
            jr   z,dvs_p
            ld   hl,joycodes
dvs_p:      add  hl,de
            ld   a,(hl)
            ; sigue en put_key

; put_key: A = codigo de tecla, en B,C: 3 caracteres ("JOY", "---", "ESP", "ENT", "SHF" o " X ")
put_key:    ld   hl,kn_joy
            cp   255
            jr   z,pk_s
            ld   hl,kn_none
            or   a
            jr   z,pk_s
            ld   hl,kn_spc
            cp   K_SPACE
            jr   z,pk_s
            ld   hl,kn_nl
            cp   K_NL
            jr   z,pk_s
            cp   118
            jr   z,pk_s
            ld   hl,kn_sh
            cp   K_SHIFT
            jr   z,pk_s
            push af
            xor  a
            call put_ch
            pop  af
            and  3Fh
            call put_ch
            xor  a
            jp   put_ch
pk_s:       jp   put_str

; ---------------------------------------------------------------------
;  Teclado
; ---------------------------------------------------------------------
; kscan: A = codigo de la tecla pulsada (la ultima que encuentra, sin contar SHIFT) o NONE; E bit0 = SHIFT pulsada
kscan:      ld   hl,keytab
            ld   b,0FEh
            ld   d,NONE
            ld   e,0
ks_row:     ld   a,b
            in   a,(0FEh)
            cpl
            and  1Fh
            ld   c,a
            push bc
            ld   b,5
ks_k:       srl  c
            jr   nc,ks_n
            ld   a,(hl)
            cp   K_SHIFT
            jr   nz,ks_nk
            ld   e,1
            jr   ks_n
ks_nk:      ld   d,a
ks_n:       inc  hl
            djnz ks_k
            pop  bc
            rlc  b
            jr   c,ks_row
            ld   a,d
            ret

do_keys:    call kscan
            ld   hl,edit
            ld   b,(hl)
            dec  b
            jr   z,dk_edit
            ld   hl,kprev           ; navegacion: solo el flanco de pulsar
            cp   (hl)
            ret  z
            ld   (hl),a
            cp   NONE
            ret  z
            cp   K_SPACE
            jr   nz,dk_1
            ld   (quitf),a
            ret
dk_1:       cp   K_1                ; 1-4: pestana
            jr   c,dk_2
            cp   K_1+4
            jr   nc,dk_2
            sub  K_1
            jp   set_tab
dk_2:       ld   e,IT_LEFT
            cp   K_5
            jr   z,dk_mv
            ld   e,IT_DOWN
            cp   K_6
            jr   z,dk_mv
            ld   e,IT_UP
            cp   K_7
            jr   z,dk_mv
            ld   e,IT_RIGHT
            cp   K_8
            jr   z,dk_mv
            cp   K_NL
            jp   z,activate
            ld   b,0
            cp   K_N
            jr   z,dk_spec
            ld   b,255
            cp   K_J
            ret  nz
dk_spec:    call sel_act            ; N y J: solo en una casilla del mando
            cp   ACT_PADSLOT
            ret  nz
            ld   a,b
            jp   assign
dk_mv:      ld   a,(sel)
            call item_ptr
            ld   d,0
            add  hl,de
            ld   a,(hl)
            cp   NONE
            ret  z
            ld   (sel),a
            ret

            ; esperando tecla: cualquier tecla nueva se asigna; SHIFT sola, al soltarla
dk_edit:    ld   hl,kprev
            cp   NONE
            jr   z,dke_n
            cp   (hl)
            ret  z
            ld   (hl),a
            jp   assign
dke_n:      ld   (hl),a
            ld   hl,eshift
            bit  0,e
            jr   z,dke_ns
            ld   (hl),1
            ret
dke_ns:     ld   a,(hl)
            or   a
            ret  z
            ld   a,K_SHIFT
            jp   assign

; sel_act: A = accion del elemento elegido, HL apunta a su argumento
sel_act:    ld   a,(sel)
            call item_ptr
            inc  hl
            inc  hl
            inc  hl
            ld   a,(hl)
            inc  hl
            ret

; ---------------------------------------------------------------------
;  Raton
; ---------------------------------------------------------------------
do_mouse:   ld   a,(ML_PRESS)
            rrca
            ret  nc
            ld   b,3
            call ml_cell            ; H = columna, L = fila
            ld   a,(edit)
            or   a
            jr   z,dm_nav
            ld   a,l                ; esperando tecla: NINGUNA / JOY (solo en el mando) o cancelar
            cp   22
            jr   nz,dm_cancel
            ld   a,(tab)
            cp   2
            jr   nz,dm_cancel
            ld   a,h
            cp   16
            jr   c,dm_cancel
            cp   25
            ld   a,0
            jp   c,assign
            ld   a,h
            cp   27
            jr   c,dm_cancel
            ld   a,255
            jp   assign
dm_cancel:  call edit_end
            ret

dm_nav:     ld   a,l                ; filas 1-4: pestanas
            or   a
            ret  z
            cp   5
            jr   nc,dm_items
            ld   a,h
            rrca
            rrca
            rrca
            and  3
            jp   set_tab
dm_items:   push hl                 ; (nitems no respeta HL = columna y fila del clic)
            call nitems
            pop  hl
            ld   b,a
            ld   c,0
dmi_l:      push bc
            push hl
            ld   a,c
            ex   de,hl              ; DE = (columna, fila) del raton
            call item_ptr
            ld   a,(hl)             ; fila
            cp   e
            jr   nz,dmi_n
            inc  hl
            ld   a,d                ; columna del raton - columna del elemento < ancho?
            sub  (hl)
            jr   c,dmi_n
            inc  hl
            cp   (hl)
            jr   nc,dmi_n
            pop  hl
            pop  bc
            ld   a,c
            ld   (sel),a
            jp   activate
dmi_n:      pop  hl
            pop  bc
            inc  c
            djnz dmi_l
            ret

; ---------------------------------------------------------------------
;  Acciones
; ---------------------------------------------------------------------
activate:   call sel_act
            ld   e,(hl)             ; argumento
            cp   ACT_BT
            jp   z,ac_bt
            cp   ACT_KBMODE
            jp   z,ac_kbmode
            cp   ACT_KBLAY
            jp   z,ac_kblay
            cp   ACT_PADKEYS
            jp   z,ac_padkeys
            cp   ACT_PADDEF
            jp   z,ac_paddef
            cp   ACT_PADSLOT
            jp   z,ac_slot
            cp   ACT_JOYSLOT
            ret  nz
ac_slot:    ld   a,1                ; esperar tecla
            ld   (edit),a
            xor  a
            ld   (eshift),a
            ld   (msg_t),a
            call kscan              ; lo que haya pulsado ahora (ENTER) no cuenta
            ld   (kprev),a
            call msg_clear
            ld   hl,m_key
            ld   bc,22*256+0
            call put_str
            ld   a,(tab)
            cp   2
            ret  nz
            ld   hl,m_none          ; con el raton: NINGUNA y JOY
            ld   bc,22*256+17
            call put_str
            ld   hl,m_joy
            ld   bc,22*256+28
            call put_str
            ld   bc,22*256+16
            ld   e,9
            ld   a,A_BTN
            call fill_attr
            ld   bc,22*256+27
            ld   e,5
            ld   a,A_BTN
            jp   fill_attr

ac_bt:      ld   a,(tab)            ; orden del BLE: dispositivo = pestana (0 raton, 1 teclado, 2 mando)
            or   a
            jr   nz,acb_78
            ld   a,e
            ld   (MS_BLE_ORD),a
            xor  a
            ld   (MS_BLE_ARG),a     ; 0 = la ventana de emparejado por defecto (60 s)
            call mouse_ble_order
            ld   a,(MS_BLE_ST)
            jr   acb_r
acb_78:     push de
            ld   a,3
            call c78
            ld   a,(tab)
            call mu_send            ; dispositivo
            pop  de
            ld   a,e
            call mu_send            ; orden
            xor  a
            call mu_send            ; argumento
            call mu_recv
acb_r:      ld   hl,m_sent
            jr   result

ac_kbmode:  ld   a,6
            ld   hl,kbmode
            jr   ac_op
ac_kblay:   ld   a,8
            ld   hl,kblay
ac_op:      push hl
            push de
            call c78
            pop  de
            ld   a,e
            call mu_send
            call mu_recv
            pop  hl
            bit  7,a
            jr   nz,ac_bad
            ld   (hl),e
            ld   a,50               ; el ESP32 tarda en aplicarla: la siguiente consulta, dentro de 1 s
            ld   (stat_t),a
            ld   hl,m_done
            jr   msg

ac_padkeys: ld   a,e                ; se aplica al salir de la pestana (aqui el mando no pulsa teclas)
            ld   (padkeys),a
            ld   hl,m_padk
            jr   msg

ac_paddef:  ld   hl,pad_default     ; op 7 con n = 0: los de por defecto
            ld   de,padcodes
            ld   bc,17
            ldir
            ld   a,7
            call c78
            xor  a
            call mu_send
            call mu_recv
            push af
            call draw_values
            pop  af
            ld   hl,m_done
            ; sigue en result

; result: A = respuesta del MCU (bit 7 = no valida), HL = mensaje si ha ido bien
result:     bit  7,a
            jr   z,msg
ac_bad:     ld   hl,m_bad
; msg: HL = mensaje (ASCII) en la fila 22, durante 2 segundos
msg:        push hl
            call msg_clear
            pop  hl
            ld   bc,22*256+0
            call put_str
            ld   a,100
            ld   (msg_t),a
            ret

msg_clear:  ld   b,22
            ld   a,A_MSG
            jp   clear_row

edit_end:   xor  a
            ld   (edit),a
            jr   msg_clear

; assign: A = codigo de tecla para la casilla elegida (mando o joystick). Lo manda al momento.
assign:     push af
            call edit_end
            call sel_act
            ld   e,(hl)             ; posicion
            pop  af
            ld   d,a
            ld   a,(tab)
            cp   2
            jr   z,as_pad
            ld   a,d                ; joystick: ni ".", ni NINGUNA, ni JOY
            cp   K_DOT
            jr   z,as_badj
            or   a
            jr   z,as_badj
            inc  a
            jr   z,as_badj
            ld   hl,joycodes
            ld   d,0
            add  hl,de
            ld   (hl),a
            dec  (hl)               ; (el inc de antes)
            call draw_value_sel
            call mu_clk             ; comando 21: 5 caracteres ZX81, en LOAD *JOY el espacio es 0
            ld   a,CMD_JOY
            call mu_send
            ld   a,5
            call mu_send
            ld   hl,joycodes
            ld   b,5
as_jl:      ld   a,(hl)
            and  7Fh
            call mu_send
            inc  hl
            djnz as_jl
            call mu_recv            ; 0 bien, 14 no valida
            or   a
            ld   hl,m_done
            jr   z,msg
            jr   ac_bad
as_badj:    ld   hl,m_badj
            jr   msg

as_pad:     ld   hl,padcodes
            ld   a,d
            ld   d,0
            add  hl,de
            ld   (hl),a
            push de
            call draw_value_sel
            ld   a,7                ; op 7: hasta la casilla cambiada (las de detras no se tocan; las de delante son las leidas
            call c78                ; con el op 10, o las supuestas con un STM32 que no lo tiene)
            pop  de
            ld   a,e
            inc  a
            ld   b,a
            call mu_send
            ld   hl,padcodes
as_pl:      ld   a,(hl)
            call mu_send
            inc  hl
            djnz as_pl
            call mu_recv
            ld   hl,m_done
            jp   result

; pad_keys_send: A = 0/1, op 2 (el mando como teclas)
pad_keys_send:
            push af
            ld   a,2
            call c78
            pop  af
            call mu_send
            jp   mu_recv

; pad_keys_apply: si la pestana es MANDO, deja el mando como teclas como diga SI / NO
pad_keys_apply:
            ld   a,(tab)
            cp   2
            ret  nz
            ld   a,(padkeys)
            jr   pad_keys_send

; c78: empieza el comando 78 con el op de A
c78:        push af
            call mu_clk
            ld   a,CMD_BTDEV
            call mu_send
            pop  af
            jp   mu_send

; ---------------------------------------------------------------------
;  Estado y lecturas en directo
; ---------------------------------------------------------------------
; status_refresh: el texto (op 5) y el estado (op 4) del dispositivo de la pestana, en la fila 6
status_refresh:
            ld   a,(tab)
            cp   3
            ret  nc
            or   a
            jr   nz,sr_78
            call mu_clk             ; raton: comando 77, op 5 y op 4
            ld   a,77
            call mu_send
            ld   a,5
            call mu_send
            call sr_text
            call mouse_ble_status
            ld   a,(MS_BLE_ST)
            jr   sr_col
sr_78:      ld   a,5
            call c78
            ld   a,(tab)
            call mu_send
            call sr_text
            ld   a,4
            call c78
            ld   a,(tab)
            call mu_send
            call mu_recv
            push af
            call mu_recv            ; segundos que quedan de la ventana de emparejado
            call sr_secs
            pop  af
sr_col:     ld   e,A_STWAIT         ; color: verde conectado, amarillo emparejando o sin modulo, blanco lo demas
            bit  7,a
            jr   z,sr_c
            ld   e,A_STOK
            bit  0,a
            jr   nz,sr_c
            ld   e,A_STWAIT
            bit  1,a
            jr   nz,sr_c
            ld   e,A_BG
sr_c:       ld   a,e
            ld   bc,6*256+9
            ld   e,16
            jp   fill_attr

; joy_refresh: en la pestana JOYSTICK, vuelve a leer las teclas (pueden cambiar con LOAD *JOY desde fuera) y las pinta
joy_refresh:
            ld   a,(tab)
            cp   3
            ret  nz
            call joy_read
            jp   draw_values

; pad_read: las 17 teclas del mando (op 10 del 78: n = 17, los 17 codigos del op 7 y un estado). Un STM32 viejo contesta 0x80:
;           se quedan las de fabrica o las ultimas mandadas.
pad_read:   ld   a,10
            call c78
            call mu_recv
            cp   17
            ret  nz
            ld   hl,padcodes
            ld   b,17
prd_l:      call mu_recv
            ld   (hl),a
            inc  hl
            djnz prd_l
            jp   mu_recv            ; estado

; joy_read: las teclas del joystick DB9 (op 9 del 78: 5 caracteres ZX81, 0 = ESPACIO, y un estado). Un STM32 viejo contesta 0x80
;           en el primer byte: se quedan las ultimas mandadas.
joy_read:   ld   a,9
            call c78
            call mu_recv
            bit  7,a
            ret  nz
            ld   hl,joycodes
            ld   b,5
jrd_l:      or   a
            jr   nz,jrd_s
            ld   a,K_SPACE
jrd_s:      ld   (hl),a
            inc  hl
            call mu_recv            ; la siguiente tecla; tras la quinta, el estado
            djnz jrd_l
            ret

; kb_query: en la pestana TECLADO, el modo y la distribucion reales (op 6 con 255: bit0 conectado, bit1 juego, bit2 US). Con un
;           firmware que no sabe consultar (bit7) se queda lo ultimo mandado; sin teclado, nada marcado.
kb_query:   ld   a,(tab)
            cp   1
            ret  nz
            ld   a,6
            call c78
            ld   a,255
            call mu_send
            call mu_recv
            bit  7,a
            ret  nz
            push af                 ; fila 16: conectado o no
            ld   hl,m_kbon
            rrca
            jr   c,kq_p
            ld   hl,m_kboff
kq_p:       ld   bc,16*256+0
            call put_str
            pop  af
            rrca                    ; CF = conectado
            jr   nc,kq_none
            ld   d,a
            and  1
            ld   (kbmode),a
            ld   a,d
            rrca
            and  1
            ld   (kblay),a
            ret
kq_none:    ld   a,NONE
            ld   (kbmode),a
            ld   (kblay),a
            ret

; mouse_state: mouse_ok = 1 si el raton esta conectado segun el estado BLE (op 4 del 77, bit0). Si el modulo WiFi no ha contado
;              su estado (bit7 a 0), se deja usar el raton igualmente (decide ml_connected).
mouse_state:
            call mouse_ble_status
            ld   a,(MS_BLE_ST)
            rlca
            ld   a,1
            jr   nc,ms_s
            ld   a,(MS_BLE_ST)
            and  1
ms_s:       ld   (mouse_ok),a
            ret

; sr_secs: A = segundos del op 4. Mientras el estado es la clave del teclado (PASSKEY ...: el texto del op 5 no los lleva), los
;          pinta en la fila 6, columna 26 ("25S"); si no, borra ese hueco. PAIRING ya trae los segundos en el texto.
sr_secs:    ld   bc,6*256+26
            ld   e,a
            ld   a,(stbuf)
            cp   53                 ; 'P'
            jr   nz,ss_clr
            ld   a,(stbuf+2)
            cp   56                 ; 'S' (PAIRING lleva 'I')
            jr   nz,ss_clr
            ld   a,e
            or   a
            jr   z,ss_clr
            cp   100
            jr   c,ss_n
            ld   a,99
ss_n:       ld   d,10
            call pn_dig             ; decenas; A = unidades
            add  a,28
            call put_ch
            ld   a,56               ; 'S'
            call put_ch
            xor  a
            jp   put_ch
ss_clr:     ld   d,4
ssc_l:      xor  a
            call put_ch
            dec  d
            jr   nz,ssc_l
            ret

; sr_text: recibe 16 caracteres ZX81 y el estado, y los pinta en la fila 6, columna 9
sr_text:    ld   hl,stbuf
            ld   b,17
srt_l:      call mu_recv
            ld   (hl),a
            inc  hl
            djnz srt_l
            xor  a                  ; el byte de estado no se pinta: detras del texto, solo espacios
            ld   (stbuf+16),a
            ld   de,stbuf
            ld   bc,6*256+9
srt_r:      ld   a,c                ; el resto, hasta la columna 25 (detras de stbuf+16 todo son espacios)
            cp   25
            ret  nc
            ld   a,(de)
            inc  de
            call put_ch
            jr   srt_r

; pad_poll: op 0 (10 bytes) y las 4 direcciones de la cruceta o del stick izquierdo en dirbits
pad_poll:   xor  a
            call c78
            ld   hl,padbuf
            ld   b,10
pp_l:       call mu_recv
            ld   (hl),a
            inc  hl
            djnz pp_l
            ld   a,(padbuf+2)       ; cruceta: bit0 arriba, 1 abajo, 2 izquierda, 3 derecha
            and  0Fh
            ld   e,a
            ld   a,(padbuf+4)       ; ly: <= -64 arriba, >= 64 abajo
            ld   bc,0201h
            call pp_axis
            ld   a,(padbuf+3)       ; lx: izquierda / derecha
            ld   bc,0804h
            call pp_axis
            ld   a,e
            ld   (dirbits),a
            ret
; pp_axis: A = eje con signo; C = bit si es negativo (<= -64), B = bit si es positivo (>= 64), acumulados en E
pp_axis:    cp   40h
            ret  c
            cp   80h
            jr   c,pa_pos
            cp   0C1h
            ret  nc
            ld   a,e
            or   c
            ld   e,a
            ret
pa_pos:     ld   a,e
            or   b
            ld   e,a
            ret

; paint_live: en RATON, la posicion y los botones del raton
paint_live: ld   a,(tab)
            or   a
            ret  nz
            ld   a,(MP_X)
            ld   bc,14*256+3
            call put_num3
            ld   a,(MP_Y)
            ld   bc,14*256+11
            call put_num3
            ld   bc,14*256+26       ; I (bit0)
            ld   a,(ML_BTN)
            and  1
            call pl_btn
            ld   bc,14*256+28       ; C (bit2)
            ld   a,(ML_BTN)
            and  4
            call pl_btn
            ld   bc,14*256+30       ; D (bit1)
            ld   a,(ML_BTN)
            and  2
pl_btn:     ld   a,A_BTN
            jr   z,plb_s
            ld   a,A_LIVE
plb_s:      ld   e,1
            jp   fill_attr

; ---------------------------------------------------------------------
;  Dibujo
; ---------------------------------------------------------------------
; cell_addr: B = fila, C = columna -> HL = primera linea de la celda en el bitmap
cell_addr:  ld   a,b
            and  18h
            or   HFILE/256
            ld   h,a
            ld   a,b
            and  7
            rrca
            rrca
            rrca
            add  a,c
            ld   l,a
            ret

; attr_addr: B = fila, C = columna -> HL = su atributo
attr_addr:  ld   a,b
            rrca
            rrca
            rrca
            ld   l,a
            and  3
            or   ATTRB/256
            ld   h,a
            ld   a,l
            and  0E0h
            add  a,c
            ld   l,a
            ret

; fill_attr: A = color, B = fila, C = columna, E = ancho. Conserva BC
fill_attr:  push bc
            ld   d,a
            call attr_addr
            ld   b,e
fa_l:       ld   (hl),d
            inc  hl
            djnz fa_l
            pop  bc
            ret

; fill_row: A = color de toda la fila B
fill_row:   ld   c,0
            ld   e,32
            jr   fill_attr

; clear_row: fila B en blanco y con el color A. Conserva B
clear_row:  push bc
            push af
            ld   c,0
            call cell_addr
            ld   e,8
cr_l:       push hl
            ld   (hl),0
            push de
            ld   d,h
            ld   e,l
            inc  de
            ld   bc,31
            ldir
            pop  de
            pop  hl
            inc  h
            dec  e
            jr   nz,cr_l
            pop  af
            pop  bc
            push bc
            call fill_row
            pop  bc
            ret

; put_ch: A = caracter ZX81 (0-63) en B,C; avanza C. Conserva B, DE y HL
put_ch:     push de
            push hl
            and  3Fh
            ld   l,a
            ld   h,0
            add  hl,hl
            add  hl,hl
            add  hl,hl
            ld   de,ROMFONT
            add  hl,de
            ex   de,hl
            call cell_addr
            push bc
            ld   b,8
pc_l:       ld   a,(de)
            ld   (hl),a
            inc  de
            inc  h
            djnz pc_l
            pop  bc
            inc  c
            pop  hl
            pop  de
            ret

; put_str: HL = texto ASCII terminado en 0, en B,C. Deja HL en el 0
put_str:    ld   a,(hl)
            or   a
            ret  z
            call asc2zx
            call put_ch
            inc  hl
            jr   put_str

; asc2zx: A = caracter ASCII (mayusculas, cifras y algunos signos) -> A = codigo ZX81
asc2zx:     cp   'A'
            jr   c,az_n
            sub  'A'-38
            ret
az_n:       cp   '0'
            jr   c,az_s
            cp   '9'+1
            jr   nc,az_s
            sub  '0'-28
            ret
az_s:       push hl
            ld   hl,symtab
az_l:       cp   (hl)
            inc  hl
            jr   z,az_f
            inc  hl
            inc  (hl)
            dec  (hl)
            jr   nz,az_l
            pop  hl
            xor  a
            ret
az_f:       ld   a,(hl)
            pop  hl
            ret

; put_num3: A = numero, 3 cifras en B,C
put_num3:   ld   d,100
            call pn_dig
            ld   d,10
            call pn_dig
            add  a,28
            jp   put_ch
pn_dig:     ld   e,28
pnd_l:      cp   d
            jr   c,pnd_e
            sub  d
            inc  e
            jr   pnd_l
pnd_e:      push af
            ld   a,e
            call put_ch
            pop  af
            ret

; draw_statics: HL = lista de (fila, columna, "texto", 0), acabada en NONE
draw_statics:
            ld   a,(hl)
            cp   NONE
            ret  z
            ld   b,a
            inc  hl
            ld   c,(hl)
            inc  hl
            call put_str
            inc  hl
            jr   draw_statics

; =====================================================================
;  Datos
; =====================================================================
tick:       defb 0
tab:        defb 0
sel:        defb 0
edit:       defb 0                  ; 1 = esperando la tecla para la casilla elegida
eshift:     defb 0                  ; SHIFT se ha pulsado sola mientras se espera tecla
kprev:      defb NONE
quitf:      defb 0
mouse_ok:   defb 1                  ; mouse_state: el raton esta conectado segun el estado BLE
stat_t:     defb 1
msg_t:      defb 0
kbmode:     defb NONE               ; lo ultimo mandado (NONE = no se sabe)
kblay:      defb NONE
padkeys:    defb 1                  ; el mando como teclas (activado al arrancar la placa)
dirbits:    defb 0
padbuf:     defs 10
stbuf:      defs 33                 ; 16 caracteres + estado, y 16 ceros de relleno para sr_text

; teclas del mando, en el orden del op 7: ARRIBA ABAJO IZQUIERDA DERECHA A B X Y LB RB LT RT SELECT START L3 R3 HOME
padcodes:   defb 255,255,255,255,255,255,0,0,0,0,0,0,0,K_NL,0,0,0
pad_default:
            defb 255,255,255,255,255,255,0,0,0,0,0,0,0,K_NL,0,0,0
; teclas del joystick (LOAD *JOY): arriba, abajo, izquierda, derecha, fuego. Se leen con el op 9; si no se puede, las de arranque: 7 6 5 8 ESPACIO
joycodes:   defb K_7,K_6,K_5,K_8,K_SPACE

; matriz del teclado: una fila por semifila ($FE..$7F), bit0..bit4
keytab:     defb K_SHIFT,63,61,40,59    ; SHIFT Z X C V
            defb 38,56,41,43,44         ; A S D F G
            defb 54,60,42,55,57         ; Q W E R T
            defb 29,30,31,32,33         ; 1 2 3 4 5
            defb 28,37,36,35,34         ; 0 9 8 7 6
            defb 53,52,46,58,62         ; P O I U Y
            defb K_NL,49,48,47,45       ; NEW LINE L K J H
            defb K_SPACE,K_DOT,50,51,39 ; ESPACIO . M N B

; signos ASCII -> ZX81 (pares; acaba en 0,0)
symtab:     defb ' ',0, '"',11, '$',13, ':',14, '?',15, '(',16, ')',17, '>',18, '<',19, '=',20
            defb '+',21, '-',22, '*',23, '/',24, ';',25, ',',26, '.',27, 0,0

kn_joy:     defb "JOY",0
kn_none:    defb "---",0
kn_spc:     defb "SPC",0
kn_nl:      defb "ENT",0
kn_sh:      defb "SHF",0

m_key:      defb "PRESS A KEY",0
m_none:     defb "NONE",0
m_joy:      defb "JOY",0
m_sent:     defb "ORDER SENT",0
m_done:     defb "DONE",0
m_bad:      defb "NOT VALID",0
m_badj:     defb "KEY NOT VALID ON THE JOYSTICK",0
m_kbon:     defb "KEYBOARD CONNECTED    ",0
m_kboff:    defb "KEYBOARD NOT CONNECTED",0
m_padk:     defb "APPLIED ON LEAVING GAMEPAD",0

; ---- textos fijos ----
st_frame:   defb 0,1,"BLUETOOTH AND JOYSTICK SETUP",0
            defb 23,0,"1-4:TAB 5678:MOVE SPACE:QUIT",0
            defb 4,1,"MOUSE",0
            defb 4,8,"KEYBOARD",0
            defb 4,17,"GAMEPAD",0
            defb 4,24,"JOYSTICK",0
            defb NONE

tab_statics: defw st_mouse,st_keyb,st_pad,st_joy

st_mouse:   defb 6,0,"STATUS:",0
            defb 8,1,"PAIR",0
            defb 8,13,"CONNECT",0
            defb 8,24,"FORGET",0
            defb 10,1,"ENABLE",0
            defb 10,13,"DISABLE",0
            defb 12,0,"MOUSE TEST",0
            defb 14,1,"X:",0
            defb 14,9,"Y:",0
            defb 14,17,"BUTTONS:",0
            defb 14,26,"L M R",0
            defb 17,0,"TO PAIR IT, PRESS PAIR AND PUT",0
            defb 18,0,"THE MOUSE IN PAIRING MODE",0
            defb 19,0,"(YOU HAVE 60 SECONDS)",0
            defb NONE

st_keyb:    defb 6,0,"STATUS:",0
            defb 8,1,"PAIR",0
            defb 8,13,"CONNECT",0
            defb 8,24,"FORGET",0
            defb 10,1,"ENABLE",0
            defb 10,13,"DISABLE",0
            defb 12,0,"MODE",0
            defb 12,14,"TEXT",0
            defb 12,23,"GAME",0
            defb 14,0,"LAYOUT",0
            defb 14,14,"ES",0
            defb 14,23,"US",0
            defb 17,0,"TO PAIR IT, PRESS PAIR AND TYPE",0
            defb 18,0,"ON THE BT KEYBOARD THE PASSKEY",0
            defb 19,0,"SHOWN IN STATUS, THEN ENTER.",0
            defb 20,0,"CTRL+ALT+SPACE: TEXT/GAME MODE",0
            defb NONE

st_pad:     defb 6,0,"STATUS:",0
            defb 8,1,"PAIR",0
            defb 8,13,"CONNECT",0
            defb 8,24,"FORGET",0
            defb 10,1,"ENABLE",0
            defb 10,13,"DISABLE",0
            defb 12,0,"AS KEYS",0
            defb 12,14,"YES",0
            defb 12,19,"NO",0
            defb 12,24,"DEFAULT",0
            defb 14,0,"UP",0
            defb 15,0,"DOWN",0
            defb 16,0,"LEFT",0
            defb 17,0,"RIGHT",0
            defb 18,0,"A",0
            defb 19,0,"B",0
            defb 14,11,"X",0
            defb 15,11,"Y",0
            defb 16,11,"LB",0
            defb 17,11,"RB",0
            defb 18,11,"LT",0
            defb 19,11,"RT",0
            defb 14,22,"SELECT",0
            defb 15,22,"START",0
            defb 16,22,"L3",0
            defb 17,22,"R3",0
            defb 18,22,"HOME",0
            defb 21,0,"ENTER: KEY  N: NONE  J: JOY",0
            defb NONE

st_joy:     defb 6,0,"DB9 JOYSTICK KEYS",0
            defb 8,11,"UP",0
            defb 9,11,"DOWN",0
            defb 10,11,"LEFT",0
            defb 11,11,"RIGHT",0
            defb 12,11,"FIRE",0
            defb 21,0,"ENTER: KEY",0
            defb NONE

; ---- elementos de cada pestana: fila, columna, ancho, accion, argumento, arriba, abajo, izquierda, derecha ----
tab_items:  defw it_mouse,it_keyb,it_pad,it_joy
tab_nitems: defb 5,9,25,5

it_mouse:   defb 8,0,11,  ACT_BT,1,   NONE,3,NONE,1
            defb 8,12,10, ACT_BT,2,   NONE,4,0,2
            defb 8,23,9,  ACT_BT,3,   NONE,4,1,NONE
            defb 10,0,9,  ACT_BT,4,   0,NONE,NONE,4
            defb 10,12,9, ACT_BT,5,   1,NONE,3,NONE

it_keyb:    defb 8,0,11,  ACT_BT,1,   NONE,3,NONE,1
            defb 8,12,10, ACT_BT,2,   NONE,4,0,2
            defb 8,23,9,  ACT_BT,3,   NONE,4,1,NONE
            defb 10,0,9,  ACT_BT,4,   0,5,NONE,4
            defb 10,12,9, ACT_BT,5,   1,6,3,NONE
            defb 12,13,7, ACT_KBMODE,0, 3,7,NONE,6       ; 5 TEXTO
            defb 12,22,7, ACT_KBMODE,1, 4,8,5,NONE       ; 6 JUEGO
            defb 14,13,4, ACT_KBLAY,0,  5,NONE,NONE,8    ; 7 ES
            defb 14,22,4, ACT_KBLAY,1,  6,NONE,7,NONE    ; 8 US

it_pad:     defb 8,0,11,  ACT_BT,1,   NONE,3,NONE,1
            defb 8,12,10, ACT_BT,2,   NONE,4,0,2
            defb 8,23,9,  ACT_BT,3,   NONE,4,1,NONE
            defb 10,0,9,  ACT_BT,4,   0,5,NONE,4
            defb 10,12,9, ACT_BT,5,   1,6,3,NONE
            defb 12,13,4, ACT_PADKEYS,1, 3,8,NONE,6      ; 5 SI
            defb 12,18,4, ACT_PADKEYS,0, 4,14,5,7        ; 6 NO
            defb 12,23,9, ACT_PADDEF,0,  4,20,6,NONE     ; 7 DEFECTO
            ; casillas 0-16 = elementos 8-24 (3 columnas: 0-5, 6-11, 12-16)
            defb 14,0,10, ACT_PADSLOT,0,  5,9,NONE,14
            defb 15,0,10, ACT_PADSLOT,1,  8,10,NONE,15
            defb 16,0,10, ACT_PADSLOT,2,  9,11,NONE,16
            defb 17,0,10, ACT_PADSLOT,3,  10,12,NONE,17
            defb 18,0,10, ACT_PADSLOT,4,  11,13,NONE,18
            defb 19,0,10, ACT_PADSLOT,5,  12,NONE,NONE,19
            defb 14,11,10, ACT_PADSLOT,6,  6,15,8,20
            defb 15,11,10, ACT_PADSLOT,7,  14,16,9,21
            defb 16,11,10, ACT_PADSLOT,8,  15,17,10,22
            defb 17,11,10, ACT_PADSLOT,9,  16,18,11,23
            defb 18,11,10, ACT_PADSLOT,10, 17,19,12,24
            defb 19,11,10, ACT_PADSLOT,11, 18,NONE,13,24
            defb 14,22,10, ACT_PADSLOT,12, 7,21,14,NONE
            defb 15,22,10, ACT_PADSLOT,13, 20,22,15,NONE
            defb 16,22,10, ACT_PADSLOT,14, 21,23,16,NONE
            defb 17,22,10, ACT_PADSLOT,15, 22,24,17,NONE
            defb 18,22,10, ACT_PADSLOT,16, 23,NONE,18,NONE

it_joy:     defb 8,11,10,  ACT_JOYSLOT,0, NONE,1,NONE,NONE
            defb 9,11,10,  ACT_JOYSLOT,1, 0,2,NONE,NONE
            defb 10,11,10, ACT_JOYSLOT,2, 1,3,NONE,NONE
            defb 11,11,10, ACT_JOYSLOT,3, 2,4,NONE,NONE
            defb 12,11,10, ACT_JOYSLOT,4, 3,NONE,NONE,NONE

            include "icons.inc"
            include "mouselib.inc"

prog_end:                           ; debe quedar por debajo de MS_BASE ($7E00): compila.bat lo comprueba
