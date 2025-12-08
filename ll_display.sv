`default_nettype none

// Lunar Lander Display Module
// Handles 7-segment display output and LED indicators
module ll_display (
  input  logic        clk,       // Clock signal
  input  logic        rst,       // Asynchronous reset signal
  input  logic [15:0] alt,       // Current altitude
  input  logic [15:0] vel,       // Current velocity
  input  logic [15:0] fuel,      // Current fuel amount
  input  logic [15:0] thrust,    // Current thrust value
  input  logic        land,      // Landing indicator
  input  logic        crash,     // Crash indicator
  input  logic [3:0]  disp_ctrl, // Display mode control
  output logic [7:0]  ss7, ss6, ss5, ss3, ss2, ss1, ss0,
  output logic        red, green
);
  // Display message patterns (7-segment encodings)
  logic [23:0] ALT = 24'b01110111_00111000_01111000;  // ALT
  logic [23:0] VEL = 24'b00111110_01111001_00111000;  // VEL
  logic [23:0] GAS = 24'b01101111_01110111_01101101;  // GAS (fuel)
  logic [23:0] THR = 24'b01111000_01110110_01010000;  // THR (thrust)
  
  logic [23:0] disp_msg;
  logic [15:0] disp_val;
  logic [1:0]  state, next_state;
  logic [15:0] disp_val_c;
  logic [7:0]  temp_ss3;
  
  // State register for display mode
  always_ff @(posedge clk, posedge rst) begin
    if (rst) begin
      state <= 2'b0;
    end else begin
      state <= next_state;
    end
  end
  
  // State machine and display logic
  always_comb begin
    red  = crash ? 1'b1 : 1'b0;
    green = land ? 1'b1 : 1'b0;
    
    disp_msg = 24'b0;
    disp_val = 16'b0;
    
    // State transitions based on display control
    if (disp_ctrl[3]) begin
      next_state = 2'b0;
    end else if (disp_ctrl[2]) begin
      next_state = 2'b01;
    end else if (disp_ctrl[1]) begin
      next_state = 2'b10;
    end else if (disp_ctrl[0]) begin
      next_state = 2'b11;
    end else begin
      next_state = state;
    end
    
    // Select display message and value based on state
    case (state)
      2'b00: begin
        disp_msg = ALT;
        disp_val = alt;
      end
      2'b01: begin
        disp_msg = VEL;
        disp_val = vel;
      end
      2'b10: begin
        disp_msg = GAS;
        disp_val = fuel;
      end
      2'b11: begin
        disp_msg = THR;
        disp_val = thrust;
      end
    endcase
  end
  
  // Convert negative values to positive for display
  bcdaddsub4 calc_negative_alt(
    .a(16'b0),
    .b(disp_val),
    .op(disp_val[15]),
    .s(disp_val_c)
  );
  
  // Display message segments (ss7, ss6, ss5)
  assign ss7 = disp_msg[23:16];
  assign ss6 = disp_msg[15:8];
  assign ss5 = disp_msg[7:0];
  
  // Display value segments with leading zero suppression
  assign ss3 = disp_val[15] ? 8'b01000000 : temp_ss3;
  
  ssdec s0(.in(disp_val_c[3:0]),   .out(ss0[6:0]), .enable(1'b1));
  ssdec s1(.in(disp_val_c[7:4]),   .out(ss1[6:0]), .enable(!(disp_val_c <= 16'h9)));
  ssdec s2(.in(disp_val_c[11:8]),  .out(ss2[6:0]), .enable(!(disp_val_c < 16'h100)));
  ssdec s3(.in(disp_val_c[15:12]), .out(temp_ss3[6:0]), .enable(!(disp_val_c < 16'h1000)));
endmodule

