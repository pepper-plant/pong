`default_nettype none

// Tests Comparator module in components.sv
module Comparator_test();
  logic [1:0] A, B;
  logic AeqB;

  Comparator #(2) dut (.*);

  initial begin
    $monitor($time,,
             "A=%b, B=%b, AeqB=%b", A, B, AeqB);

    for (int i = 0; i < 4; i++) begin
      for (int j = 0; j < 4; j++) begin
        A = i;
        B = j;
        #10;
      end
    end

    $finish;
  end

endmodule: Comparator_test;

// Tests MagComp module in components.sv
module MagComp_test();
  logic [1:0] A, B;
  logic AltB, AeqB, AgtB;

  MagComp #(2) dut (.*);

  initial begin
    $monitor($time,,
             "A=%b, B=%b, AltB=%b, AeqB=%b, AgtB=%b", A, B, AltB, AeqB, AgtB);

    for (int i = 0; i < 4; i++) begin
      for (int j = 0; j < 4; j++) begin
        A = i;
        B = j;
        #10;
      end
    end

    $finish;
  end

endmodule: MagComp_test

// Tests Adder module in components.sv
module Adder_test();
  logic [2:0] A, B;
  logic cin;
  logic cout;
  logic [2:0] sum;

  Adder #(3) dut (.*);

  initial begin
    $monitor($time,,
             "A=%3b, B=%3b, cin=%b, cout=%b, sum=%3b", A, B, cin, cout, sum);

    cin = 1'b0;
    for (int i = 0; i < 8; i++) begin
      for (int j = i; j < 8; j++) begin
        A = i;
        B = j;
        #10;
      end
    end

    cin = 1'b1;
    for (int i = 0; i < 8; i++) begin
      for (int j = i; j < 8; j++) begin
        A = i;
        B = j;
        #10;
      end
    end

    $finish;
  end

endmodule: Adder_test

// Tests Subtracter module in components.sv
module Subtracter_test();
  logic [2:0] A, B;
  logic bin;
  logic bout;
  logic [2:0] diff;

  Subtracter #(3) dut (.*);

  initial begin
    $monitor($time,,
             "A=%3b, B=%3b, bin=%b, bout=%b, diff=%3b", A, B, bin, bout, diff);

    bin = 1'b0;
    for (int i = 0; i < 8; i++) begin
      for (int j = i; j < 8; j++) begin
        B = i;
        A = j;
        #10;
      end
    end

    bin = 1'b1;
    for (int i = 0; i < 8; i++) begin
      for (int j = i; j < 8; j++) begin
        B = i;
        A = j;
        #10;
      end
    end

    $finish;
  end

endmodule: Subtracter_test

// Tests Multiplexer module in components.sv
module Multiplexer_test();
  logic [7:0] I;
  logic [2:0] S;
  logic Y;

  Multiplexer dut (.*);

  initial begin
    $monitor($time,,
      "I = %8b, S = %d, Y = %b", I, S, Y);
        I = 8'b1001_0101;

    for (int i = 0; i < 8; i++) begin
      S = i;
      #10;
    end
    $finish;
  end

endmodule: Multiplexer_test

// Tests Mux2to1 module in components.sv
module Mux2to1_test();
  logic [7:0] I0, I1, Y;
  logic S;

  Mux2to1 dut (.*);

  initial begin
    $monitor($time,,
      "I0 = %8b, I1 = %8b, S = %b, Y = %8b", I0, I1, S, Y);
        I0 = 8'b1000_1101;
        I1 = 8'b0010_1100;
        S = 0;

    #10 S = 1;
  end

endmodule: Mux2to1_test

// Tests Decoder module in components.sv
module Decoder_test();
  logic en;
  logic [2:0] I;
  logic [7:0] D;

  Decoder dut (.*);

  initial begin
    $monitor($time,,
      "I2 = %b, I1 = %b, I0 = %b, en = %b, D = %8b",
      I[2], I[1], I[0], en, D);
        en = 1;

    for (int i = 0; i < 8; i++) begin
      I = i;
      #10;
    end
    en = 0;

    #10 $finish;
  end

endmodule: Decoder_test

// Tests DFlipFlop module in components.sv
module DFlipFlop_test();
  logic D;
  logic clock, reset_L, preset_L;
  logic Q;

  DFlipFlop dut (.*);

  initial begin
    clock = 0;
    forever #5 clock = ~clock;
  end

  initial begin
    $monitor($time,,
             "D=%b, reset_L=%b, preset_L=%b, Q=%b", D, reset_L, preset_L, Q);

    reset_L = 0;
    preset_L = 0;
    #10 reset_L = 1;
    preset_L = 1;

    D <= 1;
    @ (posedge clock);
    D <= 0;
    @ (posedge clock);
    #5 preset_L <= 0;
    #5 preset_L <= 1;
    #5 D <= 0;
    @ (posedge clock);
    D <= 1;
    @ (posedge clock);
    #5 reset_L = 0;
    #5 reset_L = 1;

    $finish;
  end

endmodule: DFlipFlop_test

// Tests Register module in components.sv
module Register_test();
  logic clock;
  logic en, clear;
  logic [3:0] D, Q;

  Register #(4) dut (.*);

  initial begin
    clock = 0;
    forever #5 clock = ~clock;
  end

  initial begin
    $monitor($time,,
             "D=%4b, en=%b, clear=%b, Q=%4b", D, en, clear, Q);

    en <= 1;
    clear <= 0;
    D <= 4'b0110;
    @ (posedge clock);
    D <= 4'b0010;
    @ (posedge clock);
    D <= 4'b1100;
    @ (posedge clock);
    clear <= 1;
    @ (posedge clock);
    en <= 0;
    @ (posedge clock);
    clear <= 0;
    D <= 1010;
    @ (posedge clock);

    $finish;
  end

endmodule: Register_test

// Tests Counter module in components.sv
module Counter_test();
  logic clock;
  logic en, clear, load, up;
  logic [3:0] D, Q;

  Counter #(4) dut (.*);

  initial begin
    clock = 0;
    forever #5 clock = ~clock;
  end

  initial begin
    $monitor($time,,
             "en=%b, clear=%b, load=%b, up=%b, D=%d, Q=%d",
              en, clear, load, up, D, Q);

    load <= 1;
    clear <= 0;
    en <= 1;
    up <= 1;
    D = 4'd2;
    @ (posedge clock);
    load <= 0;
    @ (posedge clock);
    @ (posedge clock);
    @ (posedge clock);
    @ (posedge clock);
    @ (posedge clock);
    @ (posedge clock);
    up <= 0;
    @ (posedge clock);
    @ (posedge clock);
    @ (posedge clock);
    clear <= 1;
    @ (posedge clock);
    load <= 1;
    @ (posedge clock);

    $finish;
  end

endmodule: Counter_test

// Tests ShiftRegisterSIPO module in components.sv
module ShiftRegisterSIPO_test();
  logic clock;
  logic en, left, serial;
  logic [7:0] Q;

  ShiftRegisterSIPO dut (.*);

  initial begin
    clock = 0;
    forever #5 clock = ~ clock;
  end

  initial begin
    $monitor($time,,
             "en=%b, left=&b, serial=%b, Q=%4b", en, left, serial, Q);

    serial <= 1;
    left <= 1;
    en <= 1;
    @ (posedge clock);
    @ (posedge clock);
    @ (posedge clock);
    serial <= 0;
    @ (posedge clock);
    @ (posedge clock);
    left <= 0;
    serial <= 1;
    @ (posedge clock);
    @ (posedge clock);
    serial <= 0;
    @ (posedge clock);
    @ (posedge clock);
    en <= 0;
    serial <= 1;
    @ (posedge clock);
    @ (posedge clock);

    $finish;
  end

endmodule: ShiftRegisterSIPO_test

// Tests ShiftRegisterPIPO module in components.sv
module ShiftRegisterPIPO_test();
  logic [7:0] D, Q;
  logic clock, en, left, load;

  ShiftRegisterPIPO dut (.*);

  initial begin
    clock = 0;
    forever #5 clock = ~clock;
  end

  initial begin
    $monitor($time,,
             "en=%b, left=%b, load=%b, D=%8b, Q=%8b", en, left, load, D, Q);

    en <= 1;
    left <= 1;
    load <= 1;
    D = 8'b10101010;
    @ (posedge clock);
    load <= 0;
    @ (posedge clock);
    @ (posedge clock);
    @ (posedge clock);
    @ (posedge clock);
    left <= 0;
    @ (posedge clock);
    @ (posedge clock);
    @ (posedge clock);
    @ (posedge clock);
    en <= 0;
    @ (posedge clock);
    @ (posedge clock);

    $finish;
  end

endmodule: ShiftRegisterPIPO_test

// Tests BarrelShiftRegister module in components.sv
module BarrelShiftRegister_test();
  logic [7:0] D, Q;
  logic [1:0] by;
  logic clock, en, load;

  BarrelShiftRegister dut (.*);

  initial begin
    $monitor($time,,
      "D=%8b,  en=%b, load%b, by=%d, Q=%8b", D, en, load, by, Q);

    D <= 8'b0000_0101;
    en <= 1;
    load <= 1;
    by <= 2'd1;
    @ (posedge clock);
    load <= 0;
    @ (posedge clock);
    @ (posedge clock);
    by <= 2'd2;
    @ (posedge clock);
    by <= 2'd3;
    @ (posedge clock);
    en <= 0;
    @ (posedge clock);
    @ (posedge clock);

    $finish;
  end

endmodule: BarrelShiftRegister_test

// Tests Memory module in components.sv
module Memory_test();
  logic clock, re, we;
  logic [7:0] addr;
  tri [2:0] data;
  logic [2:0] bData, buff;

  Memory #(.AW(8), .DW(3)) mem (.*);
  BusDriver #(3) driver (.data(bData), .en(we), .bus(data), .*);

  initial begin
    clock = 0;
    forever #5 clock = ~clock;
  end

  initial begin
    $monitor($time,,
             "re=%b, we=%b, addr=%d, data=%d", re, we, addr, data);

    addr <= 8'd26;
    we <= 0;
    re <= 1;
    bData <= 3'd5;
    @ (posedge clock);
    addr <= 8'd14;
    @ (posedge clock);
    we <= 1;
    re <= 0;
    @ (posedge clock);
    addr <= 8'd26;
    bData <= 8'd2;
    @ (posedge clock);
    @ (posedge clock);
    @ (posedge clock);

    $finish;

  end

endmodule: Memory_test

// Tests RangeCheck module in components.sv
module RangeCheck_test();
  logic [7:0] val;
  logic [7:0] high, low;
  logic is_between;

  RangeCheck dut (.*);

  initial begin
    $monitor($time,,
             "[%d, %d], val=%d, is_between=%b",
             low, high, val, is_between);

    high = 8'd20;
    low = 8'd10;
    val = 8'd15;
    #10;
    val = 8'd12;
    #10;
    val = 8'd8;
    #10;
    low = 8'd0;
    #10;
    high = 8'd5;
    #10;
    $finish;
  end

endmodule: RangeCheck_test

// Tests OfsetCheck module in components.sv
module OffsetCheck_test();
  logic [7:0] val;
  logic [7:0] delta, low;
  logic is_between;

  OffsetCheck dut (.*);

  initial begin
    $monitor($time,,
             "[%d, %d], val=%d, is_between=%b",
             low, low+delta, val, is_between);

    delta = 8'd10;
    low = 8'd10;
    val = 8'd15;
    #10;
    val = 8'd12;
    #10;
    low = 8'd1;
    #10;
    val = 8'd8;
    #10;
    delta = 8'd5;
    #10;
    $finish;
  end

endmodule: OffsetCheck_test
