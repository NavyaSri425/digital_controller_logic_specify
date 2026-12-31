`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Create Date: 28.12.2026 14:30:25
// Design Name: Digital controller (to specify logic)
// Module Name: controller
// Project Name: Simulated Digital Controller Logic Specification
// Tool Versions: Xilinx Vivado 2017.4
// Description: Synchronous 2-input AND controller with active-high reset and enable
//
// 
//////////////////////////////////////////////////////////////////////////////////


module controller(
    input clk, 
    input  wire [4:0] case_id,  // 5-bit ID (holds numbers 0 to 31 for T01-T18)
    input reset, 
    input enable, 
    input input_a, 
    input input_b, 
    output reg expected_output
    );
    always @(posedge clk) begin
        if(reset) begin
            expected_output <= 1'b0;
        end else if (enable) begin
            expected_output <= input_a & input_b;
        end else begin
            expected_output <= 1'b0;
        end
     end
endmodule
