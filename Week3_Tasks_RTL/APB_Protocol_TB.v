`timescale 1ns/1ps

module tb_apb;

    // Clock & Reset
    reg pclk;
    reg presetn;

    initial begin
        pclk = 0;
        forever #5 pclk = ~pclk; // 100 MHz
    end

    // User Interface Signals
    reg         req;
    reg         write;
    reg  [3:0]  addr;
    reg  [31:0] wdata;
    wire [31:0] rdata;
    wire        done;

    // APB Signals
    wire        psel;
    wire        penable;
    wire        pwrite;
    wire [3:0]  paddr;
    wire [31:0] pwdata;
    wire [31:0] prdata;
    wire        pready;

    // DUT Instantiation
    apb_master master_i (
        .pclk    (pclk),
        .presetn (presetn),
        .req     (req),
        .write   (write),
        .addr    (addr),
        .wdata   (wdata),
        .rdata   (rdata),
        .done    (done),
        .psel    (psel),
        .penable (penable),
        .pwrite  (pwrite),
        .paddr   (paddr),
        .pwdata  (pwdata),
        .prdata  (prdata),
        .pready  (pready)
    );

    apb_slave slave_i (
        .pclk    (pclk),
        .presetn (presetn),
        .psel    (psel),
        .penable (penable),
        .pwrite  (pwrite),
        .paddr   (paddr),
        .pwdata  (pwdata),
        .prdata  (prdata),
        .pready  (pready)
    );

    // APB Write Task
    task apb_write;
        input [3:0]  address;
        input [31:0] data;
        begin
            @(posedge pclk);
            addr  = address;
            wdata = data;
            write = 1'b1;
            req   = 1'b1;
            @(posedge pclk);
            req   = 1'b0;
            @(posedge done); // Wait for master to flag completion
            $display("[%0t] WRITE Addr=0x%0h Data=0x%08h", $time, address, data);
            @(posedge pclk);
        end
    endtask

    // APB Read Task
    task apb_read;
        input [3:0]   address;
        output [31:0] data;
        begin
            @(posedge pclk);
            addr  = address;
            write = 1'b0;
            req   = 1'b1;
            @(posedge pclk);
            req   = 1'b0;
            @(posedge done); // Wait for master to flag completion
            data  = rdata;
            $display("[%0t] READ Addr=0x%0h Data=0x%08h", $time, address, data);
            @(posedge pclk);
        end
    endtask

    // Test Sequence
    reg [31:0] rd_data;

    initial begin
        // Setup Waveform Dumping for VeriSim Trace
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_apb);

        req     = 0;
        write   = 0;
        addr    = 0;
        wdata   = 0;
        presetn = 0;
        repeat(5) @(posedge pclk);
        presetn = 1;

        $display("--------------------------------");
        $display("Starting APB Test");
        $display("--------------------------------");

        // Write Registers
        apb_write(4'h0, 32'h11111111);
        apb_write(4'h4, 32'h22222222);
        apb_write(4'h8, 32'h33333333);
        apb_write(4'hC, 32'h44444444);

        // Read Back & Check
        apb_read(4'h0, rd_data);
        if (rd_data !== 32'h11111111) begin
            $display("ERROR: REG0 MISMATCH! Expected: 11111111, Got: %h", rd_data);
            $finish;
        end

        apb_read(4'h4, rd_data);
        if (rd_data !== 32'h22222222) begin
            $display("ERROR: REG1 MISMATCH! Expected: 22222222, Got: %h", rd_data);
            $finish;
        end

        apb_read(4'h8, rd_data);
        if (rd_data !== 32'h33333333) begin
            $display("ERROR: REG2 MISMATCH! Expected: 33333333, Got: %h", rd_data);
            $finish;
        end

        apb_read(4'hC, rd_data);
        if (rd_data !== 32'h44444444) begin
            $display("ERROR: REG3 MISMATCH! Expected: 44444444, Got: %h", rd_data);
            $finish;
        end

        // Overwrite Register
        apb_write(4'h4, 32'hDEADBEEF);
        apb_read(4'h4, rd_data);
        if (rd_data !== 32'hDEADBEEF) begin
            $display("ERROR: OVERWRITE FAILED! Expected: DEADBEEF, Got: %h", rd_data);
            $finish;
        end

        $display("--------------------------------");
        $display("TEST PASSED");
        $display("--------------------------------");
        #20;
        $finish;
    end

    // APB Transaction Monitor
    always @(posedge pclk) begin
        if (psel && !penable)
            $display("[%0t] APB SETUP Addr=0x%0h", $time, paddr);
            
        if (psel && penable) begin
            if (pwrite)
                $display("[%0t] APB WRITE Addr=0x%0h Data=0x%08h", $time, paddr, pwdata);
            else
                $display("[%0t] APB READ Addr=0x%0h Data=0x%08h", $time, paddr, prdata);
        end
    end

endmodule