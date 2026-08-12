// ============================================================================
// SERDES Top-Level Module (v2 — with CDC)
// ============================================================================
// Complete Serializer/Deserializer for SKY130 fabrication.
//
// Clock domains:
//   par_clk    — User-facing parallel interface (TX input, RX output)
//   bit_clk    — Serial TX bit rate (10x par_clk)
//   sample_clk — CDR oversampling (3x bit_clk, 30x par_clk)
//
// CDC boundaries:
//   TX: par_clk → bit_clk  (serializer load, simple because 10:1 divides)
//   RX: sample_clk → par_clk (async FIFO for decoded data)
//   Status: sample_clk → par_clk (2-FF synchronizers)
// ============================================================================

/* verilator lint_off PINCONNECTEMPTY */
module serdes_top (
    input  wire        par_clk,
    input  wire        bit_clk,
    input  wire        sample_clk,
    input  wire        rst_n,

    // TX parallel interface (par_clk domain)
    input  wire [7:0]  tx_data_in,
    input  wire        tx_k_in,
    input  wire        tx_valid_in,
    output wire        tx_ready,

    // RX parallel interface (par_clk domain)
    output wire [7:0]  rx_data_out,
    output wire        rx_k_out,
    output wire        rx_valid_out,
    output wire        rx_code_err,
    output wire        rx_disp_err,

    // Serial I/O
    output wire        tx_serial_out,
    input  wire        rx_serial_in,

    // Control and status (par_clk domain)
    input  wire        loopback_en,
    output wire        rx_aligned,
    output wire        cdr_locked,
    output wire [7:0]  cdr_phase_err,

    // PRBS test mode (par_clk domain)
    input  wire        prbs_gen_en,
    input  wire        prbs_chk_en,
    output wire        prbs_sync,
    output wire [15:0] prbs_err_cnt
);

    // ========================================================================
    // Internal wires — TX path (par_clk / bit_clk domain)
    // ========================================================================
    wire [9:0] enc_data;
    wire       enc_valid;
    wire [7:0] prbs_gen_data;

    wire [7:0] tx_data_mux = prbs_gen_en ? prbs_gen_data : tx_data_in;
    wire       tx_k_mux    = prbs_gen_en ? 1'b0 : tx_k_in;
    wire       tx_en_mux   = prbs_gen_en ? 1'b1 : tx_valid_in;

    assign tx_ready = 1'b1;

    // ========================================================================
    // Internal wires — RX path (sample_clk domain)
    // ========================================================================
    wire       rx_serial_mux;
    wire       cdr_data_out, cdr_data_valid;
    wire       cdr_locked_s;        // sample_clk domain
    wire [7:0] cdr_phase_err_s;
    wire [9:0] deser_data;
    wire       deser_valid;
    wire       wa_bit_slip, wa_valid;
    wire       rx_aligned_s;        // sample_clk domain
    wire [9:0] wa_data;

    // Decoder outputs (sample_clk domain, before CDC)
    wire [7:0] dec_data_s;
    wire       dec_k_s;
    wire       dec_valid_s;
    wire       dec_code_err_s;
    wire       dec_disp_err_s;

    // ========================================================================
    // PRBS Generator (par_clk domain)
    // ========================================================================
    prbs7_gen_check u_prbs_gen (
        .clk       (par_clk),
        .rst_n     (rst_n),
        .enable    (prbs_gen_en),
        .mode      (1'b0),
        .data_in   (8'b0),
        .data_out  (prbs_gen_data),
        .sync      (),
        .err_count ()
    );

    // ========================================================================
    // TX Path
    // ========================================================================
    encoder_8b10b u_encoder (
        .clk       (par_clk),
        .rst_n     (rst_n),
        .data_in   (tx_data_mux),
        .k_in      (tx_k_mux),
        .enable    (tx_en_mux),
        .data_out  (enc_data),
        .valid_out (enc_valid),
        .rd_out    (),
        .err_out   ()
    );

    serializer_10to1 u_serializer (
        .bit_clk    (bit_clk),
        .rst_n      (rst_n),
        .data_in    (enc_data),
        .load       (enc_valid),
        .serial_out (tx_serial_out),
        .load_req   ()
    );

    // ========================================================================
    // Loopback Mux
    // ========================================================================
    assign rx_serial_mux = loopback_en ? tx_serial_out : rx_serial_in;

    // ========================================================================
    // RX Path (all in sample_clk domain)
    // ========================================================================
    oversampling_cdr u_cdr (
        .sample_clk (sample_clk),
        .rst_n      (rst_n),
        .serial_in  (rx_serial_mux),
        .data_out   (cdr_data_out),
        .data_valid (cdr_data_valid),
        .phase_err  (cdr_phase_err_s),
        .locked     (cdr_locked_s)
    );

    deserializer_1to10 u_deserializer (
        .clk        (sample_clk),
        .rst_n      (rst_n),
        .serial_in  (cdr_data_out),
        .data_en    (cdr_data_valid),
        .bit_slip   (wa_bit_slip),
        .data_out   (deser_data),
        .valid_out  (deser_valid)
    );

    word_aligner u_word_aligner (
        .clk          (sample_clk),
        .rst_n        (rst_n),
        .data_in      (deser_data),
        .data_valid   (deser_valid),
        .code_err     (dec_code_err_s),
        .bit_slip     (wa_bit_slip),
        .data_out     (wa_data),
        .valid_out    (wa_valid),
        .aligned      (rx_aligned_s),
        .comma_detect ()
    );

    decoder_8b10b u_decoder (
        .clk       (sample_clk),
        .rst_n     (rst_n),
        .data_in   (wa_data),
        .enable    (wa_valid),
        .data_out  (dec_data_s),
        .k_out     (dec_k_s),
        .valid_out (dec_valid_s),
        .code_err  (dec_code_err_s),
        .disp_err  (dec_disp_err_s)
    );

    // ========================================================================
    // CDC: RX data from sample_clk → par_clk (Async FIFO)
    // ========================================================================
    // Pack decoder outputs into a single bus for the FIFO
    // {disp_err, code_err, k_out, data_out} = 11 bits
    localparam FIFO_W = 11;
    wire [FIFO_W-1:0] fifo_wr_data = {dec_disp_err_s, dec_code_err_s, dec_k_s, dec_data_s};
    wire [FIFO_W-1:0] fifo_rd_data;
    wire               fifo_empty;
    wire               fifo_full;
    wire               fifo_half;

    // ------------------------------------------------------------------
    // ELASTIC BUFFER / CLOCK COMPENSATION (PCIe-SKP / UCIe style):
    // When TX runs faster than our par_clk (ppm offset), the FIFO slowly
    // fills. Real links solve this by DELETING idle symbols: K28.5 idles
    // carry no payload, so when the buffer is half full we simply don't
    // write them. TX guarantees periodic idles, so occupancy is bounded
    // for any bounded ppm offset. (Add idle INSERTION on the read side
    // if the consumer cannot tolerate gaps.)
    // ------------------------------------------------------------------
    wire skip_idle = dec_k_s & fifo_half;

    cdc_fifo #(
        .DATA_W (FIFO_W),
        .DEPTH  (4),
        .ADDR_W (2)
    ) u_cdc_fifo (
        .wr_clk   (sample_clk),
        .wr_rst_n (rst_n),
        .wr_en    (dec_valid_s & ~fifo_full & ~skip_idle),
        .wr_data  (fifo_wr_data),
        .wr_full  (fifo_full),
        .wr_half  (fifo_half),

        .rd_clk   (par_clk),
        .rd_rst_n (rst_n),
        .rd_en    (~fifo_empty),
        .rd_data  (fifo_rd_data),
        .rd_empty (fifo_empty)
    );

    // Unpack FIFO output
    assign rx_data_out  = fifo_rd_data[7:0];
    assign rx_k_out     = fifo_rd_data[8];
    assign rx_code_err  = fifo_rd_data[9]  & ~fifo_empty;
    assign rx_disp_err  = fifo_rd_data[10] & ~fifo_empty;
    assign rx_valid_out = ~fifo_empty;

    // ========================================================================
    // CDC: Status signals from sample_clk → par_clk (2-FF sync)
    // ========================================================================
    cdc_sync u_sync_aligned (
        .clk   (par_clk),
        .rst_n (rst_n),
        .d     (rx_aligned_s),
        .q     (rx_aligned)
    );

    cdc_sync u_sync_locked (
        .clk   (par_clk),
        .rst_n (rst_n),
        .d     (cdr_locked_s),
        .q     (cdr_locked)
    );

    // Phase error is slow-changing, safe to sample with 2-FF per bit
    genvar gi;
    generate
        for (gi = 0; gi < 8; gi = gi + 1) begin : gen_phase_sync
            cdc_sync u_sync_phase (
                .clk   (par_clk),
                .rst_n (rst_n),
                .d     (cdr_phase_err_s[gi]),
                .q     (cdr_phase_err[gi])
            );
        end
    endgenerate

    // ========================================================================
    // PRBS Checker (par_clk domain — reads from CDC FIFO output)
    // ========================================================================
    prbs7_gen_check u_prbs_check (
        .clk       (par_clk),
        .rst_n     (rst_n),
        .enable    (prbs_chk_en & rx_valid_out & ~rx_k_out),
        .mode      (1'b1),
        .data_in   (rx_data_out),
        .data_out  (),
        .sync      (prbs_sync),
        .err_count (prbs_err_cnt)
    );

endmodule
/* verilator lint_on PINCONNECTEMPTY */