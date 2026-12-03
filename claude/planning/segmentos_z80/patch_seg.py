import sys, re
d = sys.argv[1]

def sub(text, old, new, count=1):
    n = text.count(old)
    assert n == count, (old[:60], n)
    return text.replace(old, new)

# ---------------- sim_int.v ----------------
p = d + '/sim_int.v'
t = open(p, encoding='latin-1').read()
nl0 = '\r\n' if '\r\n' in t else '\n'
t = t.replace('\r\n', '\n')
t = sub(t, "\toutput reg [4:0] scr_reg_bot = 5'd23,\t// ... y ultima (registro 11)\n",
        "\toutput reg [4:0] scr_reg_bot = 5'd23,\t// ... y ultima (registro 11)\n"
        "\toutput reg seg_en = 1'b0,\t\t\t// segmentacion activa (registro 12, indice 21)\n")
t = sub(t, "\t\t\tscr_reg_bot <= 5'd23;\n\t\t\tscr_cmd <= 3'd0;\n",
        "\t\t\tscr_reg_bot <= 5'd23;\n\t\t\tseg_en <= 1'b0;\n\t\t\tscr_cmd <= 3'd0;\n")
t = sub(t, "\t\t\t\t\t\t\t4'd3: scr_reg_bot <= data[4:0];\t\t// registro 11\n",
        "\t\t\t\t\t\t\t4'd3: scr_reg_bot <= data[4:0];\t\t// registro 11\n"
        "\t\t\t\t\t\t\t4'd4: seg_en <= data[0];\t\t\t// registro 12: segmentacion\n")
t = sub(t, "\t\t\tdefault: port_out = 8'h00;\n\t\tendcase",
        "\t\t\t5'd21: port_out = {7'd0, seg_en};\t\t// segmentacion activa\n"
        "\t\t\tdefault: port_out = 8'h00;\n\t\tendcase")
t += r'''

//////////////////////////////////////////////////////////////////////////////////
// seg_tracker -- clase de cada acceso a memoria para los segmentos CS/DS/ES
//
//  claude/planning/segmentos_z80.md. Como m1_tracker, sigue las M1 en iclock y
//  procesa cada una al acabar. Ademas cuenta los bytes de operando que vienen
//  detras del opcode (lecturas que no son M1: van por CS) y marca si los accesos
//  de datos de la instruccion son de pila (sin segmento) o de lectura-
//  modificacion-escritura (las escrituras van por DS en vez de ES).
//  Las M1 del video (NOP forzado) y las de un HALT cuentan como NOP (skip).
//////////////////////////////////////////////////////////////////////////////////
module seg_tracker(
	input wire iclock,
	input wire nreset,
	input wire nM1,
	input wire nMREQ,
	input wire nRFSH,
	input wire nRD,
	input wire nIORQ,
	input wire skip,				// tr_skip de SD81.v: M1 del video o de un HALT
	input wire [7:0] data,
	output wire opnd,				// la lectura en curso (no M1) es un operando: CS
	output reg stk = 1'b0,			// datos de la instruccion en curso: pila
	output reg rmw = 1'b0			// escrituras de la instruccion en curso: por DS
	);

	localparam [1:0] stNORMAL = 2'd0, stSECOND = 2'd1, stINDEX = 2'd2;
	reg [1:0] state = stNORMAL;
	reg ed = 1'b0;					// stSECOND: 1 = ED xx, 0 = CB xx
	reg m1_prev = 1'b0;
	reg rd_prev = 1'b0;
	reg [7:0] op = 8'd0;
	reg op_skip = 1'b0;
	reg [1:0] cnt = 2'd0;

	assign opnd = (cnt != 2'd0);

	wire m1_sample = ~nMREQ & ~nM1 & nRFSH;
	wire m1_end = m1_prev & ~m1_sample;
	wire rd_sample = ~nMREQ & nM1 & nRFSH & ~nRD;
	wire rd_end = rd_prev & ~rd_sample;
	wire intack = ~nM1 & ~nIORQ;

	// bytes de operando tras un opcode sin prefijo (o tras DD/FD)
	function [1:0] n_main(input [7:0] o);
		casez (o)
			8'b00??0001, 8'b001??010, 8'b11???010, 8'b11000011,
			8'b11???100, 8'b11001101:							n_main = 2'd2;
			8'b00???110, 8'b00010000, 8'b00011000, 8'b001??000,
			8'b11???110, 8'b11010011, 8'b11011011:			n_main = 2'd1;
			default:										n_main = 2'd0;
		endcase
	endfunction

	// formas con (HL) que con DD/FD llevan desplazamiento d
	function idx_d(input [7:0] o);
		idx_d = (o == 8'h34) | (o == 8'h35) | (o == 8'h36) |
		        ((o[7:6] == 2'b01) & ((o[2:0] == 3'b110) | (o[5:3] == 3'b110)) & (o != 8'h76)) |
		        ((o[7:6] == 2'b10) & (o[2:0] == 3'b110));
	endfunction

	always @(posedge iclock or negedge nreset) begin
		if (~nreset) begin
			state <= stNORMAL; ed <= 1'b0;
			m1_prev <= 1'b0; rd_prev <= 1'b0;
			op <= 8'd0; op_skip <= 1'b0;
			cnt <= 2'd0; stk <= 1'b0; rmw <= 1'b0;
		end else begin
			m1_prev <= m1_sample;
			rd_prev <= rd_sample;
			if (m1_sample) begin
				op <= data;
				op_skip <= skip;
			end
			if (intack) begin						// respuesta a INT: lo que sigue es la pila
				state <= stNORMAL;
				cnt <= 2'd0; stk <= 1'b1; rmw <= 1'b0;
			end else if (m1_end) begin
				if (op_skip) begin					// video o HALT: NOP
					state <= stNORMAL;
					cnt <= 2'd0; stk <= 1'b0; rmw <= 1'b0;
				end else case (state)
					stSECOND: begin
						state <= stNORMAL;
						if (ed) begin
							cnt <= ((op[7:6] == 2'b01) && (op[2:0] == 3'b011)) ? 2'd2 : 2'd0;	// LD (nn),rr / LD rr,(nn)
							stk <= (op[7:6] == 2'b01) && (op[2:0] == 3'b101);					// RETN / RETI
							rmw <= (op == 8'h67) || (op == 8'h6F);								// RRD / RLD
						end else begin
							cnt <= 2'd0; stk <= 1'b0; rmw <= 1'b1;								// CB: toda escritura es RMW
						end
					end
					default: begin							// stNORMAL o stINDEX
						if (op == 8'hED) begin
							state <= stSECOND; ed <= 1'b1;
						end else if (op == 8'hDD || op == 8'hFD) begin
							state <= stINDEX;
						end else if (op == 8'hCB) begin
							if (state == stINDEX) begin		// DD CB d op: d y op son lecturas normales
								state <= stNORMAL;
								cnt <= 2'd2; stk <= 1'b0; rmw <= 1'b1;
							end else begin
								state <= stSECOND; ed <= 1'b0;
							end
						end else begin
							cnt <= n_main(op) + {1'b0, (state == stINDEX) & idx_d(op)};
							stk <= (op[7:6] == 2'b11);		// RET, POP, PUSH, CALL, RST, EX (SP),HL (y los que no tocan memoria)
							rmw <= (op == 8'h34) || (op == 8'h35);
							state <= stNORMAL;
						end
					end
				endcase
			end else if (rd_end && cnt != 2'd0) begin
				cnt <= cnt - 2'd1;
			end
		end
	end

endmodule
'''
t = t.replace('\n', nl0)
open(p, 'w', encoding='latin-1', newline='').write(t)

# ---------------- SD81.v ----------------
p = d + '/SD81.v'
t = open(p, encoding='latin-1').read()
nl = '\r\n' if '\r\n' in t else '\n'
t = t.replace('\r\n', '\n')

t = sub(t, "\twire dbg_mon;\t\t\t\t// el monitor esta activo\n",
        "\twire dbg_mon;\t\t\t\t// el monitor esta activo\n"
        "\twire seg_en;\t\t\t\t// segmentacion activa (registro 12 de $3FEF)\n"
        "\twire seg_opnd, seg_stk, seg_rmw;\t// seg_tracker\n")

t = sub(t, "\t\t.dbg_mon(dbg_mon),\n",
        "\t\t.dbg_mon(dbg_mon),\n\t\t.seg_en(seg_en),\n")

t = sub(t, "\tsim_int sim_int_inst (\n",
        "\tseg_tracker seg_tracker_inst (\n"
        "\t\t.iclock(iclock), .nreset(nRESET),\n"
        "\t\t.nM1(nM1), .nMREQ(nMREQ), .nRFSH(nRFSH), .nRD(nRD), .nIORQ(nIORQ),\n"
        "\t\t.skip(tr_skip), .data(data),\n"
        "\t\t.opnd(seg_opnd), .stk(seg_stk), .rmw(seg_rmw)\n"
        "\t);\n\n"
        "\tsim_int sim_int_inst (\n")

t = sub(t, "\t\twire [7:0] mapper_data = block[{A10,A9,A8}];\n",
        "\t\twire [7:0] mapper_data = block[{A10,A9,A8}];\n"
        "\n"
        "\t\t// SEGMENTOS (claude/planning/segmentos_z80.md)\n"
        "\t\t// OUT (C),A con BC = $C0EF + 256*r: r = 0 CS, 1 DS, 2 ES, 3 SEGMASK\n"
        "\t\treg [5:0] seg_cs = 6'd0, seg_ds = 6'd0, seg_es = 6'd0;\n"
        "\t\treg [7:0] seg_mask = 8'd0;\n"
        "\t\twire seg_port = (Addr[7:0] == 8'hEF) && (Addr[15:10] == 6'b110000);\n"
        "\t\twire seg_port_wr = seg_port & ~nIOWR;\n"
        "\t\twire seg_port_rd = seg_port & ~nIORD;\n"
        "\t\talways @(negedge iclock or negedge nRESET) begin\n"
        "\t\t\tif (nRESET == 1'b0) begin\n"
        "\t\t\t\tseg_cs <= 6'd0; seg_ds <= 6'd0; seg_es <= 6'd0; seg_mask <= 8'd0;\n"
        "\t\t\tend else if (seg_port_wr) begin\n"
        "\t\t\t\tcase (Addr[9:8])\n"
        "\t\t\t\t\t2'd0: seg_cs <= data[5:0];\n"
        "\t\t\t\t\t2'd1: seg_ds <= data[5:0];\n"
        "\t\t\t\t\t2'd2: seg_es <= data[5:0];\n"
        "\t\t\t\t\t2'd3: seg_mask <= data;\n"
        "\t\t\t\tendcase\n"
        "\t\t\tend\n"
        "\t\tend\n"
        "\t\twire [7:0] seg_rd_data = (Addr[9:8] == 2'd0) ? {2'b00, seg_cs} :\n"
        "\t\t                         (Addr[9:8] == 2'd1) ? {2'b00, seg_ds} :\n"
        "\t\t                         (Addr[9:8] == 2'd2) ? {2'b00, seg_es} : seg_mask;\n"
        "\t\twire map_or_seg_rd = mapper_port_rd | seg_port_rd;\n"
        "\t\twire [7:0] map_or_seg_data = seg_port_rd ? seg_rd_data : mapper_data;\n")

t = sub(t, "\tassign sram_page =\n",
        "\t// Segmentos: la pagina del mapper mas el segmento de la clase del acceso\n"
        "\twire [2:0] cur_blk = {A15,A14,A13};\n"
        "\twire [5:0] blk_page = block[cur_blk];\n"
        "\twire seg_code = ~nM1 | seg_opnd;\t\t\t\t\t\t// opcode u operando: CS\n"
        "\twire seg_cs_ok = ~A15 | (EN_MC45 & (~A14 | mc45_ext67));\t// donde el ZX81 puede ejecutar\n"
        "\twire seg_on = seg_en & ~dbg_mon & nRFSH & seg_mask[cur_blk] & (seg_code ? seg_cs_ok : ~seg_stk);\n"
        "\twire [5:0] seg_off = seg_code ? seg_cs : ((nRD & ~seg_rmw) ? seg_es : seg_ds);\n"
        "\twire [5:0] seg_sum = blk_page + seg_off;\n"
        "\twire [5:0] seg_page = FULL_PAGING ? seg_sum : {1'b0, seg_sum[4:0]};\n"
        "\tassign sram_page =\n")
t = sub(t, "\t\tblock[{ A15,A14,A13}];\t\t\t\t\t\t\t\t\t\t\t\t// normal access\n",
        "\t\tseg_on ? seg_page :\t\t\t\t\t\t\t\t\t\t\t\t// segmentos\n"
        "\t\tblk_page;\t\t\t\t\t\t\t\t\t\t\t\t\t\t// normal access\n")

# lectura de los registros por el bus de datos
n1 = t.count("mapper_port_rd? mapper_data[")
assert n1 >= 8, n1
t = t.replace("mapper_port_rd? mapper_data[", "map_or_seg_rd? map_or_seg_data[")
t = sub(t, "!nOE_IL || mapper_port_rd || kbdint ||", "!nOE_IL || map_or_seg_rd || kbdint ||")

t = t.replace('\n', nl)
open(p, 'w', encoding='latin-1', newline='').write(t)
print('ok', n1)
