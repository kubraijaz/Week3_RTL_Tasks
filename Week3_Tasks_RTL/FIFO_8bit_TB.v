`timescale 1ns/1ps
module fifo_tb;
    reg clk;
    reg rst;
    reg wr;
    reg rd;
    reg [7:0] data_in;
    wire [7:0] data_out;
    wire full;
    wire empty;

  fifo_8Bit uut(clk, rst, wr, rd, data_in, data_out, full, empty );

  always #5 clk = ~clk;
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, fifo_tb);

        clk = 0;
        rst = 1;
        wr = 0;
        rd = 0;
        data_in = 8'b0;
        // Reset
        #10 rst = 0;
    
        // Write data into FIFO
        #10 wr = 1;
        data_in = 8'h11;
        #10 data_in = 8'h22;
        #10 data_in = 8'h33;
        #10 data_in = 8'h44;
        // Stop writing
        #10 wr = 0;

        // Read data from FIFO
        #20 rd = 1;
        #10;
        #10;
        #10;
        #10;
        // Stop reading
        rd = 0;

        // Write more data
        #20 wr = 1;
        data_in = 8'h55;
        #10 data_in = 8'h66;
        #10 wr = 0;
    
        #50 $finish;
    end
 
 initial begin
  $monitor("Time=%0t | rst=%b wr=%b rd=%b data_in=%h data_out=%h full=%b empty=%b count=%d",
                 $time, rst, wr, rd, data_in, data_out, full, empty, uut.count);
    end
endmodule