// ============================================================================
// 8b/10b Encoder
// ============================================================================
// Encodes 8-bit data + K-character flag into 10-bit symbols per IEEE 802.3.
// Tracks running disparity (RD) to maintain DC balance.
//
// Inputs:
//   clk        - Parallel clock
//   rst_n      - Active-low reset
//   data_in    - 8-bit input data {HGF, EDCBA} = {[7:5], [4:0]}
//   k_in       - K-character flag (1 = control symbol, 0 = data)
//   enable     - Process next word when high
//
// Outputs:
//   data_out   - 10-bit encoded symbol {fghj, abcdei} = {[9:6], [5:0]}
//   valid_out  - Output valid pulse
//   rd_out     - Current running disparity (0 = RD-, 1 = RD+)
//   err_out    - Invalid K-character requested
// ============================================================================

module encoder_8b10b (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  data_in,
    input  wire        k_in,
    input  wire        enable,
    output reg  [9:0]  data_out,
    output reg         valid_out,
    output reg         rd_out,
    output reg         err_out
);

    // Split input into sub-blocks
    wire [4:0] ei = data_in[4:0];   // EDCBA -> 5b/6b
    wire [2:0] hi = data_in[7:5];   // HGF   -> 3b/4b

    // Internal signals
    reg [5:0] code6_rd_n, code6_rd_p;  // 6-bit codes for RD- and RD+
    reg [3:0] code4_rd_n, code4_rd_p;  // 4-bit codes for RD- and RD+
    reg        disp6_rd_n, disp6_rd_p;  // Disparity of 6-bit code (0=neutral/neg, 1=pos)
    reg        disp4_rd_n, disp4_rd_p;  // Disparity of 4-bit code
    reg        k_err;

    // ========================================================================
    // 5b/6b Encoding Table
    // ========================================================================
    // Each entry: {abcdei} for RD- and RD+
    // Disparity: count of 1s - count of 0s in the sub-block
    //   neutral (0): same code for both RD states
    //   positive: more 1s than 0s
    //   negative: more 0s than 1s
    // RD- column used when current RD is negative
    // RD+ column is complement when disparity != 0

    always @(*) begin
        // Default: assume data character
        k_err = 1'b0;

        case (ei)
            // D.00 - D.31 encoding
            //          RD-        RD+       disp_n disp_p
            5'd0:  begin code6_rd_n = 6'b100111; code6_rd_p = 6'b011000; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd1:  begin code6_rd_n = 6'b011101; code6_rd_p = 6'b100010; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd2:  begin code6_rd_n = 6'b101101; code6_rd_p = 6'b010010; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd3:  begin code6_rd_n = 6'b110001; code6_rd_p = 6'b110001; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd4:  begin code6_rd_n = 6'b110101; code6_rd_p = 6'b001010; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd5:  begin code6_rd_n = 6'b101001; code6_rd_p = 6'b101001; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd6:  begin code6_rd_n = 6'b011001; code6_rd_p = 6'b011001; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd7:  begin code6_rd_n = 6'b111000; code6_rd_p = 6'b000111; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd8:  begin code6_rd_n = 6'b111001; code6_rd_p = 6'b000110; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd9:  begin code6_rd_n = 6'b100101; code6_rd_p = 6'b100101; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd10: begin code6_rd_n = 6'b010101; code6_rd_p = 6'b010101; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd11: begin code6_rd_n = 6'b110100; code6_rd_p = 6'b110100; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd12: begin code6_rd_n = 6'b001101; code6_rd_p = 6'b001101; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd13: begin code6_rd_n = 6'b101100; code6_rd_p = 6'b101100; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd14: begin code6_rd_n = 6'b011100; code6_rd_p = 6'b011100; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd15: begin code6_rd_n = 6'b010111; code6_rd_p = 6'b101000; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd16: begin code6_rd_n = 6'b011011; code6_rd_p = 6'b100100; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd17: begin code6_rd_n = 6'b100011; code6_rd_p = 6'b100011; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd18: begin code6_rd_n = 6'b010011; code6_rd_p = 6'b010011; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd19: begin code6_rd_n = 6'b110010; code6_rd_p = 6'b110010; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd20: begin code6_rd_n = 6'b001011; code6_rd_p = 6'b001011; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd21: begin code6_rd_n = 6'b101010; code6_rd_p = 6'b101010; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd22: begin code6_rd_n = 6'b011010; code6_rd_p = 6'b011010; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd23: begin code6_rd_n = 6'b111010; code6_rd_p = 6'b000101; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd24: begin code6_rd_n = 6'b110011; code6_rd_p = 6'b001100; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd25: begin code6_rd_n = 6'b100110; code6_rd_p = 6'b100110; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd26: begin code6_rd_n = 6'b010110; code6_rd_p = 6'b010110; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd27: begin code6_rd_n = 6'b110110; code6_rd_p = 6'b001001; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd28: begin code6_rd_n = 6'b001110; code6_rd_p = 6'b001110; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
            5'd29: begin code6_rd_n = 6'b101110; code6_rd_p = 6'b010001; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd30: begin code6_rd_n = 6'b011110; code6_rd_p = 6'b100001; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            5'd31: begin code6_rd_n = 6'b101011; code6_rd_p = 6'b010100; disp6_rd_n = 1'b1; disp6_rd_p = 1'b1; end
            default: begin code6_rd_n = 6'b000000; code6_rd_p = 6'b000000; disp6_rd_n = 1'b0; disp6_rd_p = 1'b0; end
        endcase

        // K.28 special case: override 5b/6b for K characters
        if (k_in && ei == 5'd28) begin
            code6_rd_n = 6'b001111;
            code6_rd_p = 6'b110000;
            disp6_rd_n = 1'b1;
            disp6_rd_p = 1'b1;
        end else if (k_in && ei != 5'd28) begin
            // Only K.28.x are valid; K.23, K.27, K.29, K.30 use
            // alternate 5b/6b but for simplicity we flag non-K28 as error
            // except K.23.7, K.27.7, K.29.7, K.30.7
            if (ei != 5'd23 && ei != 5'd27 && ei != 5'd29 && ei != 5'd30)
                k_err = 1'b1;
        end
    end

    // ========================================================================
    // 3b/4b Encoding Table
    // ========================================================================
    always @(*) begin
        case (hi)
            //          RD-        RD+       disp_n disp_p
            3'd0: begin code4_rd_n = 4'b1011; code4_rd_p = 4'b0100; disp4_rd_n = 1'b1; disp4_rd_p = 1'b1; end
            3'd1: begin code4_rd_n = 4'b1001; code4_rd_p = 4'b1001; disp4_rd_n = 1'b0; disp4_rd_p = 1'b0; end
            3'd2: begin code4_rd_n = 4'b0101; code4_rd_p = 4'b0101; disp4_rd_n = 1'b0; disp4_rd_p = 1'b0; end
            3'd3: begin code4_rd_n = 4'b1100; code4_rd_p = 4'b0011; disp4_rd_n = 1'b0; disp4_rd_p = 1'b0; end
            3'd4: begin code4_rd_n = 4'b1101; code4_rd_p = 4'b0010; disp4_rd_n = 1'b1; disp4_rd_p = 1'b1; end
            3'd5: begin code4_rd_n = 4'b1010; code4_rd_p = 4'b1010; disp4_rd_n = 1'b0; disp4_rd_p = 1'b0; end
            3'd6: begin code4_rd_n = 4'b0110; code4_rd_p = 4'b0110; disp4_rd_n = 1'b0; disp4_rd_p = 1'b0; end
            3'd7: begin code4_rd_n = 4'b1110; code4_rd_p = 4'b0001; disp4_rd_n = 1'b1; disp4_rd_p = 1'b1; end
            default: begin code4_rd_n = 4'b0000; code4_rd_p = 4'b0000; disp4_rd_n = 1'b0; disp4_rd_p = 1'b0; end
        endcase

        // FIX: K.x.y control characters use their own 3b/4b table
        // (802.3 Table 36-2). Columns indexed by INTERMEDIATE RD
        // (RD after the 6-bit sub-block): _n = RD-, _p = RD+.
        // y = 0,3,4 happen to match the data table; y = 1,2,5,6
        // must ALTERNATE with RD even though they are neutral codes,
        // and y = 7 always uses the A7 alternate (0111/1000).
        if (k_in) begin
            case (hi)
                3'd1: begin code4_rd_n=4'b0110; code4_rd_p=4'b1001; disp4_rd_n=1'b0; disp4_rd_p=1'b0; end
                3'd2: begin code4_rd_n=4'b1010; code4_rd_p=4'b0101; disp4_rd_n=1'b0; disp4_rd_p=1'b0; end
                3'd5: begin code4_rd_n=4'b0101; code4_rd_p=4'b1010; disp4_rd_n=1'b0; disp4_rd_p=1'b0; end
                3'd6: begin code4_rd_n=4'b1001; code4_rd_p=4'b0110; disp4_rd_n=1'b0; disp4_rd_p=1'b0; end
                3'd7: begin code4_rd_n=4'b0111; code4_rd_p=4'b1000; disp4_rd_n=1'b1; disp4_rd_p=1'b1; end
                default: ; // y=0,3,4: same as data table
            endcase
        end
        // D.x.P7 alternate: used when ei=17,18,20 (RD-) or ei=11,13,14 (RD+)
        // to prevent false comma detection
        if (!k_in && hi == 3'd7) begin
            if ((!rd_out && (ei==5'd17 || ei==5'd18 || ei==5'd20)) ||
                ( rd_out && (ei==5'd11 || ei==5'd13 || ei==5'd14))) begin
                code4_rd_n = 4'b0111;
                code4_rd_p = 4'b1000;
            end
        end
    end

    // ========================================================================
    // Running Disparity Update and Output Registration
    // ========================================================================
    reg [5:0] sel_code6;
    reg [3:0] sel_code4;
    reg       rd_after_6;

    always @(*) begin
        // Select 5b/6b code based on current RD
        if (!rd_out) begin
            sel_code6 = code6_rd_n;
            // RD after 6-bit sub-block
            rd_after_6 = disp6_rd_n ? ~rd_out : rd_out;
        end else begin
            sel_code6 = code6_rd_p;
            rd_after_6 = disp6_rd_p ? ~rd_out : rd_out;
        end

        // Select 3b/4b code based on intermediate RD
        if (!rd_after_6) begin
            sel_code4 = code4_rd_n;
        end else begin
            sel_code4 = code4_rd_p;
        end
    end

    // Compute next RD after full 10-bit symbol
    wire rd_next;
    wire disp4_sel = (!rd_after_6) ? disp4_rd_n : disp4_rd_p;
    assign rd_next = disp4_sel ? ~rd_after_6 : rd_after_6;

    // Register outputs
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data_out  <= 10'b0;
            valid_out <= 1'b0;
            rd_out    <= 1'b0;  // Start with RD-
            err_out   <= 1'b0;
        end else if (enable) begin
            data_out  <= {sel_code4, sel_code6};  // {fghj, abcdei}
            valid_out <= 1'b1;
            rd_out    <= rd_next;
            err_out   <= k_err;
        end else begin
            valid_out <= 1'b0;
            err_out   <= 1'b0;
        end
    end

endmodule