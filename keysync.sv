`default_nettype none

// Key Synchronizer Module
// Synchronizes pushbutton inputs and encodes key presses
module keysync (
  input  logic        clk,          // 100Hz clock input
  input  logic        rst,          // Asynchronous reset
  input  logic [19:0] keyin,        // Input from pushbuttons
  output logic [4:0]  keyout,       // 5-bit keycode output
  output logic        keyclk        // Strobe output
);
  logic strobe_raw;
  logic sync_ff1, sync_ff2;
  
  // Encode keyin into 5-bit keyout (binary encoding of pressed key)
  always_comb begin
    keyout[0] = keyin[1]  | keyin[3]  | keyin[5]  | keyin[7]  |
                keyin[9]  | keyin[11] | keyin[13] | keyin[15] |
                keyin[17] | keyin[19];
    
    keyout[1] = keyin[2]  | keyin[3]  | keyin[6]  | keyin[7]  |
                keyin[10] | keyin[11] | keyin[14] | keyin[15] |
                keyin[18] | keyin[19];
    
    keyout[2] = keyin[4]  | keyin[5]  | keyin[6]  | keyin[7]  |
                keyin[12] | keyin[13] | keyin[14] | keyin[15];
    
    keyout[3] = keyin[8]  | keyin[9]  | keyin[10] | keyin[11] |
                keyin[12] | keyin[13] | keyin[14] | keyin[15];
    
    keyout[4] = keyin[16] | keyin[17] | keyin[18] | keyin[19];
  end
  
  // Generate raw strobe when any button is pressed
  assign strobe_raw = |keyin;
  
  // Two-stage synchronizer to prevent metastability
  always_ff @(posedge clk, posedge rst) begin
    if (rst) begin
      sync_ff1 <= 1'b0;
      sync_ff2 <= 1'b0;
    end else begin
      sync_ff1 <= strobe_raw;
      sync_ff2 <= sync_ff1;
    end
  end
  
  assign keyclk = sync_ff2;
endmodule

