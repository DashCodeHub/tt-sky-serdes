// ============================================================================
// clock_divider.v — one oscillator in, three ratio-locked clocks out
// ----------------------------------------------------------------------------
//   clk (TT board clock, <= 66.5 MHz)  ->  sample_clk  (= clk, pass-through)
//                                      ->  bit_clk     (clk / 3,  50% duty)
//                                      ->  par_clk     (clk / 30, 50% duty)
//
// WHY /3 AT 50% NEEDS BOTH CLOCK EDGES
//   50% duty at /3 means high for 1.5 input cycles: one output edge must
//   land BETWEEN two input rising edges. Rising-edge logic can only place
//   edges on the integer grid; the half-integer grid is the falling edge.
//   Circuit: p_ff = 2/3-duty wave (posedge domain); n_ff = same wave
//   re-sampled on the NEGEDGE (half-cycle delayed copy); bit_clk = p & n.
//   Overlap of the two = exactly 1.5 high / 1.5 low.
//
//   Glitch safety of the AND gate: p_ff and n_ff never switch at the same
//   instant (their edges are half a cycle apart, ~7.5 ns at 66.5 MHz, vastly
//   more than one gate delay), and an AND of two signals where only one
//   input changes at a time is hazard-free.
//
// /30 IS THE EASY ONE
//   30 is even, so par_clk is a plain posedge flop: high for 15 input
//   cycles, low for 15. No tricks required. It toggles at bit-period
//   boundaries (c3 wrap), so every par period contains exactly 10 whole
//   bit periods, phase-locked forever — the serializer's ratio-lock
//   requirement (tracker S3) is now enforced by construction in silicon.
//
// ASIC NOTES
//   - All clock outputs are flip-flop outputs (or a hazard-free AND of
//     two), never bare combinational decodes: no glitches on clock nets.
//   - Reset is async-assert; hold rst_n through several clk cycles at
//     power-up (TT's rst_n does this) so all counters start aligned.
//   - For hardening, declare the outputs as generated clocks, e.g.:
//       create_clock -name sample_clk -period 15.0 [get_ports clk]
//       create_generated_clock -name bit_clk -source [get_ports clk] \
//           -divide_by 3  [get_pins u_div/bit_clk]
//       create_generated_clock -name par_clk -source [get_ports clk] \
//           -divide_by 30 [get_pins u_div/par_clk]
// ============================================================================

module clock_divider (
    input  wire clk,          // master oscillator (sample rate)
    input  wire rst_n,
    output wire sample_clk,   // = clk
    output wire bit_clk,      // clk / 3, 50% duty
    output wire par_clk       // clk / 30, 50% duty
);

    assign sample_clk = clk;

    // ------------------------------------------------------------------
    // Phase counters: c3 walks 0,1,2 (triplet phase within one bit
    // period); c10 counts bit periods within one word (0..9).
    // ------------------------------------------------------------------
    reg [1:0] c3;
    reg [3:0] c10;
    wire      c3_wrap  = (c3 == 2'd2);
    wire [3:0] c10_nxt = c3_wrap ? ((c10 == 4'd9) ? 4'd0 : c10 + 4'd1)
                                 : c10;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            c3  <= 2'd0;
            c10 <= 4'd0;
        end else begin
            c3  <= c3_wrap ? 2'd0 : c3 + 2'd1;
            c10 <= c10_nxt;
        end
    end

    // ------------------------------------------------------------------
    // bit_clk = /3 @ 50%: p_ff high while c3 is 0 or 1 (2 of 3 cycles),
    // n_ff = p_ff delayed half a cycle, output = AND.
    // ------------------------------------------------------------------
    reg p_ff, n_ff;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) p_ff <= 1'b0;
        else        p_ff <= c3_wrap | (c3 == 2'd0);  // high when NEXT c3 is 0 or 1
    end

    always @(negedge clk or negedge rst_n) begin
        if (!rst_n) n_ff <= 1'b0;
        else        n_ff <= p_ff;
    end

    assign bit_clk = p_ff & n_ff;

    // ------------------------------------------------------------------
    // par_clk = /30 @ 50%: plain posedge flop, high for word-halves
    // c10 in 0..4, low for 5..9; updates only at bit boundaries.
    // ------------------------------------------------------------------
    reg par_ff;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) par_ff <= 1'b0;
        else        par_ff <= (c10_nxt < 4'd5);
    end

    assign par_clk = par_ff;

endmodule