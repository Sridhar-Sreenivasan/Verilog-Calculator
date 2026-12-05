module cal(
input clk, load_A, load_B, cal,reset,
input [7:0] data_in,
input [1:0] sel,
output reg [7:0] op_A, op_B,
output reg [15:0] Y
    );
    
    reg [15:0] alu_res;
    
    always @(*) begin 
    case(sel)
    2'b00 : alu_res = {8'b0, op_A} + {8'b0, op_B};
    2'b01 : alu_res = {8'b0, op_A} - {8'b0, op_B};
    2'b10 : alu_res = op_A * op_B;
    2'b11 : begin
        if(op_B!=0)
            alu_res = ({8'b0, op_A} << 8) / op_B;
        else
            alu_res = 16'b0;
            end
    default : alu_res = 16'b0;        
     endcase
    end
    
    always @(posedge clk) begin 
        if(reset) begin
        op_A <= 8'b0;
        op_B <= 8'b0;
        Y <= 16'b0;
    end
    else begin
        if(load_A)
            op_A <= data_in;
        if(load_B)
            op_B <= data_in;
        if(cal)
            Y <= alu_res;
        end 
    end
endmodule








