module b_code
#(
parameter CLK_HZ = 125_000_000     
)
(
input wire sys_clk,
input wire sys_rst_n,
input wire ex_b_code,

output reg [3:0] miao_gewei,
output reg [2:0] miao_shiwei,
output reg [3:0] fen_gewei,
output reg [2:0] fen_shiwei,

output reg [3:0] shi_gewei,
output reg [1:0] shi_shiwei,

output reg [3:0] day_gewei,
output reg [3:0] day_shiwei,
output reg [1:0] day_baiwei,

output reg [3:0] year_gewei,
output reg [3:0] year_shiwei
);

reg b_r1,b_r2,b_r3;

always@(posedge sys_clk or negedge sys_rst_n)//亚稳态+边缘
	if(!sys_rst_n)
	begin
	b_r1 <= 1'b0;
	b_r2 <= 1'b0;
	b_r3 <= 1'b0;
	end
	else
	begin
	b_r1 <= ex_b_code;
	b_r2 <= b_r1 ;
	b_r3 <= b_r2;
	end

wire rise = b_r2 & ~b_r3;
wire fall = ~b_r2 & b_r3;

reg [31:0] cnt_long;
always@(posedge sys_clk or negedge sys_rst_n)
	if(!sys_rst_n)
	cnt_long <= 32'd0;
	else if(rise)
	cnt_long <= 32'b0;
	else if (b_r2)
	cnt_long <= cnt_long +1'd1;
	else
	cnt_long <= cnt_long;
	
//判断2.5.8ms
localparam [31:0] TH_MIN = CLK_HZ/2000;
localparam [31:0] TH35 = CLK_HZ  * 7 /2000;
localparam [31:0] TH65 = CLK_HZ  * 13/2000;


//0 1 P  2'd0,2'd1,2'd2

reg [1:0] sel ;
				
reg sel_vld;


always@(posedge sys_clk or negedge sys_rst_n)	
	if(!sys_rst_n)
	begin
	sel_vld <= 1'd0;
	sel <= 2'd0;
	end
	else
	begin
	sel_vld <= 1'd0;
	if((fall)&&(cnt_long > TH_MIN))
	begin 
	if(cnt_long < TH35)
	sel <= 2'd0;
	else if (cnt_long < TH65)
	sel <= 2'd1;
	else
	begin
	sel <= 2'd2;	
	end
	sel_vld <= 1'd1;
	end

end	
reg [6:0] cnt;
reg sync;
reg [1:0]last_sel;



always@(posedge sys_clk or negedge sys_rst_n)	
	if(!sys_rst_n)
	cnt <= 7'd0;
	else if(sync)
	cnt <= 7'd1;
	else if(sel_vld)
	begin
	if(cnt == 7'd99)
	cnt <= 7'd0;
	else
	cnt <= cnt + 1'b1;
	end
	
always@(posedge sys_clk or negedge sys_rst_n)	//last_sel和sel判断双p
	if(!sys_rst_n)
	begin
	last_sel <= 2'd0;
	sync <= 1'b0;
	end
	else
	begin
	sync <= 1'b0;
	if(sel_vld)
	begin
	last_sel <= sel;
		if ((sel == 2'd2)&&(last_sel == 2'd2))
		
		sync <= 1'b1;
	end	
	end	
reg [99:0] bit_buf;
reg frame_done;

always@(posedge sys_clk or negedge sys_rst_n)	
	if(!sys_rst_n)
	begin
	bit_buf <= 100'd0;
	frame_done <= 1'b0;
	end
	else
	begin
	frame_done <= 1'b0;
	if(sel_vld)
	begin
	bit_buf [cnt] <= (sel != 2'd0);
	if(cnt == 7'd99)
	frame_done <= 1'b1;
	end
	end





wire [3:0]sec_u = {bit_buf[4],bit_buf[3],bit_buf[2],bit_buf[1]};//
wire [2:0]sec_t = {bit_buf[8],bit_buf[7],bit_buf[6]};
wire [3:0]min_u = {bit_buf[13],bit_buf[12],bit_buf[11],bit_buf[10]};
wire [2:0]min_t = {bit_buf[17],bit_buf[16],bit_buf[15]};			

wire [3:0]hour_u = {bit_buf[23],bit_buf[22],bit_buf[21],bit_buf[20]};
wire [1:0]hour_t = {bit_buf[26],bit_buf[25]};
 
wire [3:0]day_u = {bit_buf[33],bit_buf[32],bit_buf[31],bit_buf[30]};
wire [3:0]day_t = {bit_buf[38],bit_buf[37],bit_buf[36],bit_buf[35]};
wire [1:0]day_h = {bit_buf[41],bit_buf[40]};
 
wire [3:0]year_u = {bit_buf[53],bit_buf[52],bit_buf[51],bit_buf[50]};
wire [3:0]year_t= {bit_buf[58],bit_buf[57],bit_buf[56],bit_buf[55]};

	
wire p_o = bit_buf[0] & bit_buf[9] & bit_buf[19] 
& bit_buf[29] & bit_buf[39] & bit_buf[49] 
& bit_buf[59] & bit_buf[69] & bit_buf[79] 
& bit_buf[89]& bit_buf[99];

wire bcd_o = (sec_u < 4'd10)&&(sec_t < 3'd6)
&&(min_u < 4'd10)&&(min_t < 3'd6)
&&(hour_u < 4'd10)&&(hour_t < 2'd3)
&&(day_u < 4'd10)&&(day_t < 4'd10)&&(day_h < 3'd4)
&&(year_u < 4'd10)&&(year_t < 4'd10);

always@(posedge sys_clk or negedge sys_rst_n)	
	if(!sys_rst_n)
	begin                 
	miao_gewei      <= 4'd0 ;      
    miao_shiwei     <= 3'd0 ;   
    fen_gewei       <= 4'd0 ;    
    fen_shiwei      <= 3'd0 ;                           
    shi_gewei       <= 4'd0 ;             
    shi_shiwei      <= 2'd0 ;                              
    day_gewei       <= 4'd0 ;                   
    day_shiwei      <= 4'd0 ;                   
    day_baiwei      <= 2'd0 ;                   
    year_gewei      <= 4'd0 ;
    year_shiwei     <= 4'd0 ;
	end
	else if (frame_done && p_o && bcd_o)
	begin
	miao_gewei      <= sec_u;
	miao_shiwei     <= sec_t;
	fen_gewei       <= min_u;
	fen_shiwei      <= min_t;
	shi_gewei       <= hour_u;
	shi_shiwei      <= hour_t;
	day_gewei       <= day_u;
	day_shiwei      <= day_t;
	day_baiwei      <= day_h;
	year_gewei      <= year_u;
	year_shiwei     <= year_t;
	end
	
endmodule
	
	
	
	
	
	
	
	
	
	
	
	
	