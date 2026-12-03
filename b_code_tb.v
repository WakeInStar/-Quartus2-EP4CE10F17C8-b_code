`timescale 1ns/1ps
module b_code_tb();
parameter CLK_NS = 8;  
parameter SUO_FANG = 1000;

localparam CLK_HZ = 125_000_000 / SUO_FANG;
localparam MS = 1_000_000 / SUO_FANG ;

reg sys_clk;
reg sys_rst_n;
reg ex_b_code;

wire [3:0] miao_gewei;
wire [2:0] miao_shiwei;
wire [3:0] fen_gewei;
wire [2:0] fen_shiwei;
wire [3:0] shi_gewei;
wire [1:0] shi_shiwei;
wire [3:0] day_gewei;
wire [3:0] day_shiwei;
wire [1:0] day_baiwei;
wire [3:0] year_gewei;
wire [3:0] year_shiwei;


b_code
#(
.CLK_HZ  (CLK_HZ)     
)
b_code_inst
(
.sys_clk(sys_clk),
.sys_rst_n(sys_rst_n),
.ex_b_code(ex_b_code),

.miao_gewei(miao_gewei),
.miao_shiwei(miao_shiwei),
.fen_gewei(fen_gewei),
.fen_shiwei(fen_shiwei),

.shi_gewei(shi_gewei),
.shi_shiwei(shi_shiwei),

.day_gewei(day_gewei),
.day_shiwei(day_shiwei),
.day_baiwei(day_baiwei),

.year_gewei(year_gewei),
.year_shiwei(year_shiwei)
);

wire frame_full = b_code_inst.frame_done;
wire p_o = b_code_inst.p_o;
wire bcd_o = b_code_inst.bcd_o;
wire [1:0]sel  =  b_code_inst.sel ;
wire sel_vld = b_code_inst.sel_vld;
wire [6:0]cnt = b_code_inst.cnt;
wire sync = b_code_inst.sync;
wire [1:0]last_sel = b_code_inst.last_sel;


initial sys_clk = 1'b0;
always #(CLK_NS/2) sys_clk = ~sys_clk;

task send_elem;
input [1:0]t ;

begin
	ex_b_code = 1'b1;
	case(t)
	2'd0: #(2*MS);
	2'd1: #(5*MS);
	default : #(8*MS);
	endcase
	ex_b_code = 1'b0;
	case(t)
	2'd0: #(8*MS);
	2'd1: #(5*MS);
	default : #(2*MS);	
	endcase
end
endtask

task send_frame;
input [99:0] f ;
integer i;
reg [1:0] t;
begin
	for (i=0;i<100;i=i+1)
	begin
		case(i)
		0,9,19,29,39,49,59,69,79,89,99: t = 2'd2 ;
		default : t=f[i]?2'd1:2'd0;
		endcase
		send_elem(t);
	end
end
endtask
	localparam [99:0] F1 = 100'b1000000000_1000000000_1000000000_1000000000_1001000110_1000000011_1001001001_1000100100_1000000001_1101001001;
	localparam [99:0] F2 = 100'b1000000000_1000000000_1000000000_1000000000_1001000110_1000000011_1011000110_1001000011_1010101001_1101010011;
initial
begin
	sys_rst_n = 1'b0;
	ex_b_code = 1'b0;

	#(CLK_NS*20);
	sys_rst_n = 1'b1;
	#(MS*20); 
	send_frame(F1);	
	send_frame(F2);
end





















































endmodule