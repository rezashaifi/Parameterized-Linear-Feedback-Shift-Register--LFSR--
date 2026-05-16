def generate_lfsr_sequence(initial_state, num_steps):
    """
    Generates the golden sequence for an 8-bit LFSR.
    Polynomial: x^8 + x^6 + x^5 + x^4 + 1
    Taps (0-indexed from LSB): 7, 5, 4, 3
    """
    state = initial_state
    
    print(f"Step 0: {state:08b} (after load)")
    
    for step in range(1, num_steps + 1):
        # Extract the bits at the tap positions
        bit7 = (state >> 7) & 1
        bit5 = (state >> 5) & 1
        bit4 = (state >> 4) & 1
        bit3 = (state >> 3) & 1
        
        # Calculate the feedback bit using XOR
        feedback = bit7 ^ bit5 ^ bit4 ^ bit3
        
        # Shift the state right by 1 and insert the feedback at the MSB (bit 7)
        state = (state >> 1) | (feedback << 7)
        
        print(f"Step {step:<2}: {state:08b}")

if __name__ == "__main__":
    # The assignment specifies the initial state 8'b10101010
    init_state = 0b10101010
    
    # Generate 20 steps to match your testbench loop
    generate_lfsr_sequence(init_state, 20)