`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: ENTC, University of Moratuwa
// Author: Miyuru Thathsara
//
// Create Date: 12/18/2020 10:00:04 AM
// Design Name: Address Decoder TestBench
// Module Name: addrDecodeTB
// Project Name: System Bus
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////
module addrDecodeTB();
//////////////////////////////////////////////////////////////////////////////////
// Parameters
//////////////////////////////////////////////////////////////////////////////////
parameter STATE_REG_WIDTH       = 2;
parameter ADDR_SERIAL_BIT_WIDTH = 19;
parameter ADDR_RANGE_BEGIN      = 0;
parameter ADDR_RANGE_END        = 2**10;
//////////////////////////////////////////////////////////////////////////////////
// Local Parameters
//////////////////////////////////////////////////////////////////////////////////
localparam RAND_NUM_BOUND = 100; //stick this to more than 2000 to check for address space
localparam RAND_NUM_WIDTH = ADDR_SERIAL_BIT_WIDTH - 3;
//////////////////////////////////////////////////////////////////////////////////
// Registers and Wires
//////////////////////////////////////////////////////////////////////////////////
reg clk;
reg rst_reset;
reg reset;
reg [ RAND_NUM_WIDTH - 1 : 0 ] rand;
reg addrIn;
reg splitIn;
wire addrOut;
wire addrValidOut;
wire [ STATE_REG_WIDTH - 1 : 0 ] stateRegOut;
wire ackSignalOut;
wire readyOut;
reg [ ADDR_SERIAL_BIT_WIDTH - 1 : 0 ] addr_integrate;
reg start_bit;
reg rd_bit;
reg wr_bit;
integer i1;
integer i2;
//////////////////////////////////////////////////////////////////////////////////
// Implementation
//////////////////////////////////////////////////////////////////////////////////
addrDecode#(
    .STATE_REG_WIDTH(STATE_REG_WIDTH),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .ADDR_RANGE_BEGIN(ADDR_RANGE_BEGIN),
    .ADDR_RANGE_END(ADDR_RANGE_END)
)
addrDecode(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .addrIn(addrIn),
    .splitIn(splitIn),
    .addrOut(addrOut),
    .addrValidOut(addrValidOut),
    .stateRegOut(stateRegOut),
    .ackSignalOut(ackSignalOut),
    .readyOut(readyOut)
);

// Bounded Random Number generator function
function [ RAND_NUM_WIDTH - 1 : 0 ] randomBoundNum;
input integer bound;
begin
    randomBoundNum = $urandom % bound;
end
endfunction
always #5 clk <= ~clk;
initial begin
    #0;
    clk    = 1'b0;
    addrIn = 1'b0;
    rand   = { RAND_NUM_WIDTH {1'b0} };
    #10;
    rst_reset = 1'b1;
    reset     = 1'b1;
    #10;
    rst_reset = 1'b0;
    #10;
    rst_reset = 1'b1;
    #10;
    reset = 1'b0;
    #10;
    reset     = 1'b1;
    start_bit = 1'b0;
    rd_bit    = 1'b0;
    wr_bit    = 1'b0;
    for(i1 = 0; i1 < 10; i1 = i1 + 1)begin
        #250;
        if(readyOut)begin
            rand      = randomBoundNum(RAND_NUM_BOUND);
            start_bit = 1'b1;
            rd_bit    = randomBoundNum(2);
            wr_bit    = ~rd_bit;
            splitIn   = randomBoundNum(2);
            addr_integrate = { start_bit, rd_bit, wr_bit, rand };
            $display("Random Number: ", rand);
            for(i2 = 0; i2 < ADDR_SERIAL_BIT_WIDTH; i2 = i2 + 1)begin
                #10;
                addrIn         = addr_integrate[ ADDR_SERIAL_BIT_WIDTH - 1 ];
                addr_integrate = addr_integrate << 1;
            end
            #10;
            addrIn = 1'b0;
        end
    end
end
endmodule
