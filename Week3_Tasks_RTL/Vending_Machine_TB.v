`timescale 1ns/1ps

module vending_machine_tb;

    reg clk;
    reg reset;
    reg fsm_in;
    wire fsm_out;
    vending_machine uut(clk, reset, fsm_in, fsm_out );

    always #5 clk = ~clk;
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, vending_machine_tb);

        clk = 0;
        reset = 1;
        fsm_in = 0;

        #10; reset = 0;


        // Insert first 5 Rs coin
        #10 fsm_in = 1;
        // Insert second 5 Rs coin
        // Total = 10 rs, product should be dispensed
        #10 fsm_in = 1;
        // New transaction
        #10 fsm_in = 1;
        #10 fsm_in = 1;
        #20 $finish;
    end
    initial begin
        $monitor("Time=%0t | Reset=%b | Input=%b | Output=%b",
                 $time, reset, fsm_in, fsm_out);
    end
endmodule