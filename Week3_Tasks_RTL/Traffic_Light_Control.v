module traffic_light_fsm(
    input clk,
    input reset,
    output reg [1:0] out
);

    parameter RED    = 2'b00,
              YELLOW = 2'b01,
              GREEN  = 2'b10;

    reg [1:0] state, next_state;

    // State Register Block
    always @(posedge clk or posedge reset)
    begin
        if (reset)
            state <= RED;
        else
            state <= next_state;
    end

    // Next State Block
    always @(*)
    begin
        case(state)
            RED:    next_state = YELLOW;
            YELLOW: next_state = GREEN;
            GREEN:  next_state = RED;
            default: next_state = RED;
        endcase
    end

    // MOORE Output FSM
    always @(*)
    begin
        case(state)
            RED:    out = 2'd1;
            YELLOW: out = 2'd2;
            GREEN:  out = 2'd3;
            default: out = 2'd0;
        endcase
    end
endmodule