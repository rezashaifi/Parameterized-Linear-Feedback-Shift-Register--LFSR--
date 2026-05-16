module lfsr #(
    parameter WIDTH = 8,
    parameter [WIDTH-1:0] TAPS = 0 
) (
    input wire clock,
    input wire reset_n,
    input wire en,                     
    input wire load,                    
    input wire [WIDTH-1:0] init_state,  
    output reg [WIDTH-1:0] state,
    output wire [WIDTH-1:0] random_out
);
    wire feedback;
    wire [WIDTH-1:0] xor_chain;
    
    // Generate XOR chain for feedback 
    genvar i;
    generate
        for (i = 0; i < WIDTH; i = i + 1) begin : xor_feedback
            if (i == 0) begin
                // First tapped bit (or 0 if not tapped)
                assign xor_chain[i] = TAPS[i] ? state[i] : 1'b0;
            end
            else begin
                // XOR with previous result only if this bit is tapped
                assign xor_chain[i] = TAPS[i] ? (xor_chain[i-1] ^ state[i]) : xor_chain[i-1];
            end
        end
    endgenerate
    
    // Final feedback is the last element of the chain
    assign feedback = xor_chain[WIDTH-1];
    assign random_out = state;
    

    always @(posedge clock or negedge reset_n) begin
        if (!reset_n) begin
            state <= {WIDTH{1'b1}};
        end
        else if (load) begin
            // Load initial state, force to all ones if zero
            state <= (init_state == 0) ? {WIDTH{1'b1}} : init_state;
        end
        else if (en) begin
            // Shift right and insert feedback at MSB
            state <= {feedback, state[WIDTH-1:1]};
        end
    end

endmodule
