`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: ENTC, University of Moratuwa
// Author: Miyuru Thathsara | Nadarasar Bahavan
//
// Create Date: 12/23/2020 08:17:03 AM
// Design Name: Top module testbench
// Module Name: top_TB
// Project Name: System Bus
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////
module top_TB();
//////////////////////////////////////////////////////////////////////////////////
// Parameters
//////////////////////////////////////////////////////////////////////////////////
parameter MASTER_INT_STATE_REG_WIDTH    = 3;
parameter ADDR_DECODE_STATE_REG_WIDTH   = 2;
parameter NUM_OF_MASTERS                = 2;
parameter NUM_OF_SLAVES                 = 3;
parameter DATA_BUS_WIDTH                = 16;
parameter ADDR_BUS_WIDTH                = 16;
parameter ADDR_SERIAL_BIT_WIDTH         = 19;
parameter DATA_SERIAL_BIT_WIDTH         = 17;
parameter SLAVE1_ADDR_RANGE_BEGIN       = 0;
parameter SLAVE1_ADDR_RANGE_END         = 1024;
parameter SLAVE2_ADDR_RANGE_BEGIN       = 1024;
parameter SLAVE2_ADDR_RANGE_END         = 2048;
parameter SLAVE3_ADDR_RANGE_BEGIN       = 2048;
parameter SLAVE3_ADDR_RANGE_END         = 4096;
//////////////////////////////////////////////////////////////////////////////////
// Local Parameters
//////////////////////////////////////////////////////////////////////////////////
localparam NUM_OF_TESTS = 10;
localparam DATA_BOUND   = 1000;
localparam ADDR_BOUND   = 4096;
//////////////////////////////////////////////////////////////////////////////////
// Wires and Registers
//////////////////////////////////////////////////////////////////////////////////
reg clk;
reg rst_reset;
reg reset;
reg boss1RequestIn;
reg boss2RequestIn;
reg [ ADDR_BUS_WIDTH - 1 : 0 ] boss1AddressIn;
reg [ ADDR_BUS_WIDTH - 1 : 0 ] boss2AddressIn;
reg boss1AddressValidIn;
reg boss2AddressValidIn;
reg boss1ReadIn;
reg boss2ReadIn;
reg boss1WriteIn;
reg boss2WriteIn;
reg [ DATA_BUS_WIDTH - 1 : 0 ] boss1DataIn;
reg [ DATA_BUS_WIDTH - 1 : 0 ] boss2DataIn;
reg boss1DataValidIn;
reg boss2DataValidIn;
reg [ DATA_BUS_WIDTH - 1 : 0 ] slave1DataIn;
reg [ DATA_BUS_WIDTH - 1 : 0 ] slave2DataIn;
reg [ DATA_BUS_WIDTH - 1 : 0 ] slave3DataIn;
reg slave1DataValidIn;
reg slave2DataValidIn;
reg slave3DataValidIn;
reg slave1WriteResponseIn;
reg slave2WriteResponseIn;
reg slave3WriteResponseIn;
reg slave1BusyIn;
reg slave2BusyIn;
reg slave3BusyIn;
wire [ DATA_BUS_WIDTH - 1 : 0 ] boss1DataOut;
wire [ DATA_BUS_WIDTH - 1 : 0 ] boss2DataOut;
wire boss1DataValidOut;
wire boss2DataValidOut;
wire boss1NoAddressOut;
wire boss2NoAddressOut;
wire slave1DataValidOut;
wire slave2DataValidOut;
wire slave3DataValidOut;
wire [ DATA_BUS_WIDTH - 1 : 0 ] slave1DataOut;
wire [ DATA_BUS_WIDTH - 1 : 0 ] slave2DataOut;
wire [ DATA_BUS_WIDTH - 1 : 0 ] slave3DataOut;
wire slave1AddrValidOut;
wire slave2AddrValidOut;
wire slave3AddrValidOut;
wire [ ADDR_BUS_WIDTH - 1 : 0 ] slave1AddrOut;
wire [ ADDR_BUS_WIDTH - 1 : 0 ] slave2AddrOut;
wire [ ADDR_BUS_WIDTH - 1 : 0 ] slave3AddrOut;
wire slave1ReadEnOut;
wire slave2ReadEnOut;
wire slave3ReadEnOut;
wire slave1WriteEnOut;
wire slave2WriteEnOut;
wire slave3WriteEnOut;
wire slave1DataReadyOut;
wire slave2DataReadyOut;
wire slave3DataReadyOut;
wire boss1DataAddrReadyOut;
wire boss2DataAddrReadyOut;
wire boss1TransIncompleteOut;
wire boss2TransIncompleteOut;
integer i1;
//////////////////////////////////////////////////////////////////////////////////
// Implementation
//////////////////////////////////////////////////////////////////////////////////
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
    clk                  = 1'b0;
    rst_reset            = 1'b0;
    reset                = 1'b0;
    // boss communicating ports
    boss1RequestIn       = 1'b0;
    boss2RequestIn       = 1'b0;
    boss1AddressIn       = { ADDR_BUS_WIDTH {1'b0} };
    boss2AddressIn       = { ADDR_BUS_WIDTH {1'b0} };
    boss1AddressValidIn  = 1'b0;
    boss2AddressValidIn  = 1'b0;
    boss1ReadIn          = 1'b0;
    boss2ReadIn          = 1'b0;
    boss1WriteIn         = 1'b0;
    boss2WriteIn         = 1'b0;
    boss1DataIn          = { DATA_BUS_WIDTH {1'b0} };
    boss2DataIn          = { DATA_BUS_WIDTH {1'b0} };
    boss1DataValidIn     = 1'b0;
    boss2DataValidIn     = 1'b0;
    // slave communicating ports
    slave1DataIn         = { DATA_BUS_WIDTH {1'b0} };
    slave2DataIn         = { DATA_BUS_WIDTH {1'b0} };
    slave3DataIn         = { DATA_BUS_WIDTH {1'b0} };
    slave1DataValidIn    = 1'b0;
    slave2DataValidIn    = 1'b0;
    slave3DataValidIn    = 1'b0;
    slave1WriteResponseIn = 1'b0;
    slave2WriteResponseIn = 1'b0;
    slave3WriteResponseIn = 1'b0;
    slave1BusyIn         = 1'b0;
    slave2BusyIn         = 1'b0;
    slave3BusyIn         = 1'b0;
    #20;
    rst_reset = 1'b1;
    #20;
    rst_reset = 1'b0;
    #20;
    rst_reset = 1'b1;
    reset     = 1'b1;
    #20;
    reset = 1'b0;
    #20;
    reset = 1'b1;
    #10;

    /////////////////////////////////////////////////////////////////////////////////
    boss1RequestIn      = 1'b1;
    boss2RequestIn      = 1'b1;
    boss1AddressIn      = 1055;
    boss2AddressIn      = 1300;
    boss1AddressValidIn = 1'b1;
    boss2AddressValidIn = 1'b1;
    boss1ReadIn         = 1'b1;
    boss2ReadIn         = 1'b1;
    boss1WriteIn        = 1'b0;
    boss2WriteIn        = 1'b0;
    boss1DataIn         = { DATA_BUS_WIDTH {1'b0} };
    boss2DataIn         = { DATA_BUS_WIDTH {1'b0} };
    boss1DataValidIn    = 1'b0;
    boss2DataValidIn    = 1'b0;
    $display("Master1 Addressing Address: ", boss1AddressIn);
    $display("Master2 Addressing Address: ", boss2AddressIn);
    if(boss1AddressIn >= SLAVE1_ADDR_RANGE_BEGIN && boss1AddressIn < SLAVE1_ADDR_RANGE_END)begin
        $display("Master1 wants to communicate with slave1!!!!");
    end
    else begin
        if(boss1AddressIn >= SLAVE2_ADDR_RANGE_BEGIN && boss1AddressIn < SLAVE2_ADDR_RANGE_END)begin
            $display("Master1 wants to communicate with slave2!!!!");
        end
        else begin
            if(boss1AddressIn >= SLAVE3_ADDR_RANGE_BEGIN && boss1AddressIn < SLAVE3_ADDR_RANGE_END)begin
                $display("Master1 wants to communicate with slave3!!!!");
            end
            else begin
                $display("Address is out of space!!!!");
            end
        end
    end
    if(boss2AddressIn >= SLAVE1_ADDR_RANGE_BEGIN && boss2AddressIn < SLAVE1_ADDR_RANGE_END)begin
        $display("Master2 wants to communicate with slave1!!!!");
    end
    else begin
        if(boss2AddressIn >= SLAVE2_ADDR_RANGE_BEGIN && boss2AddressIn < SLAVE2_ADDR_RANGE_END)begin
            $display("Master2 wants to communicate with slave2!!!!");
        end
        else begin
            if(boss2AddressIn >= SLAVE3_ADDR_RANGE_BEGIN && boss2AddressIn < SLAVE3_ADDR_RANGE_END)begin
                $display("Master2 wants to communicate with slave3!!!!");
            end
            else begin
                $display("Address is out of space!!!!");
            end
        end
    end
    // Wait till master interface is ready to receive data and address from master
    while(~boss1DataAddrReadyOut && ~boss2DataAddrReadyOut)begin
        @(posedge clk);
    end
    boss1RequestIn      = 1'b0;
    boss2RequestIn      = 1'b0;
    boss1AddressValidIn = 1'b0;
    boss2AddressValidIn = 1'b0;
    boss1DataValidIn    = 1'b0;
    boss2DataValidIn    = 1'b0;

    slave2BusyIn = 1'b1;
    #300;
    slave2BusyIn = 1'b0;

    /////////////////////////////////////////////////////////////////////////////////
    // Read data operation
    while(~slave1AddrValidOut && ~slave2AddrValidOut && ~slave3AddrValidOut)begin
        @(posedge clk);
    end
    if(slave1AddrValidOut)begin
        slave1DataIn      = randomBoundNum(DATA_BOUND);
        slave1DataValidIn = 1'b1;
    end
    else begin
        if(slave2AddrValidOut)begin
            slave2DataIn      = randomBoundNum(DATA_BOUND);
            slave2DataValidIn = 1'b1;
        end
        else begin
            if(slave3AddrValidOut)begin
                slave3DataIn      = randomBoundNum(DATA_BOUND);
                slave3DataValidIn = 1'b1;
            end
        end
    end
    while(slave1AddrValidOut || slave2AddrValidOut || slave3AddrValidOut)begin
        @(posedge clk);
    end
    slave1DataIn      = { DATA_BUS_WIDTH {1'b0} };
    slave2DataIn      = { DATA_BUS_WIDTH {1'b0} };
    slave3DataIn      = { DATA_BUS_WIDTH {1'b0} };
    slave1DataValidIn = 1'b0;
    slave2DataValidIn = 1'b0;
    slave3DataValidIn = 1'b0;
    while(~slave1AddrValidOut && ~slave2AddrValidOut && ~slave3AddrValidOut)begin
        @(posedge clk);
    end
    if(slave1AddrValidOut)begin
        slave1DataIn      = randomBoundNum(DATA_BOUND);
        slave1DataValidIn = 1'b1;
    end
    else begin
        if(slave2AddrValidOut)begin
            slave2DataIn      = randomBoundNum(DATA_BOUND);
            slave2DataValidIn = 1'b1;
        end
        else begin
            if(slave3AddrValidOut)begin
                slave3DataIn      = randomBoundNum(DATA_BOUND);
                slave3DataValidIn = 1'b1;
            end
        end
    end
    while(slave1AddrValidOut || slave2AddrValidOut || slave3AddrValidOut)begin
        @(posedge clk);
    end
    slave1DataIn      = { DATA_BUS_WIDTH {1'b0} };
    slave2DataIn      = { DATA_BUS_WIDTH {1'b0} };
    slave3DataIn      = { DATA_BUS_WIDTH {1'b0} };
    slave1DataValidIn = 1'b0;
    slave2DataValidIn = 1'b0;
    slave3DataValidIn = 1'b0;

end

top#(
    .MASTER_INT_STATE_REG_WIDTH(MASTER_INT_STATE_REG_WIDTH),
    .ADDR_DECODE_STATE_REG_WIDTH(ADDR_DECODE_STATE_REG_WIDTH),
    .NUM_OF_MASTERS(NUM_OF_MASTERS),
    .NUM_OF_SLAVES(NUM_OF_SLAVES),
    .DATA_BUS_WIDTH(DATA_BUS_WIDTH),
    .ADDR_BUS_WIDTH(ADDR_BUS_WIDTH),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .DATA_SERIAL_BIT_WIDTH(DATA_SERIAL_BIT_WIDTH),
    .SLAVE1_ADDR_RANGE_BEGIN(SLAVE1_ADDR_RANGE_BEGIN),
    .SLAVE1_ADDR_RANGE_END(SLAVE1_ADDR_RANGE_END),
    .SLAVE2_ADDR_RANGE_BEGIN(SLAVE2_ADDR_RANGE_BEGIN),
    .SLAVE2_ADDR_RANGE_END(SLAVE2_ADDR_RANGE_END),
    .SLAVE3_ADDR_RANGE_BEGIN(SLAVE3_ADDR_RANGE_BEGIN),
    .SLAVE3_ADDR_RANGE_END(SLAVE3_ADDR_RANGE_END)
)
top(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .boss1RequestIn(boss1RequestIn),
    .boss2RequestIn(boss2RequestIn),
    .boss1AddressIn(boss1AddressIn),
    .boss2AddressIn(boss2AddressIn),
    .boss1AddressValidIn(boss1AddressValidIn),
    .boss2AddressValidIn(boss2AddressValidIn),
    .boss1ReadIn(boss1ReadIn),
    .boss2ReadIn(boss2ReadIn),
    .boss1WriteIn(boss1WriteIn),
    .boss2WriteIn(boss2WriteIn),
    .boss1DataIn(boss1DataIn),
    .boss2DataIn(boss2DataIn),
    .boss1DataValidIn(boss1DataValidIn),
    .boss2DataValidIn(boss2DataValidIn),
    .slave1DataIn(slave1DataIn),
    .slave2DataIn(slave2DataIn),
    .slave3DataIn(slave3DataIn),
    .slave1DataValidIn(slave1DataValidIn),
    .slave2DataValidIn(slave2DataValidIn),
    .slave3DataValidIn(slave3DataValidIn),
    .slave1WriteResponseIn(slave1WriteResponseIn),
    .slave2WriteResponseIn(slave2WriteResponseIn),
    .slave3WriteResponseIn(slave3WriteResponseIn),
    .slave1BusyIn(slave1BusyIn),
    .slave2BusyIn(slave2BusyIn),
    .slave3BusyIn(slave3BusyIn),
    .boss1DataOut(boss1DataOut),
    .boss2DataOut(boss2DataOut),
    .boss1DataValidOut(boss1DataValidOut),
    .boss2DataValidOut(boss2DataValidOut),
    .slave1DataValidOut(slave1DataValidOut),
    .slave2DataValidOut(slave2DataValidOut),
    .slave3DataValidOut(slave3DataValidOut),
    .slave1DataOut(slave1DataOut),
    .slave2DataOut(slave2DataOut),
    .slave3DataOut(slave3DataOut),
    .slave1AddrValidOut(slave1AddrValidOut),
    .slave2AddrValidOut(slave2AddrValidOut),
    .slave3AddrValidOut(slave3AddrValidOut),
    .slave1AddrOut(slave1AddrOut),
    .slave2AddrOut(slave2AddrOut),
    .slave3AddrOut(slave3AddrOut),
    .slave1ReadEnOut(slave1ReadEnOut),
    .slave2ReadEnOut(slave2ReadEnOut),
    .slave3ReadEnOut(slave3ReadEnOut),
    .slave1WriteEnOut(slave1WriteEnOut),
    .slave2WriteEnOut(slave2WriteEnOut),
    .slave3WriteEnOut(slave3WriteEnOut),
    .slave1DataReadyOut(slave1DataReadyOut),
    .slave2DataReadyOut(slave2DataReadyOut),
    .slave3DataReadyOut(slave3DataReadyOut),
    .boss1DataAddrReadyOut(boss1DataAddrReadyOut),
    .boss2DataAddrReadyOut(boss2DataAddrReadyOut),
    .boss1NoAddressOut(boss1NoAddressOut),
    .boss2NoAddressOut(boss2NoAddressOut),
    .boss1TransIncompleteOut(boss1TransIncompleteOut),
    .boss2TransIncompleteOut(boss2TransIncompleteOut)
);
endmodule
