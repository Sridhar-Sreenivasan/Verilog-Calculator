module cal_fsm(
input clk, A, B, reset,
input start,
output reg load_A, load_B, cal,
output reg done
    );
    
    localparam ID = 0, LA = 1, LB = 2, Cal = 3, Done = 4;
    reg [2:0] state,ns;
    
    always @(posedge clk) begin
        if(reset)
            state <= ID;
        else
            state <= ns;
    end
    
    always @(*) begin 
    ns = state;
    case(state)
    ID : ns = start ? LA : ID;
    LA : ns = A ? LB : LA;
    LB : ns = B ? Cal : LB;
    Cal : ns = Done;
    Done : ns = start ? LA : ID;
    default : ns = ID;  
       endcase
    end
    
   always @(*) begin

        load_A = 0;
        load_B = 0;
        cal = 0;
        done = 0;

        case (state)
            LA : load_A = 1;
            LB : load_B = 1;
            Cal : cal = 1;
            Done : done = 1;
        endcase
    end    
    
endmodule
