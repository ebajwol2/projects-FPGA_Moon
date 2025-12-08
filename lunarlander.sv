`default_nettype none

// Lunar Lander Top-Level Module
// Integrates all subsystems: control, ALU, memory, display, and I/O
module lunarlander #(
  parameter FUEL     = 16'h800,
  parameter ALTITUDE = 16'h4500,
  parameter VELOCITY = 16'h0,
  parameter THRUST   = 16'h5,
  parameter GRAVITY  = 16'h5
)(
  input  logic        hz100, reset,
  input  logic [19:0] in,
  output logic [7:0]  ss7, ss6, ss5,
  output logic [7:0]  ss3, ss2, ss1, ss0,
  output logic        red, green
);
  logic       clk, keyclk;
  logic [4:0] keyout;
  logic [3:0] keyout_c;
  logic [15:0] alt, vel, fuel, thrust;
  logic        wen, land, crash;
  logic [15:0] alt_n, vel_n, fuel_n, thrust_n;
  
  // Clock prescaler: divide 100Hz to game clock
  clock_psc clk_psc(
    .clk(hz100),
    .rst(reset),
    .lim(8'd24),
    .hzX(clk)
  );
  
  // Key synchronizer: handle pushbutton inputs
  keysync key_sync(
    .clk(hz100),
    .rst(reset),
    .keyin(in[19:0]),
    .keyout(keyout),
    .keyclk(keyclk)
  );
  
  // Decode key presses for display control and thrust
  assign keyout_c = {keyout == 5'd19, keyout == 5'd18, 
                     keyout == 5'd17, keyout == 5'd16};
  
  // Thrust value register (updated on key press)
  always_ff @(posedge keyclk, posedge reset) begin
    if (reset) begin
      thrust_n <= THRUST;
    end else if (~keyout[4]) begin
      thrust_n <= {12'b0, keyout[3:0]};
    end
  end
  
  // Control unit: determines game state
  ll_control ll_control(
    .clk(clk),
    .rst(reset),
    .alt(alt),
    .vel(vel),
    .land(land),
    .crash(crash),
    .wen(wen)
  );
  
  // ALU: computes physics updates
  ll_alu ll_alu(
    .alt(alt),
    .vel(vel),
    .fuel(fuel),
    .thrust(thrust),
    .alt_n(alt_n),
    .vel_n(vel_n),
    .fuel_n(fuel_n)
  );
  
  // Memory: stores game state
  ll_memory #(
    .ALTITUDE(ALTITUDE),
    .VELOCITY(VELOCITY),
    .FUEL(FUEL),
    .THRUST(THRUST)
  ) ll_memory(
    .clk(clk),
    .rst(reset),
    .wen(wen),
    .alt_n(alt_n),
    .vel_n(vel_n),
    .fuel_n(fuel_n),
    .thrust_n(thrust_n),
    .alt(alt),
    .vel(vel),
    .fuel(fuel),
    .thrust(thrust)
  );
  
  // Display: handles 7-segment output and LEDs
  ll_display ll_display(
    .clk(keyclk),
    .rst(reset),
    .alt(alt),
    .vel(vel),
    .fuel(fuel),
    .thrust(thrust),
    .land(land),
    .crash(crash),
    .disp_ctrl(keyout_c),
    .ss7(ss7),
    .ss6(ss6),
    .ss5(ss5),
    .ss3(ss3),
    .ss2(ss2),
    .ss1(ss1),
    .ss0(ss0),
    .red(red),
    .green(green)
  );
endmodule

