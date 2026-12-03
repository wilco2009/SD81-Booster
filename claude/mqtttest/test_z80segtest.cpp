// Prueba de EXAMPLES/SEGTEST/segtest.bin en el PC: el Z80 de EightyOne ejecuta el programa de prueba de los segmentos
// CS/DS/ES con un modelo de la memoria paginada del SD81 (mapper $E7 en paginacion simple, 32 paginas de 8 KB) y de los
// segmentos (claude/planning/segmentos_z80.md): puertos $C0EF-$C4EF (SS incluido) y registro 12 / indice 21 de $3FEF.
// NO prueba la FPGA (eso es tb_seg.v y la placa): comprueba que el programa da 0 fallos con el comportamiento correcto
// y que DETECTA los fallos cuando el modelo se estropea a proposito (variantes).
//
//   ./build_segtest.sh        (necesita g++/gcc, pasmo y el nucleo Z80 de EightyOne)
#include <cstdio>
#include <cstdint>
#include <cstring>
#include <cstdlib>
#include <string>
#include <map>
extern "C" {
#include "z80.h"
int tstates = 0;
int StackChange = 0, StepOutRequested = 0, RetExecuted = 0;
int z80_fetch_is_m1 = 0;
void z80_m1_backtrack(void) {}
void debug(int) {}
}

enum Variant { V_OK, V_OLDFPGA, V_NOSEG, V_STACKSEG, V_OPDS, V_RMWES, V_NOSS };
static Variant variant = V_OK;
static uint8_t ram[32][8192];                 // paginacion simple: 32 paginas
static uint8_t block_pg[8];
static uint8_t seg_cs, seg_ds, seg_es, seg_ss, seg_mask, seg_en;
static int dbg_wexp = 0, dbg_ridx = 0;
// clase de la instruccion en curso (como seg_tracker)
static int st_idx = 0, st_cb = 0, st_ed = 0, cls_stk = 0, cls_rmw = 0;

enum Cls { C_CODE, C_RD, C_WR };
static uint8_t& at(int a, Cls c) {
  a &= 0xFFFF;
  int b = a >> 13, page = block_pg[b];
  bool on = seg_en && variant != V_NOSEG && ((seg_mask >> b) & 1);
  if (on) {
    bool stk = cls_stk && c != C_CODE && variant != V_STACKSEG;
    bool code_ok = !(a & 0x8000);              // sin MC45: CS solo por debajo de $8000
    int off = -1;
    if (c == C_CODE) { if (code_ok) off = seg_cs; }
    else if (stk) { off = variant == V_NOSS ? 0 : seg_ss; }
    else {
      if (c == C_RD) off = seg_ds;
      else off = (cls_rmw && variant != V_RMWES) ? seg_ds : seg_es;
    }
    if (off >= 0) page = (page + off) & 31;
  }
  return ram[page][a & 0x1FFF];
}

static void decode(uint8_t b) {               // M1: opcode o prefijo
  if (b == 0xDD || b == 0xFD) { st_idx = 1; st_ed = st_cb = 0; return; }
  if (st_cb) { cls_stk = 0; cls_rmw = 1; st_cb = st_idx = 0; return; }
  if (st_ed) { cls_stk = (b & 0xC7) == 0x45; cls_rmw = (b == 0x67 || b == 0x6F); st_ed = st_idx = 0; return; }
  if (b == 0xED) { st_ed = 1; st_idx = 0; return; }
  if (b == 0xCB) {
    if (st_idx) { cls_stk = 0; cls_rmw = 1; st_idx = 0; return; }   // DD CB d op: d y op no son M1
    st_cb = 1; return;
  }
  cls_stk = (b >> 6) == 3; cls_rmw = (b == 0x34 || b == 0x35); st_idx = 0;
}

extern "C" {
int  z80_contend_wrapper(int, int, int) { return 0; }
int  z80_contend_io_wrapper(int, int, int) { return 0; }
BYTE z80_readbyte_wrapper(int a) { return at(a, C_RD); }
BYTE z80_readoperandbyte_wrapper(int a) { return at(a, variant == V_OPDS ? C_RD : C_CODE); }
BYTE z80_opcode_fetch_wrapper(int a) {
  bool m1 = z80_fetch_is_m1; z80_fetch_is_m1 = 0;
  uint8_t b = at(a, (m1 || variant != V_OPDS) ? C_CODE : C_RD);
  if (m1) decode(b);
  return b;
}
void z80_writebyte_wrapper(int a, int d) {
  if ((a & 0xFFFF) < 0x2000) return;           // bloque 0: ROM
  at(a, C_WR) = (uint8_t)d;
}
void z80_writeport_wrapper(int port, int d, int*) {
  int lo = port & 0xFF, hi = (port >> 8) & 0xFF;
  if (lo == 0xE7) { block_pg[d & 7] = (uint8_t)((d >> 3) & 31); return; }
  if (lo == 0xEF && (hi & 0xF8) == 0xC0 && (hi & 7) <= 4 && variant == V_OLDFPGA) return;
  if ((port & 0xFFFF) == 0x3FEF && variant == V_OLDFPGA) return;
  if (lo == 0xEF && (hi & 0xF8) == 0xC0 && (hi & 7) <= 4) {
    switch (hi & 7) { case 0: seg_cs = d & 63; break; case 1: seg_ds = d & 63; break; case 2: seg_es = d & 63; break; case 3: seg_mask = (uint8_t)d; break; default: seg_ss = d & 63; }
    return;
  }
  if ((port & 0xFFFF) == 0x3FEF) {
    if (dbg_wexp) { if (dbg_wexp == 12) seg_en = d & 1; dbg_wexp = 0; return; }
    if ((d & 0xE0) == 0x40) { dbg_wexp = 8 + (d & 15); return; }
    if ((d & 0xF0) == 0x20) { dbg_ridx = 16 + (d & 15); return; }
    if ((d & 0xF0) == 0x00) { dbg_ridx = d & 15; return; }
  }
}
BYTE z80_readport_wrapper(int port, int*) {
  int lo = port & 0xFF, hi = (port >> 8) & 0xFF;
  if (lo == 0xE7) return block_pg[hi & 7];
  if (lo == 0xEF && (hi & 0xF8) == 0xC0 && (hi & 7) <= 4) {
    if (variant == V_OLDFPGA) return 0xFF;
    switch (hi & 7) { case 0: return seg_cs; case 1: return seg_ds; case 2: return seg_es; case 3: return seg_mask; default: return seg_ss; }
  }
  if ((port & 0xFFFF) == 0x3FEF) return dbg_ridx == 21 ? seg_en : 0;
  return 0xFF;
}
}

static std::map<std::string, uint16_t> syms;
static void load_syms(const char* fn) {
  FILE* f = fopen(fn, "r"); if (!f) return;
  char name[128], eq[16], val[32];
  while (fscanf(f, "%127s %15s %31s", name, eq, val) == 3) {
    if (strcmp(eq, "EQU")) continue;
    std::string v = val; if (!v.empty() && (v.back() == 'H' || v.back() == 'h')) v.pop_back();
    syms[name] = (uint16_t)strtoul(v.c_str(), nullptr, 16);
  }
  fclose(f);
}

// Ejecuta el programa con una variante del modelo. Devuelve el numero de fallos que da USR (-1 si no vuelve).
static int run(const char* bin, Variant v, uint8_t res[12]) {
  variant = v;
  for (int p = 0; p < 32; p++) for (int i = 0; i < 8192; i++) ram[p][i] = (uint8_t)(i * 31 + p * 7 + 3);
  for (int b = 0; b < 8; b++) block_pg[b] = (uint8_t)b;
  seg_cs = seg_ds = seg_es = seg_ss = seg_mask = seg_en = 0; dbg_wexp = dbg_ridx = 0;
  st_idx = st_cb = st_ed = cls_stk = cls_rmw = 0;
  FILE* f = fopen(bin, "rb"); if (!f) { printf("no encuentro %s\n", bin); exit(2); }
  uint8_t buf[0x4000]; size_t sz = fread(buf, 1, sizeof buf, f); fclose(f);
  for (size_t i = 0; i < sz; i++) at(30000 + (int)i, C_WR) = buf[i];
  ram[0][0x100] = 0x76;                                   // trampa: HALT en $0100
  z80_init(); z80_reset();
  z80.sp.w = 0x7FF0; at(0x7FF0, C_WR) = 0x00; at(0x7FF1, C_WR) = 0x01;
  z80.pc.w = 30000; z80.halted = 0; z80.iff1 = z80.iff2 = 1;
  long n = 0;
  while (z80.pc.w != 0x0100 && n < 2000000) { z80_do_opcode(); n++; }
  uint16_t r = syms.at("RSLT");
  for (int i = 1; i <= 11; i++) res[i] = at(r + i, C_RD);
  if (z80.pc.w != 0x0100) return -1;
  return (int)z80.bc.w;
}

int main(int argc, char** argv) {
  const char* bin = argc > 1 ? argv[1] : "segtest.bin";
  load_syms(argc > 2 ? argv[2] : "segtest.sym");
  int errors = 0;
  struct { Variant v; const char* name; int must_fail; } vs[] = {
    {V_OK, "modelo correcto", 0},
    {V_OLDFPGA, "FPGA sin segmentos (puertos sin responder)", 1},
    {V_NOSEG, "registros presentes pero sin efecto", 3},
    {V_STACKSEG, "pila segmentada", 10},
    {V_OPDS, "operandos por DS en vez de CS", 9},
    {V_RMWES, "lectura-modificacion-escritura escribe en ES", 6},
    {V_NOSS, "la pila sin SS (FPGA de antes de SS)", 11},
  };
  for (auto& t : vs) {
    uint8_t res[12] = {0};
    int f = run(bin, t.v, res);
    printf("%-46s USR=%3d  pruebas:", t.name, f);
    for (int i = 1; i <= 11; i++) printf(" %02X", res[i]);
    bool ok;
    if (t.must_fail == 0) ok = (f == 0);
    else ok = (f != 0) && (f == -1 || res[t.must_fail] != 0);
    if (t.v == V_STACKSEG) ok = (f == -1) || res[10] != 0;
    if (t.v == V_OLDFPGA) { ok = (f == 1) && res[1] != 0; for (int i = 2; i <= 11; i++) if (res[i] != 0xFF) ok = false; }
    if (t.v == V_NOSEG) ok = ok && f != -1;               // no se cuelga: la prueba 9 no salta
    printf("  -> %s\n", ok ? "ok" : "ERROR");
    if (!ok) errors++;
  }
  printf(errors ? "FALLOS: %d\n" : "TODO OK\n", errors);
  return errors ? 1 : 0;
}
