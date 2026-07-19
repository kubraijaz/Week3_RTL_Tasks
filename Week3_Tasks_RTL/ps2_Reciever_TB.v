`timescale 1ns/1ps

module tb_ps2_receiver;

    reg        clk;
    reg        rst_n;
    reg        ps2_clk;
    reg        ps2_data;
    wire [7:0] rx_data;
    wire       rx_valid;

    ps2_receiver uut (
        .clk(clk),
        .rst_n(rst_n),
        .ps2_clk(ps2_clk),
        .ps2_data(ps2_data),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

    always #5 clk = ~clk;

    task send_ps2_byte;
        input [7:0] code_to_send;
        reg parity_bit;
        integer i;
        begin
            parity_bit = ~(^code_to_send);
            
            $display("[%0t] Simulating Keyboard Send: Scan Code = 0x%h", $time, code_to_send);

            ps2_data = 1'b0;
            #10000; ps2_clk = 1'b0; #20000; ps2_clk = 1'b1; #10000;

            for (i = 0; i < 8; i = i + 1) begin
                ps2_data = code_to_send[i];
                #10000; ps2_clk = 1'b0; #20000; ps2_clk = 1'b1; #10000;
            end

            ps2_data = parity_bit;
            #10000; ps2_clk = 1'b0; #20000; ps2_clk = 1'b1; #10000;

            ps2_data = 1'b1;
            #10000; ps2_clk = 1'b0; #20000; ps2_clk = 1'b1; #10000;
            
            #50000;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_ps2_receiver);

        clk      = 1'b0;
        rst_n    = 1'b0;
        ps2_clk  = 1'b1;
        ps2_data = 1'b1;

        #40 rst_n = 1'b1;
        #10000;

        send_ps2_byte(8'h1C);
        send_ps2_byte(8'hF0);
        send_ps2_byte(8'h32);

        #20000;
        $display("PS/2 RECEIVER SIMULATION COMPLETE");
        $finish;
    end

    always @(posedge clk) begin
        if (rx_valid) begin
            $display("[%0t] SUCCESS: Valid Scan Code Output Caught = 0x%h", $time, rx_data);
        end
    end

endmodule