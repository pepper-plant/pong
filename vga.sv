//`default_nettype none

// Performs synchronization for timing of the VGA display providing the
// horizontal and vertical sync signals
module vga
  (input  logic clk_40MHz, reset,
   output logic HS, VS, blank,
   output logic [9:0] row, col);    
   
  logic [10:0] h_count; // Needs 11 bits for 0-1055
  logic [9:0]  v_count; // Needs 10 bits for 0-627


  logic h_count_reset;
  logic v_count_reset;
  logic is_h_display;
  logic is_v_display;
  logic is_hs_pulse;
  logic is_vs_pulse;


  // Horizontal Counter
  // This counter increments on every clock cycle.
  
  // Check if the counter reached 1055
  Comparator #(.WIDTH(11)) h_comp (
    .A(h_count),
    .B(11'd1055),
    .AeqB(h_count_reset)
  );


  // Instantiate the counter
  Counter #(.WIDTH(11)) h_counter_inst (
    .en(1'b1), // Always enabled
    .clear(reset | h_count_reset), // Reset on global reset or end of line
    .load(1'b0),
    .up(1'b1),
    .D('0),
    .clock(clk_40MHz),
    .Q(h_count)
  );


  // Vertical Counter
  // This counter increments only once per line (when h_count_reset)
  
  // Check if the counter reached 627
  Comparator #(.WIDTH(10)) v_comp (
    .A(v_count),
    .B(10'd627),
    .AeqB(v_count_reset)
  );


  // Instantiate the counter
  Counter #(.WIDTH(10)) v_counter_inst (
    .en(h_count_reset), // Only enable when a horizontal line finishes
    .clear(reset | v_count_reset), // Reset on global reset or end of frame
    .load(1'b0),
    .up(1'b1),
    .D('0),
    .clock(clk_40MHz),
    .Q(v_count)
  );


  // Output Logic
  // HS is low during the pulse time (h_count 0-127)
  RangeCheck #(.WIDTH(11)) hs_range (
    .val(h_count),
    .low(11'd0),
    .high(11'd127),
    .is_between(is_hs_pulse)
  );
  assign HS = ~is_hs_pulse;


  // is_h_display is high during display time (h_count 216 to 1015)
  OffsetCheck #(.WIDTH(11)) h_disp_check (
    .val(h_count),
    .low(11'd216),
    .delta(11'd799), // checks 216 to 216+799=1015
    .is_between(is_h_display)
  );
   
  Subtracter #(.WIDTH(11)) col_sub (
    .bin(1'b0),
    .A(h_count),
    .B(11'd216),
    .bout(),
    .diff(col)
  );


  // VS is low during the pulse time (v_count 0-3)
  RangeCheck #(.WIDTH(10)) vs_range (
    .val(v_count),
    .low(10'd0),
    .high(10'd3),
    .is_between(is_vs_pulse)
  );
  assign VS = ~is_vs_pulse;
   
  // is_v_display is high during display time (v_count 27 to 626)
  OffsetCheck #(.WIDTH(10)) v_disp_check (
    .val(v_count),
    .low(10'd27),
    .delta(10'd599), // checks 27 to 27+599=626
    .is_between(is_v_display)
  );


  Subtracter #(.WIDTH(10)) row_sub (
    .bin(1'b0),
    .A(v_count),
    .B(10'd27),
    .bout(),
    .diff(row)
  );


  assign blank = ~is_h_display | ~is_v_display;
   
endmodule : vga



/*
 * Color Bar Logic:
 * - Bar 0 (0-99):    Black  (R=0, G=0, B=0)
 * - Bar 1 (100-199): Blue   (R=0, G=0, B=1)
 * - Bar 2 (200-299): Green  (R=0, G=1, B=0)
 * - Bar 3 (300-399): Cyan   (R=0, G=1, B=1)
 * - Bar 4 (400-499): Red    (R=1, G=0, B=0)
 * - Bar 5 (500-599): Purple (R=1, G=0, B=1)
 * - Bar 6 (600-699): Yellow (R=1, G=1, B=0)
 * - Bar 7 (700-799): White  (R=1, G=1, B=1)
 */

 // Generates the color for for each pixel on the VGA display based on the
 // horizonatal and vertical sync signals provided by the vga module
module test_pattern_generator
  (input  logic [9:0] row,
   input  logic [9:0] col,
   output logic [7:0] red, green, blue);


  logic is_bottom_half; // row is 300-599
  logic is_red_on; // col is 400-799


  logic is_green_on_1; // col is 200-399
  logic is_green_on_2; // col is 600-799
  logic is_green_on; // is_green_on_1 OR is_green_on_2


  logic is_blue_on_1; // col is 100-199
  logic is_blue_on_2; // col is 300-399
  logic is_blue_on_3; // col is 500-599
  logic is_blue_on_4; // col is 700-799
  logic is_blue_on; // OR of all four blue checks


  // Check if the row is in the bottom half (300-599)
  RangeCheck #(.WIDTH(10)) bottom_check (
    .val(row),
    .low(10'd300),
    .high(10'd599),
    .is_between(is_bottom_half)
  );


  // Check for red (cols 400-799)
  RangeCheck #(.WIDTH(10)) red_check (
    .val(col),
    .low(10'd400),
    .high(10'd799),
    .is_between(is_red_on)
  );


  // Check for green (cols 200-399 or 600-799)
  RangeCheck #(.WIDTH(10)) green_check_1 (
    .val(col),
    .low(10'd200),
    .high(10'd399),
    .is_between(is_green_on_1)
  );
  RangeCheck #(.WIDTH(10)) green_check_2 (
    .val(col),
    .low(10'd600),
    .high(10'd799),
    .is_between(is_green_on_2)
  );


  // Check for blue (cols 100-199 or 300-399 or 500-599 or 700-799)
  RangeCheck #(.WIDTH(10)) blue_check_1 (
    .val(col),
    .low(10'd100),
    .high(10'd199),
    .is_between(is_blue_on_1)
  );
  RangeCheck #(.WIDTH(10)) blue_check_2 (
    .val(col),
    .low(10'd300),
    .high(10'd399),
    .is_between(is_blue_on_2)
  );
  RangeCheck #(.WIDTH(10)) blue_check_3 (
    .val(col),
    .low(10'd500),
    .high(10'd599),
    .is_between(is_blue_on_3)
  );
  RangeCheck #(.WIDTH(10)) blue_check_4 (
    .val(col),
    .low(10'd700),
    .high(10'd799),
    .is_between(is_blue_on_4)
  );


  assign is_green_on = is_green_on_1 | is_green_on_2;
  assign is_blue_on = is_blue_on_1 | is_blue_on_2 |
                      is_blue_on_3 | is_blue_on_4;


  always_comb begin
    if (is_bottom_half) begin
      red = 8'h00;
      green = 8'h00;
      blue = 8'h00;
    end
    else begin
      red   = is_red_on ? 8'hFF : 8'h00;
      green = is_green_on ? 8'hFF : 8'h00;
      blue  = is_blue_on ? 8'hFF : 8'h00;
    end
  end


endmodule : test_pattern_generator

