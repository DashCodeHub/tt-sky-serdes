// ============================================================================
// PRBS-7 Generator & Checker
// ============================================================================
// Generates pseudo-random bit sequence using polynomial x^7 + x^6 + 1.
// Also includes a checker mode that verifies incoming data matches PRBS-7.
//
// PRBS-7 has a period of 127 bits (2^7 - 1), which is sufficient for
// basic SERDES testing. For production, upgrade to PRBS-31.
//
// Inputs:
//   clk        - Clock
//   rst_n      - Active-low reset
//   enable     - Generate/check when high
//   mode       - 0 = generator, 1 = checker
//   data_in    - Input data for checker mode (8 bits)
//
// Outputs:
//   data_out   - Generated PRBS data (8 bits per cycle)
//   sync       - Checker has synchronized to incoming pattern
//   err_count  - Number of bit errors detected (checker mode)
// ============================================================================

module prbs7_gen_check (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        enable,
    input  wire        mode,       // 0 = gen, 1 = check
    input  wire [7:0]  data_in,
    output reg  [7:0]  data_out,
    output reg         sync,
    output reg  [15:0] err_count
);

    // PRBS-7 LFSR state (7 bits)
    reg [6:0] lfsr;

    // Generate 8 bits of PRBS-7 per clock cycle
    // Polynomial: x^7 + x^6 + 1
    // Feedback tap: bit[6] XOR bit[5]
    reg [7:0] gen_data;
    reg [6:0] lfsr_next;
    integer i;

    always @(*) begin
        lfsr_next = lfsr;
        for (i = 0; i < 8; i = i + 1) begin
            gen_data[7-i] = lfsr_next[6];
            lfsr_next = {lfsr_next[5:0], lfsr_next[6] ^ lfsr_next[5]};
        end
    end

    // Synchronization counter for checker
    reg [5:0] sync_cnt;

    // FIX: acquisition seed. data_in[7:1] is the LFSR state at the START
    // of the received byte (state bits = next 7 output bits, MSB-first
    // emission). To predict the NEXT byte we must seed with the state at
    // the END of this byte = that state advanced 8 steps.
    reg [6:0] seed_adv;
    integer j;
    always @(*) begin
        seed_adv = data_in[7:1];
        for (j = 0; j < 8; j = j + 1)
            seed_adv = {seed_adv[5:0], seed_adv[6] ^ seed_adv[5]};
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            lfsr      <= 7'h7F;  // Non-zero initial state
            data_out  <= 8'b0;
            sync      <= 1'b0;
            err_count <= 16'b0;
            sync_cnt  <= 6'b0;
        end else if (enable) begin
            if (mode == 1'b0) begin
                // Generator mode
                data_out <= gen_data;
                lfsr     <= lfsr_next;
            end else begin
                // Checker mode: compare incoming data with expected
                if (!sync) begin
                    // Trying to synchronize: load LFSR with end-of-byte state
                    lfsr     <= seed_adv;
                    sync_cnt <= sync_cnt + 1'b1;
                    if (data_in == gen_data && sync_cnt > 6'd3) begin
                        sync <= 1'b1;
                    end
                end else begin
                    // Synchronized: count errors
                    lfsr <= lfsr_next;
                    begin : error_count_block
                        reg [7:0] bit_errors;
                        reg [3:0] popcount;
                        bit_errors = data_in ^ gen_data;
                        /* verilator lint_off WIDTHEXPAND */
                        popcount = {3'd0, bit_errors[0]} + {3'd0, bit_errors[1]} +
                                   {3'd0, bit_errors[2]} + {3'd0, bit_errors[3]} +
                                   {3'd0, bit_errors[4]} + {3'd0, bit_errors[5]} +
                                   {3'd0, bit_errors[6]} + {3'd0, bit_errors[7]};
                        /* verilator lint_on WIDTHEXPAND */
                        err_count <= err_count + {12'd0, popcount};
                    end
                    // Lose sync if too many consecutive errors
                    if ((data_in ^ gen_data) == 8'hFF) begin
                        sync <= 1'b0;
                        sync_cnt <= 6'b0;
                    end
                end
                data_out <= gen_data;  // Expected data
            end
        end
    end

endmodule