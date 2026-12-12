; =============================================================
; SPR80.ASM -- prueba de los sprites en los modos de 70 y 80 columnas
;
; En 70 y 80 columnas cada pixel de sprite vale DOS pixeles del texto
; (el mismo tamano que en 32 columnas): el area visible son 560 pixeles
; de texto = 280 pixeles de sprite, X = 32..311 (la columna 0 es X=32).
; Los sprites de formato A, de 8x8, se dibujan encima del texto.
;
; El programa no vuelve a BASIC para cambiar de modo: dibuja su propia pantalla
; de texto (OVR_SCR, $8000, la pantalla alternativa POKE 2096-2098) con una
; regla de cifras arriba y abajo y un bloque negro en la primera y la ultima
; columna, y cambia entre 70 y 80 columnas con POKE 2045 (173 / 174).
;   SPACE = cambia entre 70 y 80 columnas
;   M     = congelar / reanudar el sprite que se mueve
;   Q     = salir (apaga los sprites y vuelve a BASIC)
;
; Sprites (X e Y de sprite; pantalla = sprite - 32):
;    0 rojo      8x8 que recorre la fila Y=24 de X=24 a X=314 (sale por los dos lados)
;    1 y 2 verde  pegados al borde izquierdo (X=32) y al derecho (X=304), Y=48
;    3 y 4 azul   a medio salir: X=28 (solo se ven 4 pixeles) y X=308, Y=72
;    5 y 6 magenta una columna de 1 pixel de sprite (mascara $80 / $01):
;                  la primera (X=32) y la ultima (X=311), Y=96
;    7 y 8 rojo   en la fila de arriba del todo (Y=0), izquierda y derecha
;    9 y 10 azul  en la fila de abajo del todo (Y=184), izquierda y derecha
;   11 verde      2 pixeles en el centro, Y=96
; Calibracion: los cuadrados verdes y las columnas magenta tienen que quedar
; justo en los bordes del texto de referencia (bloques negros de la primera y
; la ultima columna); los azules a medio salir se recortan en X=32 y X=312.
;
; Ensamblar: pasmo spr80.asm spr80.bin spr80.sym
; Cargar desde BASIC: SPR80.B81 (LOAD FAST "SPR80.BIN" CODE 30000 y RAND USR 30000)
; =============================================================

        org 30000

SPR_SEL  equ 2100
SPR_EN   equ 2101
SPR_XL   equ 2102
SPR_XH   equ 2103
SPR_Y    equ 2104
SPR_COL  equ 2105       ; formato A: color de cada fila (tinta*16+papel)
SPR_PAGE equ 2130       ; pagina 0 = formato A
POKE_SF  equ 2045       ; modo de video: 173 = 70 columnas, 174 = 80, 85 = normal
OVR_ADR  equ 2096       ; pantalla alternativa (2 bytes) y 2098 = 170 para activarla
OVR_SCR  equ 8000h      ; la pantalla alternativa: datos, no codigo (1 + 24 * 81 bytes)
Z_0      equ 1Ch        ; caracter '0'
Z_INV    equ 80h        ; bit de video inverso: un espacio inverso es un bloque
NSPR     equ 12
XMIN     equ 24         ; limites del sprite que se mueve
XMAX     equ 314

start:  ; --- color Chroma81 activo ---
        ld bc,7fefh
        ld a,20h
        out (c),a

        ld a,1
        ld (moven),a
        ld hl,XMIN
        ld (xpos),hl
        xor a
        ld (dirn),a
        call defall
        ld a,70
        ld (wd_w),a
        call setmode

main:   call waitvs
        call movspr
        call keys
        or a
        jr z,main
        cp 1
        jr nz,quit
        ld a,(wd_w)             ; SPACE: 70 <-> 80 columnas
        ld b,a
        ld a,150
        sub b
        ld (wd_w),a
        call setmode
        jr main

; --- salida: sprites fuera, modo normal ---
quit:   ld b,64
        ld c,0
qs:     ld a,c
        ld (SPR_SEL),a
        xor a
        ld (SPR_EN),a
        inc c
        djnz qs
        ld a,85
        ld (POKE_SF),a          ; modo ZX81 normal (y apaga la pantalla alternativa)
        ld bc,0
        ret

; -------------------------------------------------------------
; setmode: dibuja la pantalla de wd_w columnas y pone el modo
; -------------------------------------------------------------
setmode:
        ld a,(wd_w)
        call wd_fill
        ld hl,OVR_SCR
        ld (OVR_ADR),hl
        ld a,170
        ld (OVR_ADR+2),a
        ld a,(wd_w)
        cp 70
        ld a,173
        jr z,sm1
        ld a,174
sm1:    ld (POKE_SF),a
        ret

; A = columnas (70 u 80) -> pantalla de 24 filas en OVR_SCR: un bloque en la
; primera y la ultima columna; filas 0 y 23, las unidades de la columna; filas
; 1 y 22, las decenas
wd_fill:
        ld (wd_w),a
        ld hl,OVR_SCR
        ld (hl),0               ; byte inicial (el hardware no lo usa)
        inc hl
        ld d,0                  ; D = fila
wdf1:   ld e,0                  ; E = columna
        ld bc,0                 ; B = decenas, C = unidades de E
wdf2:   ld a,e
        or a
        jr z,wdf_ed             ; primera columna
        ld a,(wd_w)
        dec a
        cp e
        jr z,wdf_ed             ; ultima columna
        ld a,d
        or a
        jr z,wdf_un
        cp 23
        jr z,wdf_un
        cp 1
        jr z,wdf_te
        cp 22
        jr z,wdf_te
        xor a
        jr wdf_pt
wdf_ed: ld a,Z_INV
        jr wdf_pt
wdf_un: ld a,c
        add a,Z_0
        jr wdf_pt
wdf_te: ld a,b
        add a,Z_0
wdf_pt: ld (hl),a
        inc hl
        inc c
        ld a,c
        cp 10
        jr nz,wdf3
        ld c,0
        inc b
wdf3:   inc e
        ld a,(wd_w)
        cp e
        jr nz,wdf2
        ld (hl),0               ; byte de relleno de la fila (el NEWLINE)
        inc hl
        inc d
        ld a,d
        cp 24
        jr nz,wdf1
        ret

; -------------------------------------------------------------
; waitvs: espera el flanco de subida del VSYNC (bit 0, puerto $AF)
; -------------------------------------------------------------
waitvs: in a,(0afh)
        rrca
        jr c,waitvs
wvs2:   in a,(0afh)
        rrca
        jr nc,wvs2
        ret

; -------------------------------------------------------------
; defall: define y activa los NSPR sprites de la tabla
; -------------------------------------------------------------
defall: ld hl,tbl
        ld a,NSPR
        ld (cnt),a
dl:     ld a,(hl)
        ld (SPR_SEL),a
        inc hl
        ld a,(hl)
        ld (SPR_XL),a
        inc hl
        ld a,(hl)
        ld (SPR_XH),a
        inc hl
        ld a,(hl)
        ld (SPR_Y),a
        inc hl
        ld e,(hl)               ; color
        inc hl
        ld d,(hl)               ; mascara
        inc hl
        xor a
        ld (SPR_PAGE),a
        push hl
        ld hl,SPR_COL
        ld b,8
dc:     ld (hl),e               ; color de las 8 filas
        inc hl
        djnz dc
        ld b,8
dp:     ld (hl),0ffh            ; pixel: todos
        inc hl
        djnz dp
        ld b,8
dm:     ld (hl),d               ; mascara de las 8 filas
        inc hl
        djnz dm
        ld a,1
        ld (SPR_EN),a
        pop hl
        ld a,(cnt)
        dec a
        ld (cnt),a
        jr nz,dl
        ret

; -------------------------------------------------------------
; movspr: mueve el sprite 0 de lado a lado (2 pixeles de sprite por imagen)
; -------------------------------------------------------------
movspr: ld a,(moven)
        or a
        ret z
        ld hl,(xpos)
        ld a,(dirn)
        or a
        jr nz,mneg
        inc hl
        inc hl
        ld de,XMAX
        push hl
        or a
        sbc hl,de
        pop hl
        jr c,mok
        ld a,1
        ld (dirn),a
        jr mok
mneg:   dec hl
        dec hl
        ld de,XMIN
        push hl
        or a
        sbc hl,de
        pop hl
        jr nc,mok
        xor a
        ld (dirn),a
mok:    ld (xpos),hl
        xor a
        ld (SPR_SEL),a
        ld a,l
        ld (SPR_XL),a
        ld a,h
        ld (SPR_XH),a
        ret

; -------------------------------------------------------------
; keys: A = 0 sigue, 1 cambiar de modo (SPACE), 2 salir (Q)
; -------------------------------------------------------------
keys:   ld a,7fh
        in a,(0feh)
        rrca
        jr c,knosp
kwait:  ld a,7fh
        in a,(0feh)
        rrca
        jr nc,kwait
        ld a,1
        ret
knosp:  ld a,7fh
        in a,(0feh)
        and 4
        jr nz,knom
kwm:    ld a,7fh
        in a,(0feh)
        and 4
        jr z,kwm
        ld a,(moven)
        xor 1
        ld (moven),a
knom:   ld a,0fbh
        in a,(0feh)
        and 1
        jr nz,knoq
        ld a,2
        ret
knoq:   xor a
        ret

wd_w:   defb 70
moven:  defb 1
dirn:   defb 0
cnt:    defb 0
xpos:   defw XMIN

; sprite, X (2 bytes), Y (con los 32 de desplazamiento), color (tinta*16+papel), mascara
tbl:    defb 0
        defw XMIN
        defb 32+24,22h,0ffh
        defb 1
        defw 32
        defb 32+48,44h,0ffh
        defb 2
        defw 304
        defb 32+48,44h,0ffh
        defb 3
        defw 28
        defb 32+72,11h,0ffh
        defb 4
        defw 308
        defb 32+72,11h,0ffh
        defb 5
        defw 32
        defb 32+96,33h,80h
        defb 6
        defw 311
        defb 32+96,33h,01h
        defb 7
        defw 32
        defb 32+0,22h,0ffh
        defb 8
        defw 304
        defb 32+0,22h,0ffh
        defb 9
        defw 32
        defb 32+184,11h,0ffh
        defb 10
        defw 304
        defb 32+184,11h,0ffh
        defb 11
        defw 168
        defb 32+96,44h,18h
