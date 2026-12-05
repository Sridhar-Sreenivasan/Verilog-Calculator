`timescale 1ns / 1ps
module cal_top_tb;


    // Testbench inputs
    reg clk;
    reg reset;
    reg start;
    reg A, B;
    reg [7:0] data_in;
    reg [1:0] sel;

    // Testbench outputs
    wire [15:0] Y;
    wire done;

    // Instantiate the complete calculator
    cal datapath (.clk(clk), .reset(reset), .load_A(load_A), .load_B(load_B), .cal(cal), .sel(sel), .data_in(data_in), .op_A(op_A), .op_B(op_B), .Y(Y));

    initial begin
        #10000;
        $display("ERROR: Simulation timeout!");
        $finish;
    end

    // 1. Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // 2. Reset and initial values
    initial begin
        reset = 1;
        start = 0;
        A = 0;
        B = 0;
        data_in = 0;
        sel = 0;

        repeat(2) @(posedge clk);
        @(negedge clk);
        reset = 0;
    end

    // 3. Task to perform one calculation
    task calculate;
        input [7:0] operand_A;
        input [7:0] operand_B;
        input [1:0] operation;
        input [15:0] expected;

        begin
            // Select operation
            sel = operation;

            // Start calculator
            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            // Load operand A
            data_in = operand_A;
            A = 1;

            @(negedge clk);
            A = 0;

            // Load operand B
            data_in = operand_B;
            B = 1;

            @(negedge clk);
            B = 0;

            // Wait for calculation to finish
            wait(done == 1);

            // Check result
            if(Y == expected) begin
                if(operation == 2'b11)
                    $display("PASS: A=%d B=%d sel=%b Y=%f",
                            operand_A, operand_B, operation, Y/256.0);
                else
                    $display("PASS: A=%d B=%d sel=%b Y=%d",
                            operand_A, operand_B, operation, Y);
            end
            else begin
                $display("FAIL: Expected=%d, Actual=%d",
                        expected, Y);
            end

            // Allow FSM to return to IDLE
            @(negedge clk);
            start = 0;
            wait(done == 0);
        end
    endtask

    // 4. Test cases
    initial begin
        wait(reset == 0);
      calculate(12, 5, 2'b00, 17);  //Add
      calculate(20, 8, 2'b01, 12);  //SUB
      calculate(10, 6, 2'b10, 60);  // MUltiply
      calculate(7, 2, 2'b11, 896);  // Division: (7 * 256) / 2 = 896.                  Actual result = 896 / 256 = 3.5.
                                    // Q8.8 fixed-point representation is used to preserve 8 fractional bits.

        $display("All tests completed.");
        $finish;
    end


endmodule
