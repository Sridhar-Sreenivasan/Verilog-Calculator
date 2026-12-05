module cal_top(

input clk, reset, A, B, start,
input [7:0] data_in, 
input [1:0] sel, 
output [15:0] Y,
output done
    );
    
    wire load_A, load_B, cal;
    
    cal_fsm controller (.clk(clk), .reset(reset), .A(A), .B(B), .start(start), .load_A(load_A), .load_B(load_B), .cal(cal), .done(done));  
    
    cal datapath (.clk(clk), .reset(reset), .load_A(load_A), .load_B(load_B), .cal(cal), .sel(sel), .data_in(data_in), .Y(Y));  
endmodule
