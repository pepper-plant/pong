//`default_nettype none

// Chip interface connecting the pong_game module to the FPGA, then connecting
// to the VGA display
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
 logic [7:0] score_left, score_right;


 logic clk_40MHz, clk_200MHz;
 logic locked, reset;


 assign reset = SW[10];


 // clock wizard configured with a 1x and 5x clock
 clk_wiz_0 clk_wiz (
   .clk_out1(clk_40MHz),
   .clk_out2(clk_200MHz),
   .reset,
   .locked(locked),
   .clk_in1(CLOCK_100)
 );


 pong_game pong_inst (
   .clock_40MHz(clk_40MHz),
   .reset_btn(BTN[0]),
   .serve_btn(BTN[3]),
   .hard_btn(BTN[1]),
   .ai_btn(BTN[2]),
   .sw_l_move_en(SW[14]),
   .sw_l_move_dir(SW[15]),
   .sw_r_move_en(SW[1]),
   .sw_r_move_dir(SW[0]),
   .*
 );


 EightSevenSegmentDisplays disp (.reset(BTN[0]),
                                 .HEX7(4'd0),
                                 .HEX6(4'd0),
                                 .HEX5(4'd0),
                                 .HEX4(score_left),
                                 .HEX3(4'd0),
                                 .HEX2(4'd0),
                                 .HEX1(4'd0),
                                 .HEX0(score_right),
                                 .dec_points(8'd0),
                                 .*
 );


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



