`timescale 1ns/1ps
// =============================================================================
//  b_code 的最简“时分秒”核对 tb（分层验证的第 1 层：只验位表切片 + 输出门控）
//
//  思路：b_code 里所谓“时分秒计算”只有两件事——
//        ① 按下标从 bit_buf[99:0] 里切出 11 个 BCD 字段
//        ② p_o & bcd_o & frame_done 同时成立时，把字段锁进输出寄存器
//        所以不需要发任何码元脉冲：直接往 bit_buf 灌一帧、给一拍 frame_done，
//        看 11 个输出对不对就行。整个仿真不到 1us。
//
//  它验什么：  位表下标、字段位序（低位在前）、位宽、p_o/bcd_o 门控、输出寄存器
//  它不验什么：码元宽度判决（sel）、双 P 帧头对齐（sync）、跨帧进位、断码守时
//              —— 那些要回到 M1~M4 用真实脉冲去跑
//
//  跑法（ModelSim）：
//      vlib work
//      vlog ../../b_code/rtl/b_code.v tb_b_code_quick_bcd.v
//      vsim -c -do "run -all; quit -f" tb_b_code_quick_bcd
// =============================================================================
module tb_b_code_quick_bcd;

parameter CLK_NS    = 8;              // 8ns = 125MHz
parameter SUO_FANG  = 1000;           // 与主 tb 保持一致的缩放倍数

localparam CLK_HZ   = 125_000_000 / SUO_FANG;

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


localparam [99:0] FRAME = 100'b1000000000_1000000000_1000000000_1000000000_1001000110_1000000011_1011000110_1001000011_1010101001_1101010011;



b_code
#(
	.CLK_HZ (CLK_HZ)
)
b_code_inst
(
	.sys_clk     (sys_clk),
	.sys_rst_n   (sys_rst_n),
	.ex_b_code   (ex_b_code),

	.miao_gewei  (miao_gewei),
	.miao_shiwei (miao_shiwei),
	.fen_gewei   (fen_gewei),
	.fen_shiwei  (fen_shiwei),
	.shi_gewei   (shi_gewei),
	.shi_shiwei  (shi_shiwei),
	.day_gewei   (day_gewei),
	.day_shiwei  (day_shiwei),
	.day_baiwei  (day_baiwei),
	.year_gewei  (year_gewei),
	.year_shiwei (year_shiwei)
);

always #(CLK_NS/2) sys_clk = ~sys_clk;

initial
begin
	sys_clk   = 1'b0;
	sys_rst_n = 1'b0;
	ex_b_code = 1'b0;

	#(CLK_NS*20);
	sys_rst_n = 1'b1;
	@(posedge sys_clk);
	force b_code_inst.bit_buf    = FRAME;
	force b_code_inst.frame_done = 1'b1;

	@(posedge sys_clk);          
	@(posedge sys_clk);          

	release b_code_inst.frame_done;
	release b_code_inst.bit_buf;
	#1;

	$display("--------------------------------------------------");
	$display(" p_o=%b  bcd_o=%b   (都必须是 1，否则输出不会更新)",
	         b_code_inst.p_o, b_code_inst.bcd_o);
	$display(" 输出 : %0d%0d:%0d%0d:%0d%0d  day %0d%0d%0d  year 20%0d%0d",
	         shi_shiwei, shi_gewei, fen_shiwei, fen_gewei,
	         miao_shiwei, miao_gewei, day_baiwei, day_shiwei, day_gewei,
	         year_shiwei, year_gewei);
	$display(" 期望 : 23:59:59  day 366  year 2026");
	$display("--------------------------------------------------");

	$stop;                      
end

endmodule
