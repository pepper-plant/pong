//`default_nettype none

// Compares inputs A and B and sets output AeqB on whether they are equal or
// not
module Comparator
  #(parameter WIDTH = 8)
  (input  logic [WIDTH-1:0]  A, B,
   output logic AeqB);

  assign AeqB = A == B;

endmodule: Comparator

// Compares magnitude between inputs A and B, and will either output if A is
// less than, equal to, or greater than B
module MagComp
  #(parameter WIDTH = 8)
  (input  logic [WIDTH-1:0] A, B,
   output logic AltB, AeqB, AgtB);

  assign AltB = A < B;
  assign AeqB = A == B;
  assign AgtB = A > B;

endmodule: MagComp

// Adds inputs A and B with a carry-in and will output a carry-out and sum
module Adder
  #(parameter WIDTH = 8)
  (input  logic [WIDTH-1:0] A, B,
   input  logic cin,
   output logic cout,
   output logic [WIDTH-1:0] sum);

  assign {cout, sum} = A + B + cin;

endmodule: Adder

// Subtracts input B and borrow-in from A and will output a borrow-out and
// difference
module Subtracter
  #(parameter WIDTH = 8)
  (input  logic [WIDTH-1:0] A, B,
   input  logic bin,
   output logic bout,
   output logic [WIDTH-1:0] diff);

  assign {bout, diff} = A - B - bin;

endmodule: Subtracter

// Selects one bit to output from bit-array I based on the bit select S
module Multiplexer
  #(parameter WIDTH = 8)
  (input  logic [WIDTH-1:0] I,
   input  logic [$clog2(WIDTH)-1:0] S,
   output logic Y);

  assign Y = I[S];

endmodule: Multiplexer

// Selects between I0 and I1 to output based on the select line S
module Mux2to1
  #(parameter WIDTH = 8)
  (input  logic [WIDTH-1:0] I0, I1,
   input  logic S,
   output logic [WIDTH-1:0] Y);

  assign Y = (S) ? I1 : I0;

endmodule: Mux2to1

// Decodes input I and will produce a one-hot encoded output if enabled
module Decoder
  #(parameter WIDTH = 8)
  (input  logic [$clog2(WIDTH)-1:0] I,
   input  logic en,
   output logic [WIDTH-1:0] D);

  always_comb begin
    D = 8'd0;
    if (en == 1)
      D[I] = 1;
    else
      D = 8'd0;
  end

endmodule: Decoder

// D flip-flop with async active low reset and preset will store input
// D sync with the clock
module DFlipFlop(
  input  logic D,
  input  logic clock, reset_L, preset_L,
  output logic Q);

  always_ff @(posedge clock, negedge reset_L, negedge preset_L) begin
    if (~reset_L && ~preset_L)
      Q <= 'X;
    else if (~reset_L)
      Q <= '0;
    else if (~preset_L)
      Q <= '1;
    else
      Q <= D;
  end

endmodule: DFlipFlop

// Stores an a bit-arrray value with enable having priority over clear
module Register
  #(parameter WIDTH = 8)
  (input  logic clock,
   input  logic en, clear,
   input  logic [WIDTH-1:0] D,
   output logic [WIDTH-1:0] Q);

  always_ff @(posedge clock) begin
    if (en)
      Q <= D;
    else if (clear)
      Q <= '0;
  end

endmodule: Register

// Counts up or down from a loaded value with clear having priority over load
// and load having priority over enable
module Counter
  #(parameter WIDTH = 8)
  (input  logic clock,
   input  logic en, clear, load, up,
   input  logic [WIDTH-1:0] D,
   output logic [WIDTH-1:0] Q);

  always_ff @(posedge clock) begin
    if (clear)
      Q <= '0;
    else if (load)
      Q <= D;
    else if (en && up)
      Q <= Q + 1;
    else if (en && ~up)
      Q <= Q - 1;
  end

endmodule: Counter

// Takes in serial inputs and provides a parallel output based on the input
// controlling which way the shift is
module ShiftRegisterSIPO
  #(parameter WIDTH = 8)
  (input  logic clock,
   input  logic en, left, serial,
   output logic [WIDTH-1:0] Q);

  always_ff @(posedge clock) begin
    if (en && left)
      Q <= {Q[WIDTH-2:0], serial};
    else if (en && ~left)
      Q <= {serial, Q[WIDTH-1:1]};
  end

endmodule: ShiftRegisterSIPO

// Takes in a parallel input and provides a parallel output based on the input
// controlling which way the shift is
module ShiftRegisterPIPO
  #(parameter WIDTH = 8)
  (input  logic clock,
   input  logic en, left, load,
   input  logic [WIDTH-1:0] D,
   output logic [WIDTH-1:0] Q);

  always_ff @(posedge clock) begin
    if (load)
      Q <= D;
    else if (en && left)
      Q <= Q << 1;
    else if (en && ~left)
      Q <= Q >> 1;
  end

endmodule: ShiftRegisterPIPO

// Shifts an inputted bit-array left by an inputted amount
module BarrelShiftRegister
  #(parameter WIDTH = 8)
  (input  logic clock,
   input  logic en, load,
   input  logic [1:0] by,
   input  logic [WIDTH-1:0] D,
   output logic [WIDTH-1:0] Q);

  always_ff @(posedge clock) begin
    if (load)
      Q <= D;
    else if (en)
      Q <= Q << (by);
  end

endmodule: BarrelShiftRegister

// Synchronizes async inputs to prevent glitches caused by metastability
module Synchronizer(
  input  logic clock,
  input  logic async,
  output logic sync);

  logic temp;

  DFlipFlop ff0 (.D(async), .Q(temp), .reset_L(1'b1), .preset_L(1'b1), .*);
  DFlipFlop ff1 (.D(temp), .Q(sync), .reset_L(1'b1), .preset_L(1'b1), .*);

endmodule: Synchronizer

// Reads or drives data using a tri-state driver depending on the enable input
module BusDriver
  #(parameter WIDTH = 8)
  (input  logic en,
   input  logic [WIDTH-1:0] data,
   output logic [WIDTH-1:0] buff,
   inout  tri   [WIDTH-1:0] bus);

  assign buff = bus;
  assign bus = (en) ? data : 'z;

endmodule: BusDriver

// Allows reading from or writing to memory at the specified input address
module Memory
  #(parameter DW = 16,
              AW = 4)
  (input  logic clock,
   input  logic re, we,
   input  logic [AW-1:0] addr,
   output logic [DW-1:0] data);

  logic [DW-1:0] M[2**AW];
  logic [DW-1:0] rData;

  assign data = (re) ? rData : 'z;

  always_ff @(posedge clock) begin
    if (we)
      M[addr] <= data;
  end

  always_comb begin
    rData = M[addr];
  end

endmodule: Memory

// Checks if the inputted value is less than or equal to the high and greater
// than or equal to the low
module RangeCheck
  #(parameter WIDTH = 8)
  (input  logic [WIDTH-1:0] val,
   input  logic [WIDTH-1:0] high, low,
   output logic is_between);

  assign is_between = (val <= high) & (val >= low);

endmodule: RangeCheck

// Checks if the inputted value is greater than or equal to the low and less
// than or equal to the low + delta
module OffsetCheck
  #(parameter WIDTH = 8)
  (input  logic [WIDTH-1:0] val,
   input  logic [WIDTH-1:0] delta, low,
   output logic is_between);

  logic [WIDTH-1:0] high;
  logic coutHigh;

  Adder #(WIDTH) add (.A(low),
                      .B(delta),
                      .cin('0),
                      .cout(coutHigh),
                      .sum(high));

  RangeCheck #(WIDTH) range (.*);

endmodule: OffsetCheck
