module apb_slave (
    input  wire        pclk,
    input  wire        presetn,
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    input  wire [3:0]  paddr,
    input  wire [31:0] pwdata,
    output reg  [31:0] prdata,
    output wire        pready
);

    reg [31:0] regfile [3:0];

    assign pready = 1'b1;

    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            regfile[0] <= 32'h0;
            regfile[1] <= 32'h0;
            regfile[2] <= 32'h0;
            regfile[3] <= 32'h0;
        end
        else if (psel && penable && pwrite) begin
            regfile[paddr[3:2]] <= pwdata;
        end
    end

    always @(*) begin
        prdata = regfile[paddr[3:2]];
    end

endmodule

module apb_master (
    input  wire        pclk,
    input  wire        presetn,
    input  wire        req,
    input  wire        write,
    input  wire [3:0]  addr,
    input  wire [31:0] wdata,
    output reg  [31:0] rdata,
    output reg         done,
    output reg         psel,
    output reg         penable,
    output reg         pwrite,
    output reg  [3:0]  paddr,
    output reg  [31:0] pwdata,
    input  wire [31:0] prdata,
    input  wire        pready
);

    localparam IDLE   = 2'b00,
               SETUP  = 2'b01,
               ACCESS = 2'b10;

    reg [1:0] state;

    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            state   <= IDLE;
            psel    <= 0;
            penable <= 0;
            pwrite  <= 0;
            paddr   <= 0;
            pwdata  <= 0;
            rdata   <= 0;
            done    <= 0;
        end
        else begin
            done <= 0;
            case (state)
                IDLE: begin
                    if (req) begin
                        psel   <= 1;
                        pwrite <= write;
                        paddr  <= addr;
                        pwdata <= wdata;
                        state  <= SETUP;
                    end
                end

                SETUP: begin
                    penable <= 1;
                    state   <= ACCESS;
                end

                ACCESS: begin
                    if (pready) begin
                        if (!pwrite)
                            rdata <= prdata;
                        psel    <= 0;
                        penable <= 0;
                        done    <= 1;
                        state   <= IDLE;
                    end
                end
                
                default: state <= IDLE;
            endcase
        end
    end

endmodule