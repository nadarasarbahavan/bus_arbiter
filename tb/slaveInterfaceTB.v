`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: ENTC, University of Moratuwa
// Author: Miyuru Thathsara
//
// Create Date: 12/20/2020 11:46:20 AM
// Design Name: Slave Interface TestBench
// Module Name: slaveInterfaceTB
// Project Name: System Bus
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////
module slaveInterfaceTB();
//////////////////////////////////////////////////////////////////////////////////
// Parameters
//////////////////////////////////////////////////////////////////////////////////
parameter DATA_BUS_WIDTH        = 16;
parameter ADDR_BUS_WIDTH        = 16;
parameter ADDR_SERIAL_BIT_WIDTH = 19;
//////////////////////////////////////////////////////////////////////////////////
// Local Parameters
//////////////////////////////////////////////////////////////////////////////////
localparam ADDR_BOUND        = 100;
localparam DATA_BOUND        = 2000;
localparam NUM_OF_ADDRESSES  = 10;
localparam ADDR_IN_BIT_WIDTH = ADDR_SERIAL_BIT_WIDTH - 1;
//////////////////////////////////////////////////////////////////////////////////
// Wires and Registers
//////////////////////////////////////////////////////////////////////////////////
reg clk;
reg rst_reset;
reg reset;
reg addrValidIn;
reg [ ADDR_IN_BIT_WIDTH - 1 : 0 ] addrIn;
reg busyIn;
reg [ DATA_BUS_WIDTH - 1 : 0 ] slaveDataIn;
reg slaveDataValidIn;
reg dataIn;
reg slaveWriteResponseIn;
reg releasedIn;
wire addrReadyOut;
wire dataOut;
wire slaveDataReadyOut;
wire slaveAddrValidOut;
wire slaveDataValidOut;
wire dataReadyOut;
reg [ ADDR_BUS_WIDTH - 1 : 0 ] addr_reg;
reg [ DATA_BUS_WIDTH : 0 ] data_reg;
reg wr_bit;
reg rd_bit;
integer i1;
integer i2;
//////////////////////////////////////////////////////////////////////////////////
// Implementation
//////////////////////////////////////////////////////////////////////////////////
slaveInterface#(
    .DATA_BUS_WIDTH(DATA_BUS_WIDTH),
    .ADDR_BUS_WIDTH(ADDR_BUS_WIDTH),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH)
)
slaveInterface(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .dataIn(dataIn),
    .slaveDataIn(slaveDataIn),
    .slaveDataValidIn(slaveDataValidIn),
    .addrValidIn(addrValidIn),
    .addrIn(addrIn),
    .busyIn(busyIn),
    .releasedIn(releasedIn),
    .slaveWriteResponseIn(slaveWriteResponseIn),
    .dataOut(dataOut),
    .slaveDataValidOut(slaveDataValidOut),
    .slaveDataOut(),
    .slaveAddrValidOut(slaveAddrValidOut),
    .slaveAddrOut(),
    .splitOut(),
    .slaveReadEnOut(),
    .slaveWriteEnOut(),
    .slaveDataReadyOut(slaveDataReadyOut),
    .dataReadyOut(dataReadyOut),
    .addrReadyOut(addrReadyOut)
);
// Bounded Random Number generator function
function [ ADDR_BUS_WIDTH - 1 : 0 ] randomBoundNum;
input integer bound;
begin
    randomBoundNum = $urandom % bound;
end
endfunction
always #5 clk <= ~clk;
initial begin
    #0;
    rst_reset            = 1'b1;
    reset                = 1'b1;
    clk                  = 1'b0;
    busyIn               = 1'b0;
    releasedIn           = 1'b0;
    slaveDataIn          = { DATA_BUS_WIDTH {1'b0} };
    slaveDataValidIn     = 1'b0;
    addrValidIn          = 1'b0;
    dataIn               = 1'b0;
    slaveWriteResponseIn = 1'b0;
    #10;
    rst_reset = 1'b0;
    #10;
    rst_reset = 1'b1;
    #10;
    reset = 1'b0;
    #10;
    reset = 1'b1;
    $display("Resets are done!!!!");
    for(i1 = 0; i1 < NUM_OF_ADDRESSES; i1 = i1 + 1)begin
        while(~addrReadyOut)begin
            @(posedge clk);
        end
        #10;
        addr_reg    = randomBoundNum(ADDR_BOUND);
        rd_bit      = randomBoundNum(2);
        wr_bit      = ~rd_bit;
        addrIn      = { rd_bit, wr_bit, addr_reg };
        addrValidIn = 1'b1;
        busyIn      = randomBoundNum(2);
        while(addrReadyOut)begin
            @(posedge clk);
        end
        #10;
        addrIn      = { ADDR_IN_BIT_WIDTH {1'b0} };
        addrValidIn = 1'b0;
        if(rd_bit && ~wr_bit)begin
            $display("Reading Operation!!!! busyIn == ", busyIn);
            if(busyIn)begin
                #30;
                busyIn     = 1'b0;
                #50;
                releasedIn = 1'b1;
                #10;
                releasedIn = 1'b0;
            end
            while(~slaveDataReadyOut)begin
                @(posedge clk);
            end
            #10;
            slaveDataValidIn = 1'b1;
            slaveDataIn      = randomBoundNum(DATA_BOUND);
            while(slaveDataReadyOut)begin
                @(posedge clk);
            end
            #10;
            slaveDataValidIn = 1'b0;
            slaveDataIn      = { DATA_BUS_WIDTH {1'b0} };
        end
        else begin
            if(~rd_bit && wr_bit)begin
                $display("Writing Operation!!!! busyIn == ", busyIn);
                if(busyIn)begin
                    #30;
                    busyIn     = 1'b0;
                    #50;
                    releasedIn = 1'b1;
                    #10;
                    releasedIn = 1'b0;
                end
                while(~dataReadyOut)begin
                    @(posedge clk);
                end
                #10;
                data_reg = { 1'b1, randomBoundNum(DATA_BOUND) };
                dataIn   = data_reg[ DATA_BUS_WIDTH ];
                for(i2 = 0; i2 < DATA_BUS_WIDTH; i2 = i2 + 1)begin
                    #10;
                    data_reg = data_reg << 1;
                    dataIn   = data_reg[ DATA_BUS_WIDTH ];
                end
                while(~slaveDataValidOut && ~slaveAddrValidOut)begin
                    @(posedge clk);
                end
                #10;
                slaveWriteResponseIn = 1'b1;
                #10;
                slaveWriteResponseIn = 1'b0;
                dataIn               = { (DATA_BUS_WIDTH + 1) {1'b0} };
            end
        end
    end
end
endmodule
