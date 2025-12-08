`default_nettype none

// Clock Prescaler Module
// Divides input clock frequency by (lim + 1)
module clock_psc (
  input  logic       clk,   // Input clock
  input  logic       rst,   // Asynchronous reset
  input  logic [7:0] lim,   // Limit value for prescaling
  output logic       hzX    // Output clock
);
  logic [7:0] cnt, next_count;
  logic       next_hzX;
  
  // Counter and output register
  always_ff @(posedge clk, posedge rst) begin
    if (rst) begin
      cnt <= 8'b0;
      hzX <= 1'b0;
    end else begin
      cnt <= next_count;
      hzX <= next_hzX;
    end
  end
  
  // Prescaler logic
  always_comb begin
    next_count = cnt;
    next_hzX   = hzX;
    
    if (lim == 8'b0) begin
      next_hzX = ~clk;
    end else if (cnt == lim) begin
      next_count = 8'b0;
      next_hzX   = ~hzX;
    end else begin
      next_count = cnt + 1'b1;
    end
  end
endmodule

