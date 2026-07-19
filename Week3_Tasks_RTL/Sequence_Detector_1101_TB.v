`timescale 1ns/1ps
module Sequence_Detector_TB;
    reg clk;
    reg reset;
    reg fsm_in;
    wire fsm_out;
Sequence_Detector uut (clk, reset, fsm_in, fsm_out);

always #5 clk = ~clk;
initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, Sequence_Detector_TB);
  
        clk = 0;
        reset = 1;
        fsm_in = 0;

        #10; reset = 0;
// Input 11011101
        #10 fsm_in = 1;   
        #10 fsm_in = 1;  
        #10 fsm_in = 0;   
        #10 fsm_in = 1;   
        #10 fsm_in = 1;
        #10 fsm_in = 1;
        #10 fsm_in = 0;
        #10 fsm_in = 1;
        #20 $finish;
end
initial begin
        $monitor("Time=%0t | Reset=%b | Input=%b | Output=%b",
                  $time, reset, fsm_in, fsm_out);
    end
endmodule