// ============================================================================
// 1:10 Deserializer (Serial-In, Parallel-Out)
// ============================================================================
// Converts serial bit stream back to 10-bit parallel words.
// Shift register collects bits; after 10 bits, latches output.
//
// Inputs:
//   clk         - Clock (sample_clk domain)
//   rst_n       - Active-low reset
//   serial_in   - Serial data input (1 bit from CDR)
//   data_en     - Data enable from CDR (shift only when high)
//   bit_slip    - Shift alignment by 1 bit (from word aligner)
//
// Outputs:
//   data_out    - 10-bit parallel output
//   valid_out   - Pulses high when new 10-bit word is ready
// ============================================================================

module deserializer_1to10 (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        serial_in,
    input  wire        data_en,
    input  wire        bit_slip,
    output reg  [9:0]  data_out,
    output reg         valid_out
);

    reg [9:0] shift_reg;
    reg [3:0] bit_cnt;
    reg       slip_pending;   // FIX: latch slip requests until consumable

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            shift_reg    <= 10'b0;
            data_out     <= 10'b0;
            valid_out    <= 1'b0;
            bit_cnt      <= 4'd0;
            slip_pending <= 1'b0;
        end else if (data_en) begin
            // Shift in new bit only when CDR says data is valid
            shift_reg <= {shift_reg[8:0], serial_in};

            if (bit_slip | slip_pending) begin
                slip_pending <= 1'b0;   // consume the slip
                valid_out <= 1'b0;
            end else if (bit_cnt == 4'd9) begin
                data_out  <= {shift_reg[8:0], serial_in};
                valid_out <= 1'b1;
                bit_cnt   <= 4'd0;
            end else begin
                bit_cnt   <= bit_cnt + 4'd1;
                valid_out <= 1'b0;
            end
        end else begin
            valid_out <= 1'b0;
            if (bit_slip)
                slip_pending <= 1'b1;   // remember request for next data_en
        end
    end

endmodule