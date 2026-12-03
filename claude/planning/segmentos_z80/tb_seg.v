`timescale 1ns / 1ps
// Banco de pruebas de seg_tracker: ciclos de bus del Z80 a 3,25 MHz
module tb_seg;
	reg clk = 1'b1;					// reloj del Z80
	always #154 clk = ~clk;
	wire #40 iclock = ~clk;			// nCLOCK con retraso: su subida es la bajada del reloj del Z80
	reg nM1 = 1, nMREQ = 1, nRD = 1, nWR = 1, nRFSH = 1, nIORQ = 1;
	reg [7:0] data = 8'h00;
	reg nreset = 0;
	wire opnd, stk, rmw;
	integer errors = 0;

	seg_tracker dut(.iclock(iclock), .nreset(nreset), .nM1(nM1), .nMREQ(nMREQ), .nRFSH(nRFSH),
		.nRD(nRD), .nIORQ(nIORQ), .skip(1'b0), .data(data), .opnd(opnd), .stk(stk), .rmw(rmw));

	// clase vista en T2 de cada ciclo: C = codigo (operando), D = DS, E = ES, P = pila
	function [7:0] cls(input wr);
		if (opnd & ~wr) cls = "C";
		else if (stk) cls = "P";
		else if (wr & ~rmw) cls = "E";
		else cls = "D";
	endfunction

	task m1(input [7:0] op);
		begin
			@(posedge clk) nM1 = 0;
			@(negedge clk) begin nMREQ = 0; nRD = 0; end
			@(posedge clk); #60 data = op;
			@(posedge clk) begin nM1 = 1; nMREQ = 1; nRD = 1; nRFSH = 0; data = 8'hzz; end
			@(negedge clk) nMREQ = 0;
			@(posedge clk);
			@(negedge clk) nMREQ = 1;
			@(posedge clk) nRFSH = 1;
		end
	endtask

	task mem(input wr, input [7:0] expect);
		reg [7:0] c;
		begin
			@(negedge clk) begin nMREQ = 0; if (!wr) nRD = 0; end
			@(posedge clk); c = cls(wr);
			if (c != expect) begin
				errors = errors + 1;
				$display("%t ERROR: %s esperaba %s, sale %s (opnd=%b stk=%b rmw=%b)", $time, wr ? "escritura" : "lectura", expect, c, opnd, stk, rmw);
			end
			@(negedge clk) if (wr) nWR = 0;
			@(posedge clk);
			@(negedge clk) begin nMREQ = 1; nRD = 1; nWR = 1; end
		end
	endtask

	initial begin
		#500 nreset = 1;
		// LD A,(nn): 2 operandos, lectura de datos
		m1(8'h3A); mem(0,"C"); mem(0,"C"); mem(0,"D");
		// CALL nn: 2 operandos, 2 escrituras de pila
		m1(8'hCD); mem(0,"C"); mem(0,"C"); mem(1,"P"); mem(1,"P");
		// RET
		m1(8'hC9); mem(0,"P"); mem(0,"P");
		// LD (IX+d),n
		m1(8'hDD); m1(8'h36); mem(0,"C"); mem(0,"C"); mem(1,"E");
		// RLC (IX+d): DD CB d 06
		m1(8'hDD); m1(8'hCB); mem(0,"C"); mem(0,"C"); mem(0,"D"); mem(1,"D");
		// INC (HL)
		m1(8'h34); mem(0,"D"); mem(1,"D");
		// LD (HL),A
		m1(8'h77); mem(1,"E");
		// LDIR (una vuelta)
		m1(8'hED); m1(8'hB0); mem(0,"D"); mem(1,"E");
		// LD (nn),BC
		m1(8'hED); m1(8'h43); mem(0,"C"); mem(0,"C"); mem(1,"E"); mem(1,"E");
		// SET 3,(HL)
		m1(8'hCB); m1(8'hDE); mem(0,"D"); mem(1,"D");
		// RLD
		m1(8'hED); m1(8'h6F); mem(0,"D"); mem(1,"D");
		// LD A,(IX+d)
		m1(8'hFD); m1(8'h7E); mem(0,"C"); mem(0,"D");
		// LD HL,(nn) con DD: LD IX,(nn)
		m1(8'hDD); m1(8'h2A); mem(0,"C"); mem(0,"C"); mem(0,"D"); mem(0,"D");
		// PUSH IX
		m1(8'hDD); m1(8'hE5); mem(1,"P"); mem(1,"P");
		// EX (SP),HL
		m1(8'hE3); mem(0,"P"); mem(0,"P"); mem(1,"P"); mem(1,"P");
		// RETI
		m1(8'hED); m1(8'h4D); mem(0,"P"); mem(0,"P");
		// JR e y luego LD (DE),A
		m1(8'h18); mem(0,"C"); m1(8'h12); mem(1,"E");
		// prefijos repetidos: DD FD 21 nn (LD IY,nn)
		m1(8'hDD); m1(8'hFD); m1(8'h21); mem(0,"C"); mem(0,"C");
		$display("FIN: %0d errores", errors);
		$finish;
	end
endmodule
