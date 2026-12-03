`timescale 1ns/1ps
module tb_b_code();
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




wire	[1:0]	data[0:99];
assign data[0] = 2'b11;
assign data[1] = 2'b01;
assign data[2] = 2'b01;
assign data[3] = 2'b10;
assign data[4] = 2'b01;
assign data[5] = 2'b01;
assign data[6] = 2'b10;
assign data[7] = 2'b01;
assign data[8] = 2'b10;
assign data[9] = 2'b11;
assign data[10] = 2'b10;
assign data[11] = 2'b01;
assign data[12] = 2'b01;
assign data[13] = 2'b01;
assign data[14] = 2'b01;
assign data[15] = 2'b01;
assign data[16] = 2'b01;
assign data[17] = 2'b01;
assign data[18] = 2'b01;
assign data[19] = 2'b11;
assign data[20] = 2'b01;
assign data[21] = 2'b01;
assign data[22] = 2'b10;
assign data[23] = 2'b01;
assign data[24] = 2'b01;
assign data[25] = 2'b10;
assign data[26] = 2'b01;
assign data[27] = 2'b01;
assign data[28] = 2'b01;
assign data[29] = 2'b11;
assign data[30] = 2'b10;
assign data[31] = 2'b01;
assign data[32] = 2'b01;
assign data[33] = 2'b10;
assign data[34] = 2'b01;
assign data[35] = 2'b01;
assign data[36] = 2'b10;
assign data[37] = 2'b01;
assign data[38] = 2'b01;
assign data[39] = 2'b11;
assign data[40] = 2'b10;
assign data[41] = 2'b10;
assign data[42] = 2'b01;
assign data[43] = 2'b01;
assign data[44] = 2'b01;
assign data[45] = 2'b01;
assign data[46] = 2'b01;
assign data[47] = 2'b01;
assign data[48] = 2'b01;
assign data[49] = 2'b11;
assign data[50] = 2'b01;
assign data[51] = 2'b10;
assign data[52] = 2'b10;
assign data[53] = 2'b01;
assign data[54] = 2'b01;
assign data[55] = 2'b01;
assign data[56] = 2'b10;
assign data[57] = 2'b01;
assign data[58] = 2'b01;
assign data[59] = 2'b11;
assign data[60] = 2'b01;
assign data[61] = 2'b01;
assign data[62] = 2'b01;
assign data[63] = 2'b01;
assign data[64] = 2'b01;
assign data[65] = 2'b01;
assign data[66] = 2'b01;
assign data[67] = 2'b01;
assign data[68] = 2'b01;
assign data[69] = 2'b11;
assign data[70] = 2'b01;
assign data[71] = 2'b01;
assign data[72] = 2'b01;
assign data[73] = 2'b01;
assign data[74] = 2'b01;
assign data[75] = 2'b01;
assign data[76] = 2'b01;
assign data[77] = 2'b01;
assign data[78] = 2'b01;
assign data[79] = 2'b11;
assign data[80] = 2'b01;
assign data[81] = 2'b01;
assign data[82] = 2'b01;
assign data[83] = 2'b01;
assign data[84] = 2'b01;
assign data[85] = 2'b01;
assign data[86] = 2'b01;
assign data[87] = 2'b01;
assign data[88] = 2'b01;
assign data[89] = 2'b11;
assign data[90] = 2'b01;
assign data[91] = 2'b01;
assign data[92] = 2'b01;
assign data[93] = 2'b01;
assign data[94] = 2'b01;
assign data[95] = 2'b01;
assign data[96] = 2'b01;
assign data[97] = 2'b01;
assign data[98] = 2'b01;
assign data[99] = 2'b11;




initial sys_clk = 1'b0;
always #(CLK_NS/2) sys_clk = ~sys_clk;





//data =  "P"
integer cnt;
integer ms_zhi;
initial
	begin
	sys_rst_n = 1'b0;
	ex_b_code = 1'b0;
	#(CLK_NS*20);                
	sys_rst_n = 1'b1;
	#(MS*20);
		for (cnt = 0; cnt < 100; cnt = cnt + 1)
		begin
		ms_zhi = (data[cnt] == 2'b11) ? 8 :
			     (data[cnt] == 2'b10) ? 5 : 2;

			ex_b_code = 1'b1;
			#(ms_zhi *MS);             

			ex_b_code = 1'b0;
			#((10 - ms_zhi) * MS); 
		end
		#(CLK_NS*50);
	end
endmodule