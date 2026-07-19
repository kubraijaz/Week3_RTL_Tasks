`timescale 1ns/1ps
module Sequence_Detector(
    input clk,
    input reset,
    input fsm_in,
    output reg fsm_out
);
    parameter S0 = 3'b000,
              S1 = 3'b001,
              S2 = 3'b010,
              S3 = 3'b011;
    reg [2:0] present_state, next_state;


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

            S0: begin
                if(fsm_in)
                    next_state = S1;
                else
                    next_state = S0;
            end

            S1: begin
                if(fsm_in)
                    next_state = S2;
                else
                    next_state = S0;
            end

            S2: begin
                if(fsm_in)
                    next_state = S2;
                else
                    next_state = S3;
            end

            S3: begin
                if(fsm_in)
                    next_state = S1;
                else
                    next_state = S0;
            end

            default:
                next_state = S0;

        endcase
    end


    // Mealy Output Block
    always @(*)
    begin
        if((present_state == S3) && (fsm_in == 1))
            fsm_out = 1;
        else
            fsm_out = 0;
    end

endmodule