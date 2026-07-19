module fifo_8Bit(
    input clk,
    input rst,
    input wr,
    input rd,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output reg full,
    output reg empty
);
    // Memory = 16 locations, each 8-bit
    reg [7:0] mem [15:0];
    // Write pointer and Read pointer
    reg [3:0] wr_ptr;
    reg [3:0] rd_ptr;
    // Count number of stored data (needs to hold 0 to 16, so 5 bits is perfect)
    reg [4:0] count;

    always @(posedge clk) begin
        if(rst) begin
            data_out <= 8'b0;
            wr_ptr   <= 4'b0;
            rd_ptr   <= 4'b0;
            count    <= 5'b0;
            full     <= 1'b0;
            empty    <= 1'b1;
        end
        else begin
            if ((wr && !full) && (rd && !empty)) begin
                mem[wr_ptr] <= data_in;
                data_out    <= mem[rd_ptr];
                wr_ptr      <= wr_ptr + 1;
                rd_ptr      <= rd_ptr + 1;
            end
            // Write only
            else if (wr && !full) begin
                mem[wr_ptr] <= data_in;
                wr_ptr      <= wr_ptr + 1;
                count       <= count + 1;
            end
            // Read only
            else if (rd && !empty) begin
                data_out    <= mem[rd_ptr];
                rd_ptr      <= rd_ptr + 1;
                count       <= count - 1;
            end

            // Update status flags dynamically based on what the NEXT count will be
            // This prevents the 1-clock-cycle delay bug.
            if ((wr && !full) && !(rd && !empty)) begin
                // A write is happening without a read
                full  <= (count + 1 == 16);
                empty <= 1'b0;
            end
            else if ((rd && !empty) && !(wr && !full)) begin
                // A read is happening without a write
                full  <= 1'b0;
                empty <= (count - 1 == 0);
            end
            else begin
                // Either nothing happened, or simultaneous read/write
                full  <= (count == 16);
                empty <= (count == 0);
            end
        end
    end
endmodule