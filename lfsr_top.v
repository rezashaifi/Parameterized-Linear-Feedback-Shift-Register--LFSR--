module lfsr_top #(
    parameter LFSR_TYPE = 0 // 0: 4-bit, 1: 8-bit, 2: 16-bit
) (
    input wire clock,
    input wire reset_n,
    input wire en,
    input wire load,
    input wire [15:0] init_state, // maximum width for all types
    output wire [15:0] random_out
);

    generate
        if (LFSR_TYPE == 0) begin : gen_lfsr_4bit
            // 4-bit LFSR: x^4 + x^3 + 1 (Taps: 4, 3 -> 0-indexed bits 3, 2)
            wire [3:0] lfsr_out;
            lfsr #(
                .WIDTH(4),
                .TAPS(4'b1100) 
            ) lfsr_inst (
                .clock(clock),
                .reset_n(reset_n),
                .en(en),
                .load(load),
                .init_state(init_state[3:0]),
                .state(), 
                .random_out(lfsr_out)
            );
            
            assign random_out = {12'b0, lfsr_out}; 
            
        end else if (LFSR_TYPE == 1) begin : gen_lfsr_8bit
            // 8-bit LFSR: x^8 + x^6 + x^5 + x^4 + 1 (Taps: 8, 6, 5, 4 -> 0-indexed bits 7, 5, 4, 3)
            wire [7:0] lfsr_out;
            lfsr #(
                .WIDTH(8),
                .TAPS(8'b10111000) 
            ) lfsr_inst (
                .clock(clock),
                .reset_n(reset_n),
                .en(en),
                .load(load),
                .init_state(init_state[7:0]),
                .state(),
                .random_out(lfsr_out)
            );
            
            assign random_out = {8'b0, lfsr_out};
            
        end else if (LFSR_TYPE == 2) begin : gen_lfsr_16bit
            // 16-bit LFSR: x^16 + x^14 + x^13 + x^11 + 1 
            // (Taps: 16, 14, 13, 11 -> 0-indexed bits 15, 13, 12, 10)
            wire [15:0] lfsr_out;
            lfsr #(
                .WIDTH(16),
                .TAPS(16'b1011010000000000) 
            ) lfsr_inst (
                .clock(clock),
                .reset_n(reset_n),
                .en(en),
                .load(load),
                .init_state(init_state[15:0]),
                .state(),
                .random_out(lfsr_out)
            );
            
            assign random_out = lfsr_out; 
            
        end else begin : gen_invalid
            // Fallback for an invalid LFSR_TYPE
            assign random_out = 16'b0;
        end
    endgenerate

endmodule
