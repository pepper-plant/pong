//`default_nettype none

// Chip interface connecting the vga and test_pattern_generator modules, then
// connecting to the FGPA, then connecting to the VGA display
module ChipInterface
  (input  logic        CLOCK_100,
   input  logic [3:0]  BTN,
   input  logic [15:0] SW,
   output logic [3:0]  D2_AN, D1_AN,
   output logic [7:0]  D2_SEG, D1_SEG,
   output logic        hdmi_clk_n, hdmi_clk_p,
   output logic [2:0]  hdmi_tx_p, hdmi_tx_n);

  logic HS, VS, blank;
  logic [9:0] row, col;
  logic [8:0] red, green, blue;

  logic clk_40MHz, clk_200MHz;
  logic locked, reset;

  assign reset = SW[0];

  // clock wizard configured with a 1x and 5x clock
  clk_wiz_0 clk_wiz (
    .clk_out1(clk_40MHz),
    .clk_out2(clk_200MHz),
    .reset,
    .locked(locked),
    .clk_in1(CLOCK_100)
  );

  vga vga_inst (.*);

  test_pattern_generator gen (.*);

  // Real Digital VGA to HDMI converter
  hdmi_tx_0 vga_to_hdmi (
    // Clocking and Reset
    .pix_clk(clk_40MHz),
    .pix_clkx5(clk_200MHz),
    .pix_clk_locked(locked),

    // Reset is active high
    .rst(reset),

    // Color and Sync Signals
    .red(red),
    .green(green),
    .blue(blue),

    .hsync(HS),
    .vsync(VS),
    .vde(~blank),

    // Differential outputs
    .TMDS_CLK_P(hdmi_clk_p),
    .TMDS_CLK_N(hdmi_clk_n),
    .TMDS_DATA_P(hdmi_tx_p),
    .TMDS_DATA_N(hdmi_tx_n)
  );

endmodule: ChipInterface
