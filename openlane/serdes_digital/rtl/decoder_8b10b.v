// ============================================================================
// 8b/10b Decoder
// ============================================================================
// Decodes 10-bit symbols back to 8-bit data + K-character flag.
// Detects code violations and disparity errors.
//
// Inputs:
//   clk        - Parallel clock
//   rst_n      - Active-low reset  
//   data_in    - 10-bit encoded symbol {fghj, abcdei}
//   enable     - Process next symbol when high
//
// Outputs:
//   data_out   - 8-bit decoded data {HGF, EDCBA}
//   k_out      - K-character flag
//   valid_out  - Output valid pulse
//   code_err   - Invalid code (not in table)
//   disp_err   - Running disparity violation
// ============================================================================

module decoder_8b10b (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [9:0]  data_in,
    input  wire        enable,
    output reg  [7:0]  data_out,
    output reg         k_out,
    output reg         valid_out,
    output reg         code_err,
    output reg         disp_err
);

    wire [5:0] abcdei = data_in[5:0];
    wire [3:0] fghj   = data_in[9:6];

    reg [4:0] edcba;
    reg [2:0] hgf;
    reg       k_detected;
    reg       code6_valid, code4_valid;
    reg       rd_reg;  // Running disparity register
    reg       rd_synced;  // RD initialized from first K symbol

    // 6-bit to 5-bit disparity
    reg disp6_pos;  // The received 6b code has positive disparity

    // ========================================================================
    // 6b/5b Decode Table
    // ========================================================================
    always @(*) begin
        code6_valid = 1'b1;
        k_detected  = 1'b0;
        disp6_pos   = 1'b0;
        edcba       = 5'd0;

        casez (abcdei)
            // Check both RD- and RD+ encodings for each value
            6'b100111: begin edcba = 5'd0;  disp6_pos = 1'b1; end
            6'b011000: begin edcba = 5'd0;  disp6_pos = 1'b0; end
            6'b011101: begin edcba = 5'd1;  disp6_pos = 1'b1; end
            6'b100010: begin edcba = 5'd1;  disp6_pos = 1'b0; end
            6'b101101: begin edcba = 5'd2;  disp6_pos = 1'b1; end
            6'b010010: begin edcba = 5'd2;  disp6_pos = 1'b0; end
            6'b110001: begin edcba = 5'd3;  end
            6'b110101: begin edcba = 5'd4;  disp6_pos = 1'b1; end
            6'b001010: begin edcba = 5'd4;  disp6_pos = 1'b0; end
            6'b101001: begin edcba = 5'd5;  end
            6'b011001: begin edcba = 5'd6;  end
            6'b111000: begin edcba = 5'd7;  end
            6'b000111: begin edcba = 5'd7;  end
            6'b111001: begin edcba = 5'd8;  disp6_pos = 1'b1; end
            6'b000110: begin edcba = 5'd8;  disp6_pos = 1'b0; end
            6'b100101: begin edcba = 5'd9;  end
            6'b010101: begin edcba = 5'd10; end
            6'b110100: begin edcba = 5'd11; end
            6'b001101: begin edcba = 5'd12; end
            6'b101100: begin edcba = 5'd13; end
            6'b011100: begin edcba = 5'd14; end
            6'b010111: begin edcba = 5'd15; disp6_pos = 1'b1; end
            6'b101000: begin edcba = 5'd15; disp6_pos = 1'b0; end
            6'b011011: begin edcba = 5'd16; disp6_pos = 1'b1; end
            6'b100100: begin edcba = 5'd16; disp6_pos = 1'b0; end
            6'b100011: begin edcba = 5'd17; end
            6'b010011: begin edcba = 5'd18; end
            6'b110010: begin edcba = 5'd19; end
            6'b001011: begin edcba = 5'd20; end
            6'b101010: begin edcba = 5'd21; end
            6'b011010: begin edcba = 5'd22; end
            6'b111010: begin edcba = 5'd23; disp6_pos = 1'b1; end
            6'b000101: begin edcba = 5'd23; disp6_pos = 1'b0; end
            6'b110011: begin edcba = 5'd24; disp6_pos = 1'b1; end
            6'b001100: begin edcba = 5'd24; disp6_pos = 1'b0; end
            6'b100110: begin edcba = 5'd25; end
            6'b010110: begin edcba = 5'd26; end
            6'b110110: begin edcba = 5'd27; disp6_pos = 1'b1; end
            6'b001001: begin edcba = 5'd27; disp6_pos = 1'b0; end
            6'b001110: begin edcba = 5'd28; end
            6'b101110: begin edcba = 5'd29; disp6_pos = 1'b1; end
            6'b010001: begin edcba = 5'd29; disp6_pos = 1'b0; end
            6'b011110: begin edcba = 5'd30; disp6_pos = 1'b1; end
            6'b100001: begin edcba = 5'd30; disp6_pos = 1'b0; end
            6'b101011: begin edcba = 5'd31; disp6_pos = 1'b1; end
            6'b010100: begin edcba = 5'd31; disp6_pos = 1'b0; end
            // K.28 special encoding
            6'b001111: begin edcba = 5'd28; k_detected = 1'b1; disp6_pos = 1'b1; end
            6'b110000: begin edcba = 5'd28; k_detected = 1'b1; disp6_pos = 1'b0; end
            default:   begin edcba = 5'd0;  code6_valid = 1'b0; end
        endcase
    end

    // ========================================================================
    // 4b/3b Decode Table
    // ========================================================================
    reg disp4_pos;

    // FIX: for K28.y received in the RD+ context (abcdei == 110000),
    // the fghj sub-block is the COMPLEMENT of the RD- pattern, so
    // complement it before the table lookup (else K28.5+ decodes as .2).
    wire [3:0] fghj_lut = (abcdei == 6'b110000) ? ~fghj : fghj;

    always @(*) begin
        code4_valid = 1'b1;
        disp4_pos   = 1'b0;
        hgf         = 3'd0;

        casez (fghj_lut)
            4'b1011: begin hgf = 3'd0; disp4_pos = 1'b1; end
            4'b0100: begin hgf = 3'd0; disp4_pos = 1'b0; end
            4'b1001: begin hgf = 3'd1; end
            4'b0101: begin hgf = 3'd2; end
            4'b1100: begin hgf = 3'd3; end
            4'b0011: begin hgf = 3'd3; end
            4'b1101: begin hgf = 3'd4; disp4_pos = 1'b1; end
            4'b0010: begin hgf = 3'd4; disp4_pos = 1'b0; end
            4'b1010: begin hgf = 3'd5; end
            4'b0110: begin hgf = 3'd6; end
            4'b1110: begin hgf = 3'd7; disp4_pos = 1'b1; end
            4'b0001: begin hgf = 3'd7; disp4_pos = 1'b0; end
            4'b0111: begin hgf = 3'd7; disp4_pos = 1'b1; end  // Alternate .7
            4'b1000: begin hgf = 3'd7; disp4_pos = 1'b0; end  // Alternate .7
            default: begin hgf = 3'd0; code4_valid = 1'b0; end
        endcase
    end

    // ========================================================================
    // Running Disparity Check
    // ========================================================================
    // Count ones in received 6-bit and 4-bit sub-blocks
    /* verilator lint_off WIDTHEXPAND */
    wire [2:0] ones_6 = {2'd0, abcdei[0]} + {2'd0, abcdei[1]} + {2'd0, abcdei[2]} +
                         {2'd0, abcdei[3]} + {2'd0, abcdei[4]} + {2'd0, abcdei[5]};
    wire [2:0] ones_4 = {2'd0, fghj[0]} + {2'd0, fghj[1]} + {2'd0, fghj[2]} + {2'd0, fghj[3]};
    /* verilator lint_on WIDTHEXPAND */

    wire disp6_neutral = (ones_6 == 3'd3);
    wire disp4_neutral = (ones_4 == 3'd2);

    wire rd_after_6 = disp6_neutral ? rd_reg : 
                      (ones_6 > 3'd3) ? 1'b1 : 1'b0;

    wire rd_after_10 = disp4_neutral ? rd_after_6 :
                       (ones_4 > 3'd2) ? 1'b1 : 1'b0;

    // Disparity error: received code disparity conflicts with current RD
    wire disp_error_6 = !disp6_neutral && (rd_reg == disp6_pos);
    // FIX: use ones-count of the actual received fghj (table disp4_pos would
    // be wrong when fghj was complemented for the K28+ lookup)
    wire disp_error_4 = !disp4_neutral && (rd_after_6 == (ones_4 > 3'd2));

    // ========================================================================
    // Output Registration
    // ========================================================================
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            data_out  <= 8'b0;
            k_out     <= 1'b0;
            valid_out <= 1'b0;
            code_err  <= 1'b0;
            disp_err  <= 1'b0;
            rd_reg    <= 1'b0;  // Start with RD-
            rd_synced <= 1'b0;
        end else if (enable) begin
            data_out  <= {hgf, edcba};
            k_out     <= k_detected;
            valid_out <= 1'b1;
            code_err  <= ~(code6_valid & code4_valid);
            // FIX: suppress disparity errors until RD has been initialized
            // from the first comma/K symbol (reset value of rd_reg is a guess)
            disp_err  <= (disp_error_6 | disp_error_4) & rd_synced;
            rd_reg    <= rd_after_10;
            if (k_detected) rd_synced <= 1'b1;
        end else begin
            valid_out <= 1'b0;
            code_err  <= 1'b0;
            disp_err  <= 1'b0;
        end
    end

endmodule