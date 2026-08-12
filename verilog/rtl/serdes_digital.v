// ============================================================================
// tt_um wrapper for the SERDES (TinyTapeout analog project, digital core)
// ============================================================================
// Architecture: this module is hardened as a standalone macro with LibreLane
// (same flow as the S9 hardening run, same 1:3:30 SDC), with tx_serial /
// rx_serial as macro pins. It is then placed in the ttsky-analog-template
// tile in Magic together with tx_driver.gds and rx_frontend.gds, and the
// serial pins are routed to the analog cells:
//     tx_serial -> tx_driver.tx_in ; tx_driver.tx_out -> ua[0]
//     ua[1] -> rx_frontend.rx_in   ; rx_frontend.rx_out -> rx_serial
// NOTE: before hardening, diff this module's port list against the
// template repo's project stub (ttsky-analog-template) and mirror any
// signature details it mandates -- the template is the authority.
//
// PIN MAP (also goes in info.yaml):
//   clk          = sample_clk, 66.5 MHz from RP2040
//   rst_n        = active-low reset
//   ui_in[0]     = prbs_gen_en     start transmitting PRBS pattern
//   ui_in[1]     = prbs_chk_en     enable RX PRBS checker
//   ui_in[2]     = dig_loopback    1: internal digital loopback (bypasses
//                                  analog path -- bring-up safety net)
//                                  0: serial goes out ua[0], in ua[1]
//   ui_in[7:3]   = unused
//   uo_out[0]    = rx_aligned      word aligner locked to commas
//   uo_out[1]    = cdr_locked      CDR lock detector
//   uo_out[2]    = prbs_sync       checker synced to PRBS stream
//   uo_out[3]    = heartbeat       par_clk/2^21 -> ~1 Hz blink at 2.2 MHz
//   uo_out[7:4]  = prbs_err_cnt[3:0]  low nibble of error counter
//   uio (all outputs, oe=FF)      = prbs_err_cnt[11:4]  more of the counter
// ============================================================================

`default_nettype none

module serdes_digital (
    input  wire       clk,       // sample_clk domain, 66.5 MHz
    input  wire       rst_n,
    input  wire       ena,       // always 1 when powered (TT harness)
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    // stitched to the analog cells at layout level (macro pins):
    output wire       tx_serial,
    input  wire       rx_serial
);

    // ---- clocks: one oscillator in, ratio-locked family out ----
    wire bit_clk, par_clk;
    // FIX: divider input port is 'clk'; 'sample_clk' is its OUTPUT
    // (previous rev drove the output and left the input floating ->
    //  no bit/par clocks -> whole chip silent)
    clock_divider u_div (
        .clk        (clk),
        .rst_n      (rst_n),
        .sample_clk (),          // = clk; serdes uses clk directly
        .bit_clk    (bit_clk),
        .par_clk    (par_clk)
    );

    // ---- control decode ----
    wire prbs_gen_en  = ui_in[0];
    wire prbs_chk_en  = ui_in[1];
    wire dig_loopback = ui_in[2];

    // ---- status wires ----
    wire        rx_aligned, cdr_locked, prbs_sync;
    wire [15:0] prbs_err_cnt;

    // FIX: the word aligner ACQUIRES only on a comma (v2 policy is
    // comma-free MAINTENANCE, not acquisition). PRBS mode sends k=0
    // forever -> the link could never train. Solution: while the RX is
    // not aligned, transmit K28.5 idles through the normal TX path and
    // hold the PRBS generator off; once aligned, PRBS takes over. If
    // alignment drops, commas resume automatically. Link training in
    // one gate.
    wire prbs_gen_gated = prbs_gen_en & rx_aligned;

    serdes_top u_serdes (
        .par_clk       (par_clk),
        .bit_clk       (bit_clk),
        .sample_clk    (clk),
        .rst_n         (rst_n),
        // idle commas until the link trains (see FIX above)
        .tx_data_in    (8'hBC),
        .tx_k_in       (1'b1),
        .tx_valid_in   (prbs_gen_en & ~rx_aligned),
        .tx_ready      (),
        // parallel RX observed only via PRBS checker + LEDs
        .rx_data_out   (),
        .rx_k_out      (),
        .rx_valid_out  (),
        .rx_code_err   (),
        .rx_disp_err   (),
        // serial: to/from the analog cells (stitched in layout)
        .tx_serial_out (tx_serial),
        .rx_serial_in  (rx_serial),
        // control / status
        .loopback_en   (dig_loopback),
        .rx_aligned    (rx_aligned),
        .cdr_locked    (cdr_locked),
        .cdr_phase_err (),
        // PRBS self-test
        .prbs_gen_en   (prbs_gen_gated),
        .prbs_chk_en   (prbs_chk_en),
        .prbs_sync     (prbs_sync),
        .prbs_err_cnt  (prbs_err_cnt)
    );

    // ---- heartbeat: proves clocks alive without any instrument ----
    reg [20:0] hb;
    always @(posedge par_clk or negedge rst_n)
        if (!rst_n) hb <= 21'd0;
        else        hb <= hb + 21'd1;

    // ---- outputs: every pin driven (TT rule: nothing floats) ----
    assign uo_out[0]   = rx_aligned;
    assign uo_out[1]   = cdr_locked;
    assign uo_out[2]   = prbs_sync;
    assign uo_out[3]   = hb[20];
    assign uo_out[7:4] = prbs_err_cnt[3:0];

    assign uio_out = prbs_err_cnt[11:4];
    assign uio_oe  = 8'hFF;          // all uio driven as outputs

    // silence unused-input lint without leaving anything floating
    wire _unused = &{ena, ui_in[7:3], uio_in, 1'b0};

endmodule

`default_nettype wire