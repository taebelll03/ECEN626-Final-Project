Tae Bell
Electronic Design Automation
README (Final Project)
This repository contains the complete RTL-to-GDSII physical design of a real-time Sobel edge-detection computer vision system (lane) targeting the open-source SkyWater 130 nm (`sky130_fd_sc_hd`) Process Design Kit (PDK). Originally written in VHDL for an FPGA with Intel altera_mf megafunction.
The lane design processes 24-bit RGB streaming video at one pixel per clock cycle
The top-level lane entity has 61 total I/O ports (clk, reset, vs_in, hs_in, de_in, r_in[7:0], g_in[7:0], b_in[7:0], vs_out, hs_out, de_out, r_out[7:0], g_out[7:0], and b_out[7:0]) and instantiates five sub-blocks:

lane_sync (control): Delays vs_in, hs_in, and de_in through a 7-stage shift register (lane_sync_7) so output sync pulses align with processed pixels.
lane_linemem (mem_0, mem_1): Two 64-word x 24-bit synchronous scanline buffers that build a 3-pixel vertical column (tap0, tap1, tap2) on every clock cycle.
lane_sobel (sobel): Registers three vertical columns to maintain a 3 x 3 pixel window (p00–p22), converts RGB inputs to grayscale luminance, and applies edge thresholding.
lane_g_matrix (g_x, g_y): Computes vertical and horizontal 3 x 3 Sobel gradients, squares both components, and normalizes into a 13-bit ROM address.
lane_g_root_IP (square_root)

Physical Implementation & Signoff Results
Target Clock Period: 20.0 ns (50.0 MHz), FP_CORE_UTIL = 30%, PL_TARGET_DENSITY_PCT = 40%
Die Dimensions: 816.88 x 827.60 um, 676,049.89 um^2 (0.676 mm^2) total die footprint 
Core Dimensions: 805.46 x 805.12 um, 648,491.96 um^2 active core area
Total Placed Instances: 139,315, 29,902 active standard cells, 109,413 fill cells
Sequential Flip-Flops: 3,566, Line buffers 3 x 3 pixel window, pipeline registers
Clock & Timing Buffers: 669 CTS / 8,583 repair, 626 clock buffers, 43 clock inverters, 3,228 hold buffers
Post-Route Core Utilization: 41.16%, increased from 30% initial floorplan target after hold fix and CTS
Total Power: (nom_tt_025C_1v80) 165.44 mW
Detailed Routing: (TritonRoute), 0 DRC errors, 0 Magic / KLayout DRC errors, 0 Netgen LVS0 errors
0 Antenna Violations, 27 antenna diodes inserted (47 antenna cells total) 

Caravel Integration
The lane design would occupy around 6.6% of the Caravel user_project_wrapper area.
Clock & Reset: clk connects to user_clock2 (50 MHz) or wb_clk_i via a Wishbone-controlled clock mux (CTRL_REG[2]); reset connects to wb_rst_i, CTRL_REG[0].
GPIO: (io_in[26:0] & io_out[37:27]): io_in[26:0] (io_oeb = 1) streams vs_in, hs_in, de_in, and r/g/b_in[7:0] at full clock rate; io_out[37:27] (io_oeb = 0`) outputs vs_out, hs_out, de_out, and the 8-bit Sobel edge channel r_out[7:0].
Wishbone: Provides CTRL_REG (soft reset, input stimulus mux, clock select, bypass mode), WB_PIXEL_IN, WB_PIXEL_OUT ( 24-bit RGB and sync readback), and STATUS_REG (frame and scanline counters and user_irq[0], end-of-frame interrupt).
Logic Analyzer (la_data_out[57:0] / la_data_in[26:0]): Mirrors all 27 inputs and 27 outputs for cycle-accurate post-silicon debug


PDK & Tool Versions Used
PDK: SkyWater 130 nm (sky130A variant with the sky130_fd_sc_hd high-density standard-cell library)
RTL-to-GDSII Flow: LibreLane 3.0.4
RTL Synthesis & Elaboration: Yosys with the GHDL VHDL-2008 front-end plugin
Floorplanning, Placement, CTS, Routing and STA: OpenROAD
Physical Verification & Layout Inspection: Magic VLSI (DRC and SPICE extraction), KLayout 0.30.7 (DRC, XOR verification, and GDSII viewing), and Netgen (Layout-Versus-Schematic verification)


Synthesize VHDL-2008 RTL to Gate-Level Verilog (Yosys + GHDL):
cd vhdl_raw
yosys -m ghdl -p "ghdl --std=08 lane_sync.vhd lane_linemem.vhd lane_sobel.vhd \
  lane_g_matrix.vhd lane_g_root_IP.vhd lane.vhd -e lane; \
  hierarchy -top lane; proc; opt; memory; opt; techmap; opt; \
  write_verilog -noattr ../src/lane_synth.v"

Run RTL-to-GDSII Implementation (LibreLane):
librelane config.json

Final Commit Hash
bc9664df94928cf169dce79c30487944b5c037d7
