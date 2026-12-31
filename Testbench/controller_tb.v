`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.12.2026 14:55:07
// Design Name: 
// Module Name: controller_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
////////////////////////////////////////////////////////////////////////////////// 
   module controller_tb;
       reg clk;
       reg reset;
       reg enable;
       reg input_a;
       reg input_b;
       wire expected_output;  //controller output
       integer case_id;
       controller inst(
           .clk(clk),
           .reset(reset),
           .enable(enable),
           .input_a(input_a),
           .input_b(input_b),
           .expected_output(expected_output)
       );
       initial begin
           clk = 0;
           forever #5 clk = ~clk;
       end
   
       // Test all 16 cases + 2 validation cases
       initial begin
           case_id = 0; reset = 0; enable = 0; input_a = 0; input_b = 0;
           #10;
           case_id = 1;  reset = 0; enable = 0; input_a = 0; input_b = 0; #10; // T01
           case_id = 2;  reset = 0; enable = 0; input_a = 0; input_b = 1; #10; // T02
           case_id = 3;  reset = 0; enable = 0; input_a = 1; input_b = 0; #10; // T03
           case_id = 4;  reset = 0; enable = 0; input_a = 1; input_b = 1; #10; // T04
   
           case_id = 5;  reset = 0; enable = 1; input_a = 0; input_b = 0; #10; // T05 -> 0
           case_id = 6;  reset = 0; enable = 1; input_a = 0; input_b = 1; #10; // T06 -> 0
           case_id = 7;  reset = 0; enable = 1; input_a = 1; input_b = 0; #10; // T07 -> 0
           case_id = 8;  reset = 0; enable = 1; input_a = 1; input_b = 1; #10; // T08 -> 1 (HIGH)
   
           case_id = 9;  reset = 1; enable = 0; input_a = 0; input_b = 0; #10; // T09
           case_id = 10; reset = 1; enable = 0; input_a = 0; input_b = 1; #10; // T10
           case_id = 11; reset = 1; enable = 0; input_a = 1; input_b = 0; #10; // T11
           case_id = 12; reset = 1; enable = 0; input_a = 1; input_b = 1; #10; // T12
           case_id = 13; reset = 1; enable = 1; input_a = 0; input_b = 0; #10; // T13
           case_id = 14; reset = 1; enable = 1; input_a = 0; input_b = 1; #10; // T14
           case_id = 15; reset = 1; enable = 1; input_a = 1; input_b = 0; #10; // T15
           case_id = 16; reset = 1; enable = 1; input_a = 1; input_b = 1; #10; // T16
   
           case_id = 17; reset = 0; enable = 1; input_a = 1; input_b = 1'bx; #10; // Missing input
           case_id = 18; reset = 0; enable = 1; input_a = 2; input_b = 1;    #10; // Constraint violation
   
           $finish;
       end
   
   endmodule
