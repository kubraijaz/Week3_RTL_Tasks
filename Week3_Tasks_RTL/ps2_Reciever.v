module ps2_receiver (
    input  wire       clk,          
    input  wire       rst_n,        
    input  wire       ps2_clk,      
    input  wire       ps2_data,     
    output reg  [7:0] rx_data,      
    output reg        rx_valid      
);

    reg [31:0] filter_reg;
    reg        ps2_clk_clean;
    reg        ps2_clk_prev;
    reg [10:0] shift_reg;
    reg [3:0]  bit_count;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            filter_reg    <= 32'hFFFFFFFF;
            ps2_clk_clean <= 1'b1;
            ps2_clk_prev  <= 1'b1;
        end else begin
            filter_reg   <= {filter_reg[30:0], ps2_clk};
            ps2_clk_prev <= ps2_clk_clean;
            
            if (filter_reg == 32'hFFFFFFFF)
                ps2_clk_clean <= 1'b1;
            else if (filter_reg == 32'h00000000)
                ps2_clk_clean <= 1'b0;
        end
    end

    wire ps2_clk_falling = (ps2_clk_prev == 1'b1 && ps2_clk_clean == 1'b0);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            shift_reg <= 11'b0;
            bit_count <= 4'd0;
            rx_data   <= 8'b0;
            rx_valid  <= 1'b0;
        end else begin
            rx_valid <= 1'b0; 

            if (ps2_clk_falling) begin
                shift_reg <= {ps2_data, shift_reg[10:1]}; 
                
                if (bit_count == 4'd10) begin
                    bit_count <= 4'd0;
                    if ((shift_reg[0] == 1'b0) && (ps2_data == 1'b1)) begin
                        rx_data  <= shift_reg[8:1]; 
                        rx_valid <= 1'b1;           
                    end
                end else begin
                    bit_count <= bit_count + 1'b1;
                end
            end
        end
    end

endmodule