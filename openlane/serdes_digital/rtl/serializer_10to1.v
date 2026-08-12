// ============================================================================
// 10:1 Serializer (Parallel-In, Serial-Out) — FIXED
// ============================================================================
// Self-timed: loads data_in every 10 bit_clk cycles using its own counter.
// Assumes par_clk and bit_clk are phase-locked (same PLL, ratio 1:10),
// which is the standard TX architecture. The encoder updates data_in on
// par_clk edges; the serializer samples it once per word at the counter wrap.
//
// Why the old version failed: 'load' (enc_valid) is a par_clk-domain signal,
// high for 10 bit_clk cycles, so the shift register reloaded every cycle
// and never shifted. Serial out was stuck at data_in[9].
// ============================================================================

module serializer_10to1 (
    input  wire        bit_clk,
    input  wire        rst_n,
    input  wire [9:0]  data_in,
    input  wire        load,        // kept for port compat; used as enable
    output wire        serial_out,
    output wire        load_req
);

    reg [9:0] shift_reg;
    reg [3:0] bit_cnt;
    reg       running;

    assign serial_out = shift_reg[9];        // MSB first
    assign load_req   = (bit_cnt == 4'd9);   // encoder can use this if desired

    always @(posedge bit_clk or negedge rst_n) begin
        if (!rst_n) begin
            shift_reg <= 10'b0;
            bit_cnt   <= 4'd0;
            running   <= 1'b0;
        end else begin
            if (!running) begin
                // Wait for first valid word, then start free-running
                if (load) begin
                    shift_reg <= data_in;
                    bit_cnt   <= 4'd0;
                    running   <= 1'b1;
                end
            end else if (bit_cnt == 4'd9) begin
                // Word boundary: sample new parallel word
                shift_reg <= data_in;
                bit_cnt   <= 4'd0;
            end else begin
                shift_reg <= {shift_reg[8:0], 1'b0};
                bit_cnt   <= bit_cnt + 4'd1;
            end
        end
    end

endmodule