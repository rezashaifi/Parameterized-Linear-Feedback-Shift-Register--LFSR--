module lfsr_top_case #(
    parameter LFSR_TYPE = 0
) (
    input wire clock,
    input wire reset_n,
    input wire en,
    input wire load,
    input wire [15:0] init_state, 
    output wire [15:0] random_out
);

    generate
        case (LFSR_TYPE)
            0: begin : gen_lfsr_4bit
                wire [3:0] lfsr_out;
                lfsr #(
                    .WIDTH(4),
                    .TAPS(4'b1100) 
                ) lfsr_inst (
                    .clock(clock), .reset_n(reset_n), .en(en), .load(load),
                    .init_state(init_state[3:0]), .state(), .random_out(lfsr_out)
                );
                assign random_out = {12'b0, lfsr_out}; 
            end
            
            1: begin : gen_lfsr_8bit
                wire [7:0] lfsr_out;
                lfsr #(
                    .WIDTH(8),
                    .TAPS(8'b10111000) 
                ) lfsr_inst (
                    .clock(clock), .reset_n(reset_n), .en(en), .load(load),
                    .init_state(init_state[7:0]), .state(), .random_out(lfsr_out)
                );
                assign random_out = {8'b0, lfsr_out}; 
            end
            
            2: begin : gen_lfsr_16bit
                wire [15:0] lfsr_out;
                lfsr #(
                    .WIDTH(16),
                    .TAPS(16'b1011010000000000) 
                ) lfsr_inst (
                    .clock(clock), .reset_n(reset_n), .en(en), .load(load),
                    .init_state(init_state[15:0]), .state(), .random_out(lfsr_out)
                );
                assign random_out = lfsr_out; 
            end
            
            default: begin : gen_invalid
                assign random_out = 16'b0;
            end
        endcase
    endgenerate

endmodule
