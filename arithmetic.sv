`default_nettype none

// Full Adder Module
module fa (
  input  logic a, b, ci,
  output logic s, co
);
  assign s  = a ^ b ^ ci;
  assign co = (a & b) | (ci & a) | (ci & b);
endmodule

// 4-bit Full Adder
module fa4 (
  input  logic [3:0] a, b,
  input  logic       ci,
  output logic [3:0] s,
  output logic       co
);
  logic c1, c2, c3;
  
  fa f1(.a(a[0]), .b(b[0]), .ci(ci),   .s(s[0]), .co(c1));
  fa f2(.a(a[1]), .b(b[1]), .ci(c1),   .s(s[1]), .co(c2));
  fa f3(.a(a[2]), .b(b[2]), .ci(c2),   .s(s[2]), .co(c3));
  fa f4(.a(a[3]), .b(b[3]), .ci(c3),   .s(s[3]), .co(co));
endmodule

// BCD Single Digit Adder
module bcdadd1 (
  input  logic [3:0] a,
  input  logic [3:0] b,
  input  logic       ci,
  output logic [3:0] s,
  output logic       co
);
  logic       co1;
  logic [3:0] sum;
  logic       s1, s2, a2;
  
  fa4 f1(.a(a), .b(b), .ci(ci), .s(sum), .co(co1));
  
  assign s1 = sum[3] & sum[2];
  assign s2 = sum[3] & sum[1];
  assign a2 = co1 | s1 | s2;
  assign co = a2;
  
  fa4 f2(.a({1'b0, a2, a2, 1'b0}), .b(sum), .ci(1'b0), .s(s), .co());
endmodule

// 4-digit BCD Adder
module bcdadd4 (
  input  logic [15:0] a,
  input  logic [15:0] b,
  input  logic        ci,
  output logic [15:0] s,
  output logic        co
);
  logic co1, co2, co3;
  
  bcdadd1 b1(.a(a[3:0]),   .b(b[3:0]),   .s(s[3:0]),   .ci(ci),   .co(co1));
  bcdadd1 b2(.a(a[7:4]),   .b(b[7:4]),   .s(s[7:4]),   .ci(co1),  .co(co2));
  bcdadd1 b3(.a(a[11:8]),  .b(b[11:8]),  .s(s[11:8]),  .ci(co2),  .co(co3));
  bcdadd1 b4(.a(a[15:12]), .b(b[15:12]), .s(s[15:12]), .ci(co3),  .co(co));
endmodule

// Nine's Complement Generator
module bcd9comp1 (
  input  logic [3:0] in,
  output logic [3:0] out
);
  always_comb begin
    case (in)
      4'b0000: out = 4'b1001;
      4'b0001: out = 4'b1000;
      4'b0010: out = 4'b0111;
      4'b0011: out = 4'b0110;
      4'b0100: out = 4'b0101;
      4'b0101: out = 4'b0100;
      4'b0110: out = 4'b0011;
      4'b0111: out = 4'b0010;
      4'b1000: out = 4'b0001;
      4'b1001: out = 4'b0000;
      default: out = 4'b0000;
    endcase
  end
endmodule

// 4-digit BCD Adder/Subtractor
module bcdaddsub4 (
  input  logic [15:0] a,
  input  logic [15:0] b,
  input  logic        op,
  output logic [15:0] s
);
  logic [3:0] out1, out2, out3, out4;
  logic [15:0] b_mod;
  
  bcd9comp1 b1(.in(b[3:0]),   .out(out1));
  bcd9comp1 b2(.in(b[7:4]),   .out(out2));
  bcd9comp1 b3(.in(b[11:8]),  .out(out3));
  bcd9comp1 b4(.in(b[15:12]), .out(out4));
  
  assign b_mod = op ? {out4, out3, out2, out1} : b;
  
  bcdadd4 adder (
    .a(a),
    .b(b_mod),
    .ci(op),
    .s(s),
    .co()
  );
endmodule

