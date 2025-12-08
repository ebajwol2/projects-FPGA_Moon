`default_nettype none

// Lunar Lander Arithmetic Logic Unit
// Computes new game state values based on physics simulation
module ll_alu #(
  parameter GRAVITY = 16'h5  // Gravity constant
)(
  input  logic [15:0] alt,       // Current altitude
  input  logic [15:0] vel,       // Current velocity
  input  logic [15:0] fuel,      // Current fuel amount
  input  logic [15:0] thrust,    // Current thrust value
  output logic [15:0] alt_n,     // New altitude
  output logic [15:0] vel_n,     // New velocity
  output logic [15:0] fuel_n     // New fuel amount
);
  logic [15:0] fuelc, altc, vel_gravity, vel_thrust;
  
  // Calculate new fuel (subtract thrust from fuel)
  bcdaddsub4 calc_fuel(
    .a(fuel),
    .b(thrust),
    .op(1'b1),
    .s(fuelc)
  );
  
  // Calculate new altitude (add velocity to altitude)
  bcdaddsub4 calc_alt(
    .a(alt),
    .b(vel),
    .op(1'b0),
    .s(altc)
  );
  
  // Calculate velocity due to gravity (subtract gravity from velocity)
  bcdaddsub4 calc_vel_gravity(
    .a(vel),
    .b(GRAVITY),
    .op(1'b1),
    .s(vel_gravity)
  );
  
  // Calculate velocity with thrust (add thrust to velocity)
  bcdaddsub4 calc_vel_thrust(
    .a(vel_gravity),
    .b(thrust),
    .op(1'b0),
    .s(vel_thrust)
  );
  
  // Handle special cases and boundary conditions
  always_comb begin
    // Fuel cannot go negative
    if (fuelc[15] == 1'b1 || fuelc == 16'h0) begin
      fuel_n = 16'h0;
    end else begin
      fuel_n = fuelc;
    end
    
    // Altitude and velocity special cases
    if (altc[15] == 1'b1 || altc == 16'h0) begin
      alt_n = 16'h0;
      vel_n = 16'h0;
    end else begin
      alt_n = altc;
      // Use gravity-only velocity if out of fuel, otherwise use thrust-based velocity
      vel_n = (fuel == 16'h0) ? vel_gravity : vel_thrust;
    end
  end
endmodule

