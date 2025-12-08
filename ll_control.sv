`default_nettype none

// Lunar Lander Control Module
// Determines game state: landing, crashing, and write enable for memory updates
module ll_control (
  input  logic        clk,       // Clock signal
  input  logic        rst,       // Asynchronous reset signal
  input  logic [15:0] alt,       // Current altitude (16-bit BCD)
  input  logic [15:0] vel,       // Current velocity (16-bit BCD)
  output logic        land,      // Successful landing indicator
  output logic        crash,     // Crash indicator
  output logic        wen        // Write enable for memory
);
  logic next_land, next_crash, next_wen;
  logic [15:0] alt_plus_vel;
  
  // Compute alt + vel to predict next altitude
  bcdaddsub4 sum_inst (
    .a(alt),
    .b(vel),
    .op(1'b0),
    .s(alt_plus_vel)
  );
  
  // State registers
  always_ff @(posedge clk, posedge rst) begin
    if (rst) begin
      land  <= 1'b0;
      crash <= 1'b0;
      wen   <= 1'b0;
    end else begin
      land  <= next_land;
      crash <= next_crash;
      wen   <= next_wen;
    end
  end
  
  // Next state combinational logic
  always_comb begin
    next_land  = 1'b0;
    next_crash = 1'b0;
    next_wen   = 1'b0;
    
    // Crash condition: velocity too negative (< -30) and altitude will be negative or zero
    if ((vel[15:12] == 4'd9) && (vel < 16'h9970) && 
        ((alt_plus_vel[15:12] == 4'd9) || (alt_plus_vel == 16'h0000))) begin
      next_crash = 1'b1;
    end
    // Landing condition: altitude will be negative or zero (but not crashing)
    else if ((alt_plus_vel[15:12] == 4'd9) || (alt_plus_vel == 16'h0000)) begin
      next_land = 1'b1;
    end
    
    // Write enable: allow memory updates only if game is still active
    if (!next_land && !next_crash) begin
      next_wen = 1'b1;
    end
  end
endmodule

