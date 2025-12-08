`default_nettype none

// Top-Level Module for FPGA Implementation
// Connects lunar lander game to FPGA I/O ports
module top (
  // I/O ports
  input  logic        hz100, reset,
  input  logic [20:0] pb,
  output logic [7:0]  left, right,
  output logic [7:0]  ss7, ss6, ss5, ss4, ss3, ss2, ss1, ss0,
  output logic        red, green, blue,
  // UART ports
  output logic [7:0]  txdata,
  input  logic [7:0]  rxdata,
  output logic        txclk, rxclk,
  input  logic        txready, rxready
);
  // Unused outputs
  assign left  = 8'b0;
  assign right = 8'b0;
  assign ss4   = 8'b0;
  assign blue  = 1'b0;
  assign txdata = 8'b0;
  assign txclk  = 1'b0;
  assign rxclk  = 1'b0;
  
  // Instantiate lunar lander game
  lunarlander ll (
    .hz100(hz100),
    .reset(reset),
    .in(pb[19:0]),
    .red(red),
    .green(green),
    .ss0(ss0),
    .ss1(ss1),
    .ss2(ss2),
    .ss3(ss3),
    .ss5(ss5),
    .ss6(ss6),
    .ss7(ss7)
  );
endmodule

