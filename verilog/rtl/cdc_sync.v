// ============================================================================
// 2-FF Synchronizer
// ============================================================================
// Synchronizes a single-bit signal from one clock domain to another.
// Two flip-flop stages reduce metastability probability to negligible levels.
//
// For multi-bit buses, use cdc_fifo instead.
// ============================================================================

module cdc_sync #(
    parameter STAGES = 2   // Number of synchronizer stages (2 or 3)
)(
    input  wire clk,
    input  wire rst_n,
    input  wire d,
    output wire q
);

    reg [STAGES-1:0] sync_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            sync_reg <= {STAGES{1'b0}};
        else
            sync_reg <= {sync_reg[STAGES-2:0], d};
    end

    assign q = sync_reg[STAGES-1];

endmodule
