# =============================================================================
# lvs_top.tcl -- top-level mixed-signal LVS (run: netgen -batch source lvs_top.tcl)
# -----------------------------------------------------------------------------
# Layout side : spice extracted from the assembled top cell in Magic
#                 (in mag/:  extract all ; ext2spice lvs ; ext2spice
#                  -> produces mag/tt_um_serdes_ephotonics.spice)
# Source side : src/project.v  (assembly intent)
#             + verilog/gl/serdes_digital_lvs.v      (hardened macro, gate level)
#             + analog LVS archives (the _lvs flavors -- naming convention pays)
#
# Run from the repo's  lvs/  directory (create it: mkdir -p lvs), or adjust
# the relative paths below.
# =============================================================================

set layout [readnet spice ../mag/tt_um_serdes_ephotonics.spice]

set source [readnet verilog ../verilog/gl/serdes_digital_lvs.v]
readnet spice ../../serdes_sky130/serdes/tx_driver/magic/tx_driver_lvs.spice $source
readnet spice ../../serdes_sky130/serdes/rx_frontend/magic/rx_frontend_lvs.spice $source
readnet verilog project_lvs.v $source

lvs "$layout tt_um_serdes_ephotonics" "$source tt_um_serdes_ephotonics" \
    $::env(PDK_ROOT)/sky130A/libs.tech/netgen/sky130A_setup.tcl lvs_top_report.out

# expected verdict, same sentence as always: Circuits match uniquely.