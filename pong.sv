// `default_nettype none

// Paddle module which will give the row and col for the VGA display and
// controls the vertical direction
module paddle
  #(parameter X_POS = 40)
  (input logic clock_40MHz,
   input logic reset,
   input logic update_enable,


   // Player controls
   input logic move_en,
   input logic move_dir_up,
   input logic ai,
   input logic [9:0] ball_y,


   // VGA inputs
   input logic [9:0] row,
   input logic [9:0] col,


   // Outputs
   output logic [9:0] paddle_top_y,
   output logic is_on_me);


  logic [9:0] next_y;
  logic move_up, move_down;


  logic [9:0] y_plus_5, y_minus_5;


  // Add 5 from current Y
  Adder #(.WIDTH(10)) add5 (
    .cin(1'b0), .A(paddle_top_y), .B(10'd5), .cout(), .sum(y_plus_5)
  );


  // Subtract 5 from current Y
  Subtracter #(.WIDTH(10)) sub5 (
    .bin(1'b0), .A(paddle_top_y), .B(10'd5), .bout(), .diff(y_minus_5)
  );




  Register #(.WIDTH(10)) pick_top_y (
    .clock(clock_40MHz),
    .en(update_enable & ~reset),
    .clear(reset),
    .D(next_y),
    .Q(paddle_top_y)
  );
  // Determine player's intent
  assign move_up = move_en && move_dir_up;
  assign move_down = move_en && ~move_dir_up;


  // Next position
  always_comb begin
    next_y = paddle_top_y; // Default: stay in the same place

    if (~ai) begin
        if (move_up) begin
        // Check for top boundary
        if (paddle_top_y >= 5)
            next_y = y_minus_5;
        else
            next_y = 10'd0;
        end
        else if (move_down) begin          
        if (paddle_top_y <= 547)
            next_y = y_plus_5;
        else
            next_y = 10'd552;
        end
    end
    else if (ai) begin
        if (ball_y < 28) begin
            next_y = 10'd20;
        end
        else if (ball_y > 572) begin
            next_y = 10'd552;
        end
        else begin
            next_y = ball_y - 10'd24;
        end
    end
  end


  logic is_on_x, is_on_y;


  // Check if col is valid
  RangeCheck #(.WIDTH(10)) x_check (
    .val(col),
    .low(X_POS),
    .high(X_POS + 3),
    .is_between(is_on_x)
  );


  // Check if row is valid
  RangeCheck #(.WIDTH(10)) y_check (
    .val(row),
    .low(paddle_top_y),
    .high(paddle_top_y + 47),
    .is_between(is_on_y)
  );


  // See if pixel is on paddle
  assign is_on_me = is_on_x & is_on_y;


endmodule : paddle

// Ball module which will give the row and col for the VGA that controls both
// the vertical and horizontal direction and handles collision with the paddles
module ball
  (input logic clock_40MHz,
   input logic reset,
   input logic update_enable,
   // Game state inputs
   input logic is_playing,
   input logic hold,
   input logic score_event,
   input logic serve_dir,     // 1=right, 0=left
   input logic hard,
   // Collision inputs
   input logic hit_paddle_left,
   input logic hit_paddle_right,




   input logic hit_paddle_bot,
   input logic hit_paddle_top,


   // VGA inputs
   input logic [9:0] row,
   input logic [9:0] col,


   // Outputs
   output logic [9:0] ball_x, ball_y,
   output logic vel_x, vel_y,
   output logic is_on_me,
   output logic left_scores,
   output logic right_scores);


  logic [9:0] next_x, next_y, picked_ball_x, picked_ball_y;
  logic next_vel_x, next_vel_y, picked_vel_x, picked_vel_y;


  logic [9:0] x_plus_2, x_minus_2, y_plus_1, y_minus_1;
  logic [9:0] speed_x, speed_y;
  Mux2to1 #(.WIDTH(10)) double_speed_x (
    .I1(10'd4), .I0(10'd2), .S(hard), .Y(speed_x)
  );
  Mux2to1 #(.WIDTH(10)) double_speed_y (
    .I1(10'd2), .I0(10'd1), .S(hard), .Y(speed_y)
  );

  Adder #(.WIDTH(10)) add_x (
    .cin(0), .A(ball_x), .B(speed_x), .cout(), .sum(x_plus_2)
  );
  Subtracter #(.WIDTH(10)) sub_x (
    .bin(0), .A(ball_x), .B(speed_x), .bout(), .diff(x_minus_2)
  );
  Adder #(.WIDTH(10)) add_y (
    .cin(0), .A(ball_y), .B(speed_y), .cout(), .sum(y_plus_1)
  );
  Subtracter #(.WIDTH(10)) sub_y (
    .bin(0), .A(ball_y), .B(speed_y), .bout(), .diff(y_minus_1)
  );


  Mux2to1 #(.WIDTH(10)) pick_ball_x(
    .I1(10'd398), .I0(next_x), .S(hold), .Y(picked_ball_x)
  );
  Register #(.WIDTH(10)) store_ball_x (
    .clock(clock_40MHz),
    .en(hold | (update_enable & is_playing)),
    .clear('0),
    .D(picked_ball_x),
    .Q(ball_x)
   );




  Mux2to1 #(.WIDTH(10)) pick_ball_y(
    .I1(10'd298), .I0(next_y), .S(hold), .Y(picked_ball_y)
  );
  Register #(.WIDTH(10)) store_ball_y (
    .clock(clock_40MHz),
    .en(hold | (update_enable & is_playing)),
    .clear('0),
    .D(picked_ball_y),
    .Q(ball_y)
  );




  Mux2to1 #(.WIDTH(1)) pick_vel_x(
    .I1(serve_dir), .I0(next_vel_x), .S(hold), .Y(picked_vel_x)
  );
  Register #(.WIDTH(1)) store_vel_x (
    .clock(clock_40MHz),
    .en(hold | (update_enable & is_playing)),
    .clear('0),
    .D(picked_vel_x),
    .Q(vel_x)
  );




  Mux2to1 #(.WIDTH(1)) pick_vel_y(
    .I1(1'b1), .I0(next_vel_y), .S(hold), .Y(picked_vel_y)
  );
  Register #(.WIDTH(1)) store_vel_y (
    .clock(clock_40MHz),
    .en(hold | (update_enable & is_playing)),
    .clear('0),
    .D(picked_vel_y),
    .Q(vel_y)
  );


  // Ball's next state
  always_comb begin
    // Defaults: stay in the same place
    next_x = ball_x;
    next_y = ball_y;
    next_vel_x = vel_x;
    next_vel_y = vel_y;
    if (is_playing) begin
      // Calculate next position
      next_x = vel_x ? x_plus_2 : x_minus_2; //+2 if right, -2 if left
      next_y = vel_y ? y_plus_1 : y_minus_1; //+1 if down, -1 if up


      // Calculate next velocity

      // Y-Bounce (Top/Bottom Walls)
      if (ball_y <= 4)
        next_vel_y = 1'b1; // Bounce down
      else if (ball_y >= 594)
        next_vel_y = 1'b0; // Bounce up
      else if (hit_paddle_bot)
        next_vel_y = 1'b1;
      else if (hit_paddle_top)
        next_vel_y = 1'b0;
      else
        next_vel_y = vel_y; // No bounce


      // X-Bounce (Paddles)
      if (hit_paddle_left)
        next_vel_x = 1'b1; // Bounce right
      else if (hit_paddle_right)
        next_vel_x = 1'b0; // Bounce left
      else
        next_vel_x = vel_x; // No bounce
    end
  end
  // Scoring
  assign right_scores = (ball_x <= 10'd2); // Ball hit left wall
  assign left_scores  = (ball_x >= 10'd796); // Ball hit right wall




  logic is_on_x, is_on_y;
  RangeCheck #(.WIDTH(10)) x_check (
    .val(col), .low(ball_x), .high(ball_x + 10'd3), .is_between(is_on_x)
  );
  RangeCheck #(.WIDTH(10)) y_check (
    .val(row), .low(ball_y), .high(ball_y + 10'd3), .is_between(is_on_y)
  );
  assign is_on_me = is_on_x & is_on_y;


endmodule : ball

// Connects the ball and paddle modules together and instantiates an FSM based
// on the current state of the game
module pong_game
  (input logic clock_40MHz,
   input logic reset_btn, // BTN[0]
   input logic serve_btn, // BTN[3]
   input logic hard_btn,  // BTN[1]
   input logic ai_btn,    // BTN[2]
   // Player controls
   input logic sw_l_move_en,  // SW[14]
   input logic sw_l_move_dir, // SW[15] (1=up, 0=down)
   input logic sw_r_move_en,  // SW[1]
   input logic sw_r_move_dir, // SW[0] (1=up, 0=down)


   // Outputs
   output logic [7:0] red, green, blue,
   output logic [7:0] score_left, score_right, // For 7-segment display
   output logic HS, VS, blank);


  logic [9:0] row, col;
  logic update_enable;
  logic last_scorer_l;


  vga vga_inst (
    .clk_40MHz(clock_40MHz),
    .reset(reset_btn),
    .HS(HS),
    .VS(VS),
    .blank(blank),
    .row(row),
    .col(col)
  );


  assign update_enable = (row == 10'd599) & (col == 10'd799);


  enum logic [2:0] {START, WAIT_FOR_SERVE, PLAYING, HARD_MODE, AI_MODE} currState, nextState;
  logic is_playing;
  logic hold;
  logic score_event;
  logic hard;
  logic ai;
  logic start;


  // State register
  always_ff @(posedge clock_40MHz) begin
    if (reset_btn)
      currState <= START;
    else if (update_enable)
      currState <= nextState;
  end


  logic [7:0] score_l_reg, score_r_reg;
  logic [7:0] next_score_l, next_score_r;
  logic right_scored, left_scored;
  logic serve_dir; // 1=right, 0=left


  assign score_l_reg = score_left;
  assign score_r_reg = score_right;




  Counter #(.WIDTH(8)) count_score_l (
    .clock(clock_40MHz),
    .clear(start),
    .en(left_scored),
    .load(1'b0),
    .up(1'b1),
    .D(1'b0),
    .Q(score_left)
  );




  Counter #(.WIDTH(8)) count_score_r (
    .clock(clock_40MHz),
    .clear(start),
    .en(right_scored),
    .load(1'b0),
    .up(1'b1),
    .D(1'b0),
    .Q(score_right)
  );


  logic [9:0] paddle_l_y, paddle_r_y;
  logic [9:0] ball_x, ball_y;
  logic ball_vel_x, ball_vel_y;
  logic is_on_paddle_l, is_on_paddle_r, is_on_ball;




  // Collision logic
  logic ball_in_l_paddle_y, ball_in_r_paddle_y;
  logic ball_in_l_paddle_x, ball_in_r_paddle_x;
  logic hit_l, hit_r, hit_b, hit_t;


  paddle #(.X_POS(10'd40)) paddle_left_inst (
    .clock_40MHz(clock_40MHz),
    .reset(reset_btn),
    .update_enable(update_enable),
    .move_en(sw_l_move_en),
    .move_dir_up(sw_l_move_dir),
    .ai(ai),
    .ball_y(ball_y),
    .row(row),
    .col(col),
    .paddle_top_y(paddle_l_y),
    .is_on_me(is_on_paddle_l)
  );


  paddle #(.X_POS(10'd757)) paddle_right_inst (
    .clock_40MHz(clock_40MHz),
    .reset(reset_btn),
    .update_enable(update_enable),
    .move_en(sw_r_move_en),
    .move_dir_up(sw_r_move_dir),
    .ai('0),
    .ball_y(ball_y),
    .row(row),
    .col(col),
    .paddle_top_y(paddle_r_y),
    .is_on_me(is_on_paddle_r)
  );


  ball ball_inst (
    .clock_40MHz(clock_40MHz),
    .reset(reset_btn),
    .update_enable(update_enable),
    .is_playing(is_playing),
    .hold(hold),
    .score_event(score_event),
    .hard(hard),
    .serve_dir(serve_dir),
    .hit_paddle_left(hit_l),
    .hit_paddle_right(hit_r),
    .hit_paddle_bot(hit_b),
    .hit_paddle_top(hit_t),
    .row(row),
    .col(col),
    .ball_x(ball_x),
    .ball_y(ball_y),
    .vel_x(ball_vel_x),
    .vel_y(ball_vel_y),
    .is_on_me(is_on_ball),
    .left_scores(left_scored),
    .right_scores(right_scored)
  );


  assign score_event = left_scored | right_scored;


  always_comb begin
    case (currState)
      START: begin
        if (serve_btn) begin
            nextState = PLAYING;
        end
        else if (hard_btn) begin
            nextState = HARD_MODE;
        end
        else if (ai_btn) begin
            nextState = AI_MODE;
        end
        else begin
            nextState = START;
        end
        is_playing = 0;
        hold = 1;
        start = 1;
        hard = 0;
        ai = 0;
      end
      WAIT_FOR_SERVE: begin
        if (serve_btn) begin
            nextState = PLAYING;
        end
        else if (hard_btn) begin
            nextState = HARD_MODE;
        end
        else if (ai_btn) begin
            nextState = AI_MODE;
        end
        else begin
            nextState = WAIT_FOR_SERVE;
        end
        is_playing = 0;
        hold = 1;
        start = 0;
        hard = 0;
        ai = 0;
      end
      PLAYING: begin
        nextState = (score_event) ? WAIT_FOR_SERVE : PLAYING;
        is_playing = 1;
        hold = 0;
        start = 0;
        hard = 0;
        ai = 0;
      end
      HARD_MODE: begin
        nextState = (score_event) ? WAIT_FOR_SERVE : HARD_MODE;
        is_playing = 1;
        hold = 0;
        start = 0;
        hard = 1;
        ai = 0;
      end
      AI_MODE: begin
        nextState = (score_event) ? WAIT_FOR_SERVE : AI_MODE;
        is_playing = 1;
        hold = 0;
        start = 0;
        hard = 0;
        ai = 1;
      end
      default: begin
        nextState = START;
      end
    endcase
  end


  // Serve direction logic
  Register #(.WIDTH(1)) check_dir (
    .clock(clock_40MHz),
    .en(score_event | start),
    .clear('0),
    .D(left_scored | start),
    .Q(serve_dir)
  );


  // Check if ball's Y-range overlaps with paddle's Y-range
  RangeCheck #(.WIDTH(10)) y_l_check (
    .val(ball_y),
    .low(paddle_l_y),
    .high(paddle_l_y + 47),
    .is_between(ball_in_l_paddle_y)
  );
  RangeCheck #(.WIDTH(10)) y_r_check (
    .val(ball_y),
    .low(paddle_r_y),
    .high(paddle_r_y + 47),
    .is_between(ball_in_r_paddle_y)
  );




  RangeCheck #(.WIDTH(10)) x_l_check (
    .val(ball_x),
    .low(10'd37),
    .high(10'd43),
    .is_between(ball_in_l_paddle_x)
  );
  RangeCheck #(.WIDTH(10)) x_r_check (
    .val(ball_x),
    .low(10'd754),
    .high(10'd760),
    .is_between(ball_in_r_paddle_x)
  );


  // Check for a hit
  assign hit_l = (ball_x == 42) & ball_in_l_paddle_y;
  assign hit_r = (ball_x == 754) & ball_in_r_paddle_y;
  assign hit_b = ((ball_y == paddle_l_y + 48) & ball_in_l_paddle_x) |
                 ((ball_y == paddle_r_y + 48) & ball_in_r_paddle_x);
  assign hit_t = ((ball_y + 4 == paddle_l_y) & ball_in_l_paddle_x) |
                 ((ball_y + 4 == paddle_r_y) & ball_in_r_paddle_x);


  // Color Generation
  always_comb begin
    // Default color is black
    red   = 8'h00;
    green = 8'h00;
    blue  = 8'h00;


    if (blank) begin
      red   = 8'h00;
      green = 8'h00;
      blue  = 8'h00;
    end
    else if (is_on_ball) begin
      red   = 8'hFF; // White
      green = 8'hFF;
      blue  = 8'hFF;
    end
    else if (is_on_paddle_l) begin
      red   = 8'hFF; // Yellow
      green = 8'hFF;
      blue  = 8'h00;
    end
    else if (is_on_paddle_r) begin
      red   = 8'h00; // Cyan
      green = 8'hFF;
      blue  = 8'hFF;
    end
    else if (~ (is_on_ball || is_on_paddle_l || is_on_paddle_r) && 
            ball_x <= 10'd38 && col >= 10'd400) begin
      red   = 8'h22;
      green = 8'h22;
      blue  = 8'h22;
    end
    else if (~ (is_on_ball || is_on_paddle_l || is_on_paddle_r) && 
            ball_x >= 10'd764 && col <= 10'd399) begin
      red   = 8'h22;
      green = 8'h22;
      blue  = 8'h22;
    end
    // faint grey line (the hint)
    else if (row == 0 || row == 599 || col == 0 || col == 799) begin
      red   = 8'h10;
      green = 8'h10;
      blue  = 8'h10;
    end
    else if (~ (is_on_ball || is_on_paddle_l || is_on_paddle_r) && hard) begin
      red   = 8'h38;
      green = 8'h00;
      blue  = 8'h00;
    end
  end


endmodule : pong_game







