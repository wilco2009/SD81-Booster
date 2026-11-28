#ifndef JOYCFG_H
#define JOYCFG_H

// Las teclas del joystick DB9 (LOAD *JOY, comando 21) y las del mando BLE (LOAD *PAD, ops 1 y 7 del comando 78) se guardan en
// /SYS/JOYPAD.CFG para que sigan despues de apagar. Texto, una linea por cosa, los codigos en hexadecimal (2 cifras cada uno):
//   JOY=3626343500                           los 5 caracteres ZX81 de LOAD *JOY: ARRIBA, ABAJO, IZQUIERDA, DERECHA, FUEGO (0 = ESPACIO)
//   PAD=FFFFFFFFFFFF0000000000000013000000   los 17 codigos del op 7: ARRIBA, ABAJO, IZQUIERDA, DERECHA, A, B, X, Y, LB, RB, LT, RT,
//                                            SELECT, START, L3, R3, HOME (ver PAD.h)
// Sin fichero, o con una linea que no se entiende, esa parte se queda como de fabrica (QAOP ESPACIO; el mando, como LOAD *JOY).
// El "mando como teclas" (op 2) no se guarda: los programas que leen el mando lo apagan mientras tanto.

void joycfg_load();   // en el arranque, detras del send_joycfg de fabrica
bool joycfg_save();   // tras cada cambio (comando 21, ops 1 y 7 del 78); false si no se ha podido escribir

#endif
