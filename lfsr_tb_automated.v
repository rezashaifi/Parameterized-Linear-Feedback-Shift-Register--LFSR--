`timescale 1ns/1ps

module lfsr_tb_automated;

    reg clock;
    reg reset_n;
    reg en;
    reg load;
    reg [15:0] init_state;
    wire [15:0] random_out;

    // Error counter
    integer error_count = 0;

    // Array to hold the golden sequence 
    reg [7:0] golden_seq [0:19]; 

    lfsr_top #(
        .LFSR_TYPE(1) 
    ) dut (
        .clock(clock),         
        .reset_n(reset_n),    
        .en(en),
        .load(load),
        .init_state(init_state),
        .random_out(random_out)
    );

    // Function: is_valid_state 
    // Returns 1 if the lower 8 bits are non-zero
    function is_valid_state;
        input [7:0] current_state;
        begin
            is_valid_state = (current_state != 8'b0);
        end
    endfunction

  
    // Task 1: check_lfsr_sequence 
    task check_lfsr_sequence;
        input integer num_steps; 
        integer i;
        begin
            $display("\n--- Starting Sequence Check ---");
            for (i = 0; i < num_steps; i = i + 1) begin
                //Sample on the falling 
                @(negedge clock);
                // Compare lower 8 bits of output with golden sequence
                if (random_out[7:0] !== golden_seq[i]) begin
                    $display("MISMATCH at step %0d: Expected 8'b%b, Got 8'b%b", 
                             i, golden_seq[i], random_out[7:0]);
                    error_count = error_count + 1; // Increment error counter
                end else begin
                    $display("PASS at step %0d: State = 8'b%b", i, random_out[7:0]);
                end
            end
            if (error_count == 0)
                $display("\nSUCCESS: All %0d steps matched perfectly!", num_steps);
            else
                $display("\nFAILURE: Found %0d mismatches.", error_count);
        end
    endtask

    // Task 2: run_lfsr_test 
    task run_lfsr_test;
        begin
            // 1. Reset 
            reset_n = 0;
            en = 0;
            load = 0;
            init_state = 16'b0;
            @(posedge clock);
            reset_n = 1;
            @(posedge clock);

            // 2. Load 
            load = 1;
            init_state = 16'h00AA; 
            @(posedge clock); 
            
            // 3. Immediately switch to enable mode
            load = 0;
            en = 1;
            $display("Initial State Loaded. Starting checks...");

            // 4.checking task for 20 cycles
            check_lfsr_sequence(20);
        end
    endtask

 
    initial begin
        clock = 0;
        forever #5 clock = ~clock;
    end

    // Continuous Assertion to verify LFSR never gets stuck at zero
    always @(posedge clock) begin
        if (reset_n && !load) begin
            if (!is_valid_state(random_out[7:0])) begin
                $display("FATAL ERROR: LFSR reached invalid all-zero state at time %0t!", $time);
                $stop;
            end
        end
    end
    initial begin
//golden sequence memory (Step 0 to 19)
        golden_seq[0]  = 8'b10101010; // Step 0 (After Load)
        golden_seq[1]  = 8'b11010101; // Step 1
        golden_seq[2]  = 8'b01101010; // Step 2
        golden_seq[3]  = 8'b00110101; // Step 3
        golden_seq[4]  = 8'b00011010; // Step 4
        golden_seq[5]  = 8'b00001101; // Step 5
        golden_seq[6]  = 8'b10000110; // Step 6
        golden_seq[7]  = 8'b11000011; // Step 7
        golden_seq[8]  = 8'b11100001; // Step 8
        golden_seq[9]  = 8'b01110000; // Step 9
        golden_seq[10] = 8'b00111000; // Step 10
        golden_seq[11] = 8'b10011100; // Step 11
        golden_seq[12] = 8'b11001110; // Step 12
        golden_seq[13] = 8'b01100111; // Step 13
        golden_seq[14] = 8'b10110011; // Step 14
        golden_seq[15] = 8'b11011001; // Step 15
        golden_seq[16] = 8'b11101100; // Step 16
        golden_seq[17] = 8'b11110110; // Step 17
        golden_seq[18] = 8'b11111011; // Step 18
        golden_seq[19] = 8'b01111101; // Step 19
        run_lfsr_test();
        #20 $finish;
    end
endmodule
