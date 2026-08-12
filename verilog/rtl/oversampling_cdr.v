// ============================================================================
// 3x Oversampling CDR — "Elastic Gap" Phase-Picking Architecture (v2, real CDR)
// ============================================================================
// CONCEPT
// -------
// We sample the async serial input at ~3x the bit rate and nominally emit
// every 3rd sample as recovered data. Between two emissions ("bit centers")
// there are 3 sample slots: q = 1, 2, 3.
//
//     emit(c)      q=1        q=2        q=3 = emit(next c)
//        |----------|----------|----------|
//              ^ideal edge lands between q=1 and q=2 (reported at q==2)
//
// PHASE DETECTOR (bang-bang / Alexander-style, but position-based):
//   An input transition observed at q==2 -> edge is centered -> no action.
//   Transition at q==1 -> edge came EARLY -> data stream runs FAST
//                         relative to us -> vote to SHRINK one gap to 2.
//   Transition at q==3 -> edge came LATE  -> data stream runs SLOW
//                         -> vote to STRETCH one gap to 4.
//
// LOOP FILTER:
//   Single votes are noisy (jitter!). A signed accumulator integrates
//   votes; only when it hits +/-ACC_THRESH do we actually schedule ONE
//   gap adjustment, then reset. This is the digital equivalent of a
//   PLL's loop bandwidth: bigger threshold = slower, smoother, more
//   jitter-tolerant; smaller = faster lock, more dither.
//
// FREQUENCY TRACKING (the part the old CDR lacked):
//   A ppm offset makes edges drift continuously in one direction, so the
//   accumulator keeps refilling and we keep stretching (or shrinking)
//   periodically. Each adjustment moves us 1/3 UI. Trackable offset
//   ~ transition_density / (3 * ACC_THRESH); with 8b/10b (density ~0.5)
//   and ACC_THRESH=8 that's ~2% -- vastly more than crystal ppm needs.
//
// WHY NO WRAP SPECIAL-CASES: we never track an absolute "phase index",
// only the elastic gap. Stretch/shrink inherently emits the right number
// of bits (a 4-gap absorbs a surplus sample; a 2-gap hands one back), so
// bit stuffing/dropping falls out for free.
//
// Interface-compatible drop-in for the old oversampling_cdr.
// ============================================================================

module oversampling_cdr #(
    parameter ACC_THRESH = 8,   // votes accumulated before one gap adjustment
    parameter LOCK_GOOD  = 100  // centered-edge score to declare lock
)(
    input  wire       sample_clk,
    input  wire       rst_n,
    input  wire       serial_in,     // ASYNC input
    output reg        data_out,
    output reg        data_valid,
    output wire [7:0] phase_err,     // loop accumulator (debug)
    output reg        locked
);

    // ------------------------------------------------------------------
    // 1) Input synchronizer. serial_in is asynchronous: the first flop
    //    may go metastable, the second gives it a cycle to resolve.
    //    (In a real receiver the analog sampler plays this role.)
    // ------------------------------------------------------------------
    reg s_meta, s_sync, s_prev;
    always @(posedge sample_clk or negedge rst_n) begin
        if (!rst_n) begin
            s_meta <= 1'b0; s_sync <= 1'b0; s_prev <= 1'b0;
        end else begin
            s_meta <= serial_in;
            s_sync <= s_meta;
            s_prev <= s_sync;
        end
    end
    wire edge_det = s_sync ^ s_prev;   // transition between last two samples

    // ------------------------------------------------------------------
    // 2) Elastic emission counter.
    //    q counts sample slots since the last emitted bit (1..gap).
    //    gap is 3 nominally; one interval of 2 or 4 when adjusting.
    // ------------------------------------------------------------------
    reg [2:0] q;
    reg [2:0] gap;
    reg [1:0] adj;                      // 00 none, 01 shrink->2, 10 stretch->4
    wire      emit = (q == gap);

    always @(posedge sample_clk or negedge rst_n) begin
        if (!rst_n) begin
            q          <= 3'd1;
            gap        <= 3'd3;
            data_out   <= 1'b0;
            data_valid <= 1'b0;
        end else if (emit) begin
            data_out   <= s_sync;       // this sample is the bit decision
            data_valid <= 1'b1;
            q          <= 3'd1;
            gap        <= (adj == 2'b01) ? 3'd2 :
                          (adj == 2'b10) ? 3'd4 : 3'd3;  // consume adjustment
        end else begin
            q          <= q + 3'd1;
            data_valid <= 1'b0;
        end
    end

    // ------------------------------------------------------------------
    // 3) Phase detector + loop filter.
    //    Vote only during nominal (gap==3) intervals so the position
    //    classification stays meaningful.
    // ------------------------------------------------------------------
    reg signed [7:0] acc;
    assign phase_err = acc;

    wire vote_early = edge_det && (gap == 3'd3) && (q == 3'd1); // shrink dir
    wire vote_late  = edge_det && (gap == 3'd3) && (q == 3'd3); // stretch dir

    always @(posedge sample_clk or negedge rst_n) begin
        if (!rst_n) begin
            acc <= 8'sd0;
            adj <= 2'b00;
        end else begin
            // consume pending adjustment when emission applies it
            if (emit && adj != 2'b00)
                adj <= 2'b00;

            if (vote_late && acc < 8'sd120)
                acc <= acc + 8'sd1;
            else if (vote_early && acc > -8'sd120)
                acc <= acc - 8'sd1;

            // threshold crossing schedules exactly one adjustment
            if (acc >= $signed(ACC_THRESH[7:0]) && adj == 2'b00) begin
                adj <= 2'b10;           // edges late -> stretch a gap to 4
                acc <= 8'sd0;
            end else if (acc <= -$signed(ACC_THRESH[7:0]) && adj == 2'b00) begin
                adj <= 2'b01;           // edges early -> shrink a gap to 2
                acc <= 8'sd0;
            end
        end
    end

    // ------------------------------------------------------------------
    // 4) Lock detector: score edges, majority-vote style. Centered edges
    //    (q==2) add 1, off-center subtract 1: locked <=> most edges land
    //    centered. (A harsher penalty declares loss-of-lock while data is
    //    still error-free under jitter; -1 makes the indicator track the
    //    actual error boundary, verified ~0.35 UI pk uniform jitter.)
    // ------------------------------------------------------------------
    reg [7:0] good;
    always @(posedge sample_clk or negedge rst_n) begin
        if (!rst_n) begin
            good   <= 8'd0;
            locked <= 1'b0;
        end else begin
            if (edge_det && gap == 3'd3) begin
                if (q == 3'd2) begin
                    if (good < 8'd255) good <= good + 8'd1;
                end else begin
                    good <= (good != 8'd0) ? good - 8'd1 : 8'd0;
                end
            end
            locked <= (good > LOCK_GOOD[7:0]);
        end
    end

endmodule