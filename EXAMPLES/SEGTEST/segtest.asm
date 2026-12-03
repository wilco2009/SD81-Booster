; =============================================================
; SEGTEST.ASM -- prueba de los segmentos CS/DS/ES de la FPGA
;
; Ver claude/planning/segmentos_z80.md. Solo para la placa con la FPGA
; de los segmentos (el emulador todavia no los tiene).
;
; Se ejecuta en FAST (sin NMI), con DI. Usa la ventana del bloque 5
; ($A000-$BFFF) y las paginas 20-24, que DESTRUYE (no hay que tener
; ahi nada que importe: disco RAM de CP/M, pantallas guardadas...).
;
;   base de la ventana (mapper)  pagina 20 (P0)
;   DS = 1                       pagina 21
;   ES = 2                       pagina 22
;   CS (prueba 9, bloque 1)      pagina 24 (codigo de prueba en $2100)
;
; Cada prueba deja su resultado en RSLT+n (0 = OK, otra cosa = fallo, FF =
; no se ha ejecutado). USR devuelve el numero de pruebas con fallo.
;   1  registros: escritura y lectura de CS/DS/ES/SEGMASK ($C0EF-$C3EF)
;      y del bit de activacion (registro 12 / indice 21 de $3FEF).
;      Bits del fallo: 1 CS, 2 DS, 4 ES, 8 SEGMASK, 16 activo, 32 inactivo, 64 SS
;   2  desactivados no hacen nada: LD A,($A000) lee la pagina base
;   3  lectura de datos por DS
;   4  escritura por ES (y ni DS ni la base cambian)
;   5  LDIR: 256 bytes de DS a ES
;   6  INC (HL): lee y escribe en DS (ES no cambia)
;   7  SET 7,(IX+3) (DD CB d op): lee y escribe en DS
;   8  LD (IX+4),n (DD 36 d n): escribe en ES
;   9  CS: codigo en el bloque 1 desde la pagina 24 (opcodes y operandos
;      por CS), con una lectura de datos que sigue yendo por DS.
;      Bits del fallo: 1 la lectura no fue por DS, 2 el operando no vino
;      de CS, 4 la suma no funciona en el bloque 1 (no se salta)
;      (si el programa se cuelga en esta prueba, CS no se aplica)
;  Si la prueba 1 falla (FPGA sin segmentos) no se hace ninguna mas.
;  10  pila dentro de la ventana: PUSH, CALL y RET sin segmento
;      con SS = 0 (si el programa se cuelga aqui, la pila no va por SS)
;  11  pila por SS = 3 (pagina 23): PUSH, CALL y RET en la pagina de SS
;      Bits del fallo (10 y 11): 1 CALL/RET, 2 POP, 4 el PUSH no esta en
;      su pagina, 8 otra pagina cambio
;
; Ensamblar: pasmo segtest.asm segtest.bin segtest.sym
; Cargar desde BASIC: SEGTEST.B81 (LOAD FAST "SEGTEST.BIN" CODE 30000)
; =============================================================

        org 30000

        jp start
RSLT:    ds 12                   ; 30003...: RSLT+1 = prueba 1, etc.

MAPP    equ 0E7h                ; mapper
DBG     equ 3FEFh               ; puerto del depurador: registro 12 y indice 21
WBLK    equ 5                   ; bloque de la ventana
WIN     equ 0A000h
P0      equ 20                  ; pagina base de la ventana
PDS     equ 21
PES     equ 22
CBLK    equ 1                   ; bloque de la prueba de CS ($2000-$3FFF)
PCODE   equ 24                  ; pagina con el codigo de la prueba de CS
NTEST   equ 11

; registros de segmentos: OUT (C),A con B = $C0 + r
SREG_CS equ 0C0h
SREG_DS equ 0C1h
SREG_ES equ 0C2h
SREG_MK equ 0C3h
SREG_SS equ 0C4h
PSS     equ 23                  ; SS = 3 (prueba 11)

start:  ld a,i                  ; P/V = IFF2: si las interrupciones estaban activas
        push af
        di
        push ix
        ld (savesp),sp

        ld hl,RSLT               ; FF = no ejecutada
        ld b,12
clr:    ld (hl),0FFh
        inc hl
        djnz clr

        ld bc,WBLK*256+MAPP     ; paginas de los bloques 5 y 1, para dejarlas igual
        in a,(c)
        and 3fh
        ld (sav5),a
        ld bc,CBLK*256+MAPP
        in a,(c)
        and 3fh
        ld (sav1),a

        call seg_off
        call seg_zero
        call prepare

; ---------------- prueba 1: registros ----------------
        ld e,0
        ld b,SREG_CS
        ld a,3
        call rdwr
        jr z,t1a
        set 0,e
t1a:    ld b,SREG_DS
        ld a,1
        call rdwr
        jr z,t1b
        set 1,e
t1b:    ld b,SREG_ES
        ld a,2
        call rdwr
        jr z,t1c
        set 2,e
t1c:    ld b,SREG_MK
        ld a,1 shl WBLK
        call rdwr
        jr z,t1s
        set 3,e
t1s:    ld b,SREG_SS
        ld a,3
        call rdwr
        jr z,t1t
        set 6,e
t1t:    xor a                   ; SS vuelve a 0 (la prueba 10 lo necesita)
        call setreg
t1d:    call seg_on
        call seg_state
        cp 1
        jr z,t1e
        set 4,e
t1e:    call seg_off
        call seg_state
        or a
        jr z,t1f
        set 5,e
t1f:    ld a,e
        ld (RSLT+1),a
        or a                    ; sin los registros (otra FPGA) no se sigue:
        jp nz,done              ; las demas se quedan en FF (no ejecutadas)

; ---------------- prueba 2: desactivados ----------------
        ld a,(WIN)              ; DS = 1 escrito, pero sin activar
        xor P0                  ; 0 = OK (xor: nunca da FF)
        ld (RSLT+2),a

; ---------------- prueba 3: lectura por DS ----------------
        call seg_on
        ld a,(WIN)
        ld e,a
        call seg_off
        ld a,e
        xor PDS                 ; 0 = OK
        ld (RSLT+3),a

; ---------------- prueba 4: escritura por ES ----------------
        call seg_on
        ld a,77h
        ld (WIN+1),a
        call seg_off
        ld e,0
        ld hl,WIN+1
        ld a,PES
        call peekp
        cp 77h
        jr z,t4a
        set 0,e
t4a:    ld a,PDS
        call peekp
        cp PDS
        jr z,t4b
        set 1,e
t4b:    ld a,P0
        call peekp
        cp P0
        jr z,t4c
        set 2,e
t4c:    ld a,e
        ld (RSLT+4),a

; ---------------- prueba 5: LDIR de DS a ES ----------------
        call seg_on
        ld hl,WIN+100h
        ld de,WIN+100h
        ld bc,256
        ldir
        call seg_off
        ld a,PES                ; la pagina 22 tiene que tener 0..255 en $A100
        call map5
        ld hl,WIN+100h
        ld b,0
        ld e,0
t5l:    ld a,(hl)
        cp l
        jr z,t5n
        ld e,1
t5n:    inc hl
        djnz t5l
        ld a,P0
        call map5
        ld a,e
        ld (RSLT+5),a

; ---------------- prueba 6: INC (HL) en DS ----------------
        call seg_on
        ld hl,WIN+2
        inc (hl)
        call seg_off
        ld e,0
        ld hl,WIN+2
        ld a,PDS
        call peekp
        cp 41h
        jr z,t6a
        set 0,e
t6a:    ld a,PES
        call peekp
        cp PES
        jr z,t6b
        set 1,e
t6b:    ld a,e
        ld (RSLT+6),a

; ---------------- prueba 7: SET 7,(IX+3) en DS ----------------
        ld ix,WIN
        call seg_on
        set 7,(ix+3)
        call seg_off
        ld e,0
        ld hl,WIN+3
        ld a,PDS
        call peekp
        cp 80h
        jr z,t7a
        set 0,e
t7a:    ld a,PES
        call peekp
        cp PES
        jr z,t7b
        set 1,e
t7b:    ld a,e
        ld (RSLT+7),a

; ---------------- prueba 8: LD (IX+4),n en ES ----------------
        ld ix,WIN
        call seg_on
        ld (ix+4),66h
        call seg_off
        ld e,0
        ld hl,WIN+4
        ld a,PES
        call peekp
        cp 66h
        jr z,t8a
        set 0,e
t8a:    ld a,PDS
        call peekp
        cp PDS
        jr z,t8b
        set 1,e
t8b:    ld a,e
        ld (RSLT+8),a

; ---------------- prueba 9: CS en el bloque 1 ----------------
; Antes de saltar, la misma suma por DS en el bloque 1: si no lee la
; pagina 24, no se salta (se ejecutaria la ROM de $2100: fallo 4).
        ld b,SREG_ES
        xor a
        call setreg
        ld a,(sav1)             ; desplazamiento = PCODE - pagina del bloque 1
        ld e,a
        ld a,PCODE
        sub e
        ld (off9),a
        ld b,SREG_DS
        call setreg
        ld b,SREG_MK
        ld a,1 shl CBLK
        call setreg
        call seg_on
        ld a,(2200h)            ; por DS: el byte de la pagina 24
        ld e,a
        call seg_off
        ld a,(rom22)
        cpl
        cp e
        jr z,t9go
        ld a,4
        ld (RSLT+9),a
        jr t9end
t9go:   ld b,SREG_DS
        xor a
        call setreg
        ld a,(off9)
        ld b,SREG_CS
        call setreg
        call seg_on
        call 2100h              ; en la pagina 24: LD A,($2200) / LD B,A / LD C,5Ah / RET
        push bc
        call seg_off
        pop bc
        ld e,0
        ld a,(rom22)            ; B: la lectura de datos va por DS (= 0: la pagina del bloque 1)
        cp b
        jr z,t9a
        set 0,e
t9a:    ld a,c                  ; C: el operando vino de la pagina 24
        cp 5Ah
        jr z,t9b
        set 1,e
t9b:    ld a,e
        ld (RSLT+9),a
t9end:

; ---------------- prueba 10: pila en la ventana ----------------
        ld b,SREG_CS
        xor a
        call setreg
        ld b,SREG_DS
        ld a,1
        call setreg
        ld b,SREG_ES
        ld a,2
        call setreg
        ld b,SREG_MK
        ld a,1 shl WBLK
        call setreg
        call seg_on             ; antes de mover SP (su RET ya iria por la pila nueva)
        ld (sp10),sp
        ld sp,WIN+800h          ; la pila dentro de la ventana
        ld bc,1234h
        push bc                 ; a la pagina base, no a ES
        xor a
        call tsub               ; CALL y RET por la pagina base
        pop de                  ; vuelve el 1234h de la base
        ld sp,(sp10)
        push af
        push de
        call seg_off
        pop de
        pop af
        ld e,0                  ; (D/E pisados abajo: guardar antes)
        ld hl,0
        cp 99h
        jr z,t10a
        set 0,l
t10a:   ld a,d                  ; DE tenia que ser 1234h; D se mira aqui
        cp 12h
        jr z,t10b
        set 1,l
t10b:   ld (tmp10),hl
        ld hl,WIN+7FEh          ; el PUSH quedo en la pagina base
        ld a,P0
        call peekp
        cp 34h
        jr z,t10c
        ld a,(tmp10)
        set 2,a
        ld (tmp10),a
t10c:   ld a,PES                ; ES no se ha tocado
        call peekp
        cp PES
        jr z,t10d
        ld a,(tmp10)
        set 3,a
        ld (tmp10),a
t10d:   ld a,(tmp10)
        ld (RSLT+10),a

; ---------------- prueba 11: la pila por SS ----------------
; Igual que la 10 con SS = 3 (pagina 23): PUSH, CALL y RET van a la 23.
        ld b,SREG_SS
        ld a,PSS-P0
        call setreg
        call seg_on
        ld (sp10),sp
        ld sp,WIN+800h
        ld bc,5678h
        push bc                 ; a la pagina de SS
        xor a
        call tsub               ; CALL y RET por SS
        pop de
        ld sp,(sp10)
        push af
        push de
        call seg_off
        pop de
        pop af
        ld hl,0
        cp 99h
        jr z,t11a
        set 0,l
t11a:   ld a,d
        cp 56h
        jr z,t11b
        set 1,l
t11b:   ld (tmp10),hl
        ld hl,WIN+7FEh
        ld a,PSS                ; el PUSH quedo en la pagina de SS
        call peekp
        cp 78h
        jr z,t11c
        ld a,(tmp10)
        set 2,a
        ld (tmp10),a
t11c:   ld a,P0                 ; la base conserva el 34h de la prueba 10
        call peekp
        cp 34h
        jr z,t11d
        ld a,(tmp10)
        set 3,a
        ld (tmp10),a
t11d:   ld a,(tmp10)
        ld (RSLT+11),a

; ---------------- fin ----------------
done:   call seg_off
        call seg_zero
        ld a,(sav5)
        call map5
        ld sp,(savesp)
        pop ix
        ld hl,RSLT+1             ; contar fallos
        ld b,NTEST
        ld c,0
cnt:    ld a,(hl)
        or a
        jr z,cnt1
        inc a                   ; FF = no ejecutada: no cuenta
        jr z,cnt1
        inc c
cnt1:   inc hl
        djnz cnt
        ld b,0
        pop af
        jp po,noei
        ei
noei:   ret

tsub:   ld a,99h
        ret

; -------------------------------------------------------------
; prepare: paginas 20/21/22 de la ventana rellenas con su numero
; ($A000-$A7FF); en la 21, $A100-$A1FF = 0..255, $A002 = 40h,
; $A003 = 0; en la 24, el codigo de la prueba 9 y $A200 = la
; negacion del byte que hay en $2200 en el bloque 1.
; Deja la ventana en la pagina base.
; -------------------------------------------------------------
prepare:
        ld a,P0
        call fillp
        ld a,PDS
        call fillp
        ld a,PES
        call fillp
        ld a,PSS
        call fillp
        ld a,PDS
        call map5
        ld hl,WIN+100h
        xor a
pr1:    ld (hl),a
        inc hl
        inc a
        jr nz,pr1
        ld a,40h
        ld (WIN+2),a
        xor a
        ld (WIN+3),a

        ld a,(2200h)            ; lo que hay en $2200 por el bloque 1
        ld (rom22),a
        ld a,PCODE
        call map5
        ld hl,code9
        ld de,WIN+100h          ; = $2100 en el bloque 1
        ld bc,code9e-code9
        ldir
        ld a,(rom22)
        cpl
        ld (WIN+200h),a         ; = $2200 en el bloque 1: otro valor

        ld a,P0
        jp map5

code9:  db 3Ah,00h,22h          ; LD A,($2200)
        db 47h                  ; LD B,A
        db 0Eh,5Ah              ; LD C,5Ah
        db 0C9h                 ; RET
code9e:

; fillp: A = pagina. La mapea en el bloque 5 y llena $A000-$A7FF con A
fillp:  push af
        call map5
        pop af
        ld hl,WIN
        ld de,WIN+1
        ld bc,7FFh
        ld (hl),a
        ldir
        ret

; peekp: A = pagina, HL = direccion en la ventana -> A = el byte.
; Deja la ventana en la pagina base. Pisa BC.
peekp:  call map5
        ld b,(hl)
        ld a,P0
        call map5
        ld a,b
        ret

; map5: A = pagina (0-63) en el bloque 5 (paginacion simple y completa)
map5:   push bc
        ld b,a
        and 1fh
        rlca
        rlca
        rlca
        or WBLK
        ld c,MAPP
        out (c),a
        pop bc
        ret

; setreg: B = $C0 + registro, A = valor
setreg: push bc
        ld c,0EFh
        out (c),a
        pop bc
        ret

; rdwr: B = $C0 + registro, A = valor. Lo escribe y lo vuelve a leer: Z si coincide
rdwr:   push de
        ld d,a
        call setreg
        push bc
        ld c,0EFh
        in a,(c)
        pop bc
        cp d
        pop de
        ret

; seg_on / seg_off: registro 12 de $3FEF (OUT $44 y el valor). Pisan A y BC
seg_on: ld a,1
        jr segw
seg_off:
        xor a
segw:   ld bc,DBG
        push af
        ld a,44h
        out (c),a
        pop af
        out (c),a
        ret

; seg_state: A = indice 21 de $3FEF (bit 0 = activos). Pisa BC
seg_state:
        ld bc,DBG
        ld a,25h
        out (c),a
        in a,(c)
        ret

; seg_zero: CS = DS = ES = SEGMASK = SS = 0
seg_zero:
        xor a
        ld b,SREG_SS
        call setreg
        ld b,SREG_CS
        call setreg
        ld b,SREG_DS
        call setreg
        ld b,SREG_ES
        call setreg
        ld b,SREG_MK
        jp setreg

savesp: dw 0
sp10:   dw 0
tmp10:  dw 0
sav5:   db 0
sav1:   db 0
rom22:  db 0
off9:   db 0
