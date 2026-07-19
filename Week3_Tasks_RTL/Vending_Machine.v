`timescale 1ns/1ps
module vending_machine(
    input clk,
    input reset,
    input fsm_in,
    output reg fsm_out
);
    parameter S0  = 2'b00,   // 0 Rs
              S5  = 2'b01,   // 5 Rs
              S10 = 2'b10;   // 10 Rs

    reg [1:0] present_state, next_state;


    // State Register Block
    always @(posedge clk or posedge reset) begin
        if(reset)
            present_state <= S0;
        else
            present_state <= next_state;
    end
    // Next State Block
    always @(*) begin
        case(present_state)
            S0:
            begin
                if(fsm_in)
                    next_state = S5;
                else
                    next_state = S0;
            end
            S5:
            begin
                if(fsm_in)
                    next_state = S10;
                else
                    next_state = S5;
            end
            S10:
            begin
                next_state = S0;
            end
            default:
                next_state = S0;
        endcase
    end


    // Output Block (Mealy)
    always @(*)
    begin
        if((present_state == S5) && (fsm_in == 1))
            fsm_out = 1;     // Dispense product
        else
            fsm_out = 0;
    end
endmodule