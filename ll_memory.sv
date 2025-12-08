`default_nettype none

// Lunar Lander Memory Module
// Stores and updates game state: altitude, velocity, fuel, and thrust
module ll_memory #(
  parameter ALTITUDE = 16'h4500,  // Initial lander altitude
  parameter VELOCITY = 16'h0000,  // Initial lander velocity
  parameter FUEL     = 16'h0800,  // Initial fuel amount
  parameter THRUST   = 16'h0005   // Initial thrust value
)(
  input  logic        clk,       // Clock signal
  input  logic        rst,       // Asynchronous reset signal
  input  logic        wen,       // Write enable
  input  logic [15:0] alt_n,     // New altitude from ALU
  input  logic [15:0] vel_n,     // New velocity from ALU
  input  logic [15:0] fuel_n,    // New fuel from ALU
  input  logic [15:0] thrust_n,  // New thrust value
  output logic [15:0] alt,       // Current altitude
  output logic [15:0] vel,       // Current velocity
  output logic [15:0] fuel,      // Current fuel
  output logic [15:0] thrust     // Current thrust
);
  always_ff @(posedge clk, posedge rst) begin
    if (rst) begin
      alt    <= ALTITUDE;
      vel    <= VELOCITY;
      fuel   <= FUEL;
      thrust <= THRUST;
    end else if (wen) begin
      alt    <= alt_n;
      vel    <= vel_n;
      fuel   <= fuel_n;
      thrust <= thrust_n;
    end
  end
endmodule

