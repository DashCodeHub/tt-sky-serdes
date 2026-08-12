// ============================================================================
// Word Aligner / Comma Detector
// ============================================================================
// Scans the deserialized 10-bit stream for K28.5 comma characters.
// Once found, asserts bit_slip to the deserializer to correct alignment.
//
// K28.5 comma patterns:
//   RD-: 0011111010 (or reversed bit order depending on convention)
//   RD+: 1100000101
//
// State machine:
//   HUNT   - Searching for comma, issuing bit_slips
//   LOCKED - Comma found; stays locked unless code errors accumulate
//
// POLICY (v2): real receivers do not demand periodic commas. True
// misalignment makes nearly EVERY word an invalid 8b/10b code, so we
// monitor decoder code errors with a leaky bucket: +4 per code error,
// -1 per clean word, comma clears it. Bucket >= 16 -> re-hunt.
// Sparse random bit errors leak away; misalignment trips in ~4 words.
// This allows unlimited comma-free runs (PRBS, bulk data).
//
// Inputs:
//   clk          - Parallel clock (data rate / 10)
//   rst_n        - Active-low reset
//   data_in      - 10-bit deserialized data
//   data_valid   - New 10-bit word available
//
// Outputs:
//   bit_slip     - Assert to deserializer to slip 1 bit
//   data_out     - Aligned 10-bit data (passed through)
//   valid_out    - Aligned data is valid
//   aligned      - Word boundary is locked
//   comma_detect - Comma character detected this cycle
// ============================================================================

module word_aligner (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [9:0]  data_in,
    input  wire        data_valid,
    input  wire        code_err,      // pulse from 8b/10b decoder (1 cyc after word)
    output reg         bit_slip,
    output reg  [9:0]  data_out,
    output reg         valid_out,
    output reg         aligned,
    output reg         comma_detect
);

    // K28.5 comma patterns (both RD variants)
    // These are the {fghj, abcdei} representations
    localparam [9:0] COMMA_RD_NEG = 10'b1010001111;  // K28.5 RD-
    localparam [9:0] COMMA_RD_POS = 10'b0101110000;  // K28.5 RD+

    // Also check bit-reversed patterns (depends on serialization order)
    localparam [9:0] COMMA_RD_NEG_R = 10'b1111010010;
    localparam [9:0] COMMA_RD_POS_R = 10'b0000101101;

    // State machine
    localparam [1:0] ST_HUNT   = 2'd0;
    localparam [1:0] ST_LOCKED = 2'd1;

    reg [1:0] state;
    reg [3:0] slip_count;     // Number of bit_slips tried
    reg [7:0] lock_counter;   // Consecutive good symbols
    reg [4:0] err_bucket;     // leaky bucket of decoder code errors

    // Comma detection
    wire is_comma = (data_in == COMMA_RD_NEG) ||
                    (data_in == COMMA_RD_POS) ||
                    (data_in == COMMA_RD_NEG_R) ||
                    (data_in == COMMA_RD_POS_R);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state        <= ST_HUNT;
            bit_slip     <= 1'b0;
            data_out     <= 10'b0;
            valid_out    <= 1'b0;
            aligned      <= 1'b0;
            comma_detect <= 1'b0;
            slip_count   <= 4'b0;
            lock_counter <= 8'b0;
            err_bucket   <= 5'd0;
        end else if (data_valid) begin
            comma_detect <= is_comma;
            data_out     <= data_in;

            case (state)
                ST_HUNT: begin
                    valid_out <= 1'b0;
                    aligned   <= 1'b0;

                    if (is_comma) begin
                        // Found comma! Alignment is correct.
                        state        <= ST_LOCKED;
                        lock_counter <= 8'b0;
                        bit_slip     <= 1'b0;
                    end else begin
                        // Not a comma, try slipping one bit
                        if (slip_count < 4'd10) begin
                            bit_slip   <= 1'b1;
                            slip_count <= slip_count + 4'd1;
                        end else begin
                            // Tried all 10 positions, reset and retry
                            bit_slip   <= 1'b0;
                            slip_count <= 4'd0;
                        end
                    end
                end

                ST_LOCKED: begin
                    bit_slip  <= 1'b0;
                    valid_out <= 1'b1;
                    aligned   <= 1'b1;

                    if (lock_counter < 8'd255)
                        lock_counter <= lock_counter + 8'd1;

                    // leaky bucket maintenance at word granularity:
                    // comma clears; clean word leaks -1 (code errors add
                    // +4 asynchronously below, between words)
                    if (is_comma)
                        err_bucket <= 5'd0;
                    else if (err_bucket != 5'd0)
                        err_bucket <= err_bucket - 5'd1;

                    if (err_bucket >= 5'd16) begin
                        state      <= ST_HUNT;
                        aligned    <= 1'b0;
                        valid_out  <= 1'b0;
                        slip_count <= 4'd0;
                        err_bucket <= 5'd0;
                    end
                end

                default: state <= ST_HUNT;
            endcase
        end else begin
            bit_slip     <= 1'b0;
            valid_out    <= 1'b0;
            comma_detect <= 1'b0;
            // decoder code_err pulses arrive between words (decoder is
            // one cycle behind us); accumulate here, saturating
            if (state == ST_LOCKED && code_err && err_bucket <= 5'd27)
                err_bucket <= err_bucket + 5'd4;
        end
    end

endmodule