`timescale 1ns/1ps
module traffic_light_fsm_tb;

reg clk, reset;
wire [1:0] out;

  traffic_light_fsm uut (clk, reset, out);

always #5 clk = ~clk;

initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, traffic_light_fsm_tb);
    clk = 0;
    reset = 1;
    #10 reset = 0;
    #20 $finish;
end
initial begin
    $monitor("Time=%0t Reset=%b Output=%d", $time, reset, out);
end
endmodule