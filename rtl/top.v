`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: ENTC, University of Moratuwa
// Author: Miyuru Thathsara | Nadarasar Bahavan
//
// Create Date: 12/17/2020 02:15:54 AM
// Design Name: Top module
// Module Name: top
// Project Name: System Bus
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////
module top(
clk,
rst_reset,
reset,
boss1RequestIn,
boss2RequestIn,
boss1AddressIn,
boss2AddressIn,
boss1AddressValidIn,
boss2AddressValidIn,
boss1ReadIn,
boss2ReadIn,
boss1WriteIn,
boss2WriteIn,
boss1DataIn,
boss2DataIn,
boss1DataValidIn,
boss2DataValidIn,
slave1DataIn,
slave2DataIn,
slave3DataIn,
slave1DataValidIn,
slave2DataValidIn,
slave3DataValidIn,
slave1WriteResponseIn,
slave2WriteResponseIn,
slave3WriteResponseIn,
slave1BusyIn,
slave2BusyIn,
slave3BusyIn,
boss1DataOut,
boss2DataOut,
boss1DataValidOut,
boss2DataValidOut,
slave1DataValidOut,
slave2DataValidOut,
slave3DataValidOut,
slave1DataOut,
slave2DataOut,
slave3DataOut,
slave1AddrValidOut,
slave2AddrValidOut,
slave3AddrValidOut,
slave1AddrOut,
slave2AddrOut,
slave3AddrOut,
slave1ReadEnOut,
slave2ReadEnOut,
slave3ReadEnOut,
slave1WriteEnOut,
slave2WriteEnOut,
slave3WriteEnOut,
slave1DataReadyOut,
slave2DataReadyOut,
slave3DataReadyOut,
boss1DataAddrReadyOut,
boss2DataAddrReadyOut,
boss1NoAddressOut,
boss2NoAddressOut,
boss1TransIncompleteOut,
boss2TransIncompleteOut
);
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
localparam ADDR_OUT_BIT_WIDTH = ADDR_SERIAL_BIT_WIDTH - 1;
//////////////////////////////////////////////////////////////////////////////////
// I/O Pins
//////////////////////////////////////////////////////////////////////////////////
input clk;
input rst_reset;
input reset;
input boss1RequestIn;
input boss2RequestIn;
input [ ADDR_BUS_WIDTH - 1 : 0 ] boss1AddressIn;
input [ ADDR_BUS_WIDTH - 1 : 0 ] boss2AddressIn;
input boss1AddressValidIn;
input boss2AddressValidIn;
input boss1ReadIn;
input boss2ReadIn;
input boss1WriteIn;
input boss2WriteIn;
input [ DATA_BUS_WIDTH - 1 : 0 ] boss1DataIn;
input [ DATA_BUS_WIDTH - 1 : 0 ] boss2DataIn;
input boss1DataValidIn;
input boss2DataValidIn;
input [ DATA_BUS_WIDTH - 1 : 0 ] slave1DataIn;
input [ DATA_BUS_WIDTH - 1 : 0 ] slave2DataIn;
input [ DATA_BUS_WIDTH - 1 : 0 ] slave3DataIn;
input slave1DataValidIn;
input slave2DataValidIn;
input slave3DataValidIn;
input slave1WriteResponseIn;
input slave2WriteResponseIn;
input slave3WriteResponseIn;
input slave1BusyIn;
input slave2BusyIn;
input slave3BusyIn;
output [ DATA_BUS_WIDTH - 1 : 0 ] boss1DataOut;
output [ DATA_BUS_WIDTH - 1 : 0 ] boss2DataOut;
output boss1DataValidOut;
output boss2DataValidOut;
output slave1DataValidOut;
output slave2DataValidOut;
output slave3DataValidOut;
output [ DATA_BUS_WIDTH - 1 : 0 ] slave1DataOut;
output [ DATA_BUS_WIDTH - 1 : 0 ] slave2DataOut;
output [ DATA_BUS_WIDTH - 1 : 0 ] slave3DataOut;
output slave1AddrValidOut;
output slave2AddrValidOut;
output slave3AddrValidOut;
output [ ADDR_BUS_WIDTH - 1 : 0 ] slave1AddrOut;
output [ ADDR_BUS_WIDTH - 1 : 0 ] slave2AddrOut;
output [ ADDR_BUS_WIDTH - 1 : 0 ] slave3AddrOut;
output slave1ReadEnOut;
output slave2ReadEnOut;
output slave3ReadEnOut;
output slave1WriteEnOut;
output slave2WriteEnOut;
output slave3WriteEnOut;
output slave1DataReadyOut;
output slave2DataReadyOut;
output slave3DataReadyOut;
output boss1DataAddrReadyOut;
output boss2DataAddrReadyOut;
output boss1NoAddressOut;
output boss2NoAddressOut;
output boss1TransIncompleteOut;
output boss2TransIncompleteOut;
//////////////////////////////////////////////////////////////////////////////////
// Wires and Registers
//////////////////////////////////////////////////////////////////////////////////
wire master1_request;
wire master2_request;
wire master1_split_state;
wire master2_split_state;
wire master1_grant_access;
wire master2_grant_access;
wire slave1_split;
wire slave2_split;
wire slave3_split;
wire slave1_unsplit;
wire slave2_unsplit;
wire slave3_unsplit;
reg master1_data_in;
reg master2_data_in;
wire master1_data_out;
wire master2_data_out;
wire slave1_data_out;
wire slave2_data_out;
wire slave3_data_out;
wire slave1_addr_ready;
wire slave2_addr_ready;
wire slave3_addr_ready;
wire slave1_preswap;
wire slave2_preswap;
wire slave3_preswap;
wire boss1_released;
wire boss2_released;
wire slave1_addr_valid;
wire slave2_addr_valid;
wire slave3_addr_valid;
wire [ ADDR_OUT_BIT_WIDTH - 1 : 0 ] slave1_addr;
wire [ ADDR_OUT_BIT_WIDTH - 1 : 0 ] slave2_addr;
wire [ ADDR_OUT_BIT_WIDTH - 1 : 0 ] slave3_addr;
wire slave1_done;
wire slave2_done;
wire slave3_done;
wire addrdecode1_ready;
wire addrdecode2_ready;
wire addrdecode3_ready;
wire master1_addr_out;
wire master2_addr_out;
wire master1_split;
wire master2_split;
wire slave1_hit;
wire slave2_hit;
wire slave3_hit;
wire slave1_swap_grant;
wire slave2_swap_grant;
wire slave3_swap_grant;
wire slave1_released;
wire slave2_released;
wire slave3_released;
wire master1_no_address;
wire master2_no_address;
wire slave1_not_hit;
wire slave2_not_hit;
wire slave3_not_hit;
wire master1_arbitor_slave_split;
wire master2_arbitor_slave_split;
wire [ NUM_OF_MASTERS - 1 : 0 ] master_arbitor_slave_split_wire;
wire [ NUM_OF_SLAVES - 1 : 0 ] swap_grant_wire;
wire [ NUM_OF_SLAVES - 1 : 0 ] slave_hit_wire;
wire [ NUM_OF_MASTERS - 1 : 0 ] m_split_wire;
reg master2slave_addr;
wire preswap_wire;
wire addrdecode_ready_wire;
wire [ NUM_OF_SLAVES - 1 : 0 ] split_wire;
wire [ NUM_OF_SLAVES - 1 : 0 ] unsplit_wire;
wire dismissed_wire;
wire [ NUM_OF_MASTERS - 1 : 0 ] master_released_wire;
wire [ NUM_OF_SLAVES - 1 : 0 ] slave_released_wire;
wire [ NUM_OF_MASTERS - 1 : 0 ] request_wire;
wire [ NUM_OF_MASTERS - 1 : 0 ] master_split_state_wire;
wire [ NUM_OF_MASTERS - 1 : 0 ] grant_access_wire;
reg master2slave_data;
wire slave2master_data;
wire [ NUM_OF_MASTERS - 1 : 0 ] master_no_address;
wire [ NUM_OF_SLAVES - 1 : 0 ] slave_not_hit;
//////////////////////////////////////////////////////////////////////////////////
// Implementation
//////////////////////////////////////////////////////////////////////////////////
assign request_wire                    = { master1_request, master2_request };
assign master_split_state_wire         = { master1_split_state, master2_split_state };
assign master1_grant_access            = grant_access_wire[1];
assign master2_grant_access            = grant_access_wire[0];
assign split_wire                      = { slave1_split, slave2_split, slave3_split };
assign master1_split                   = m_split_wire[1];
assign master2_split                   = m_split_wire[0];
assign unsplit_wire                    = { slave1_unsplit, slave2_unsplit, slave3_unsplit };
assign dismissed_wire                  = boss1DataValidOut | boss2DataValidOut;
assign slave2master_data               = slave1_data_out | slave2_data_out | slave3_data_out;
assign addrdecode_ready_wire           = addrdecode1_ready | addrdecode2_ready | addrdecode3_ready;
assign preswap_wire                    = slave1_preswap | slave2_preswap | slave3_preswap;
assign boss1_released                  = master_released_wire[1];
assign boss2_released                  = master_released_wire[0];
assign slave1_released                 = slave_released_wire[2];
assign slave2_released                 = slave_released_wire[1];
assign slave3_released                 = slave_released_wire[0];
assign slave_hit_wire                  = { slave1_hit, slave2_hit, slave3_hit };
assign swap_grant_wire                 = { slave1_swap_grant, slave2_swap_grant, slave3_swap_grant };
assign master1_no_address              = master_no_address[1];
assign master2_no_address              = master_no_address[0];
assign slave_not_hit                   = { slave1_not_hit, slave2_not_hit, slave3_not_hit };
assign master1_arbitor_slave_split     = master_arbitor_slave_split_wire[1];
assign master2_arbitor_slave_split     = master_arbitor_slave_split_wire[0];
always@(*)begin
    if(grant_access_wire[1] == 1'b1)begin
        master2slave_data = master1_data_out;
        master2slave_addr = master1_addr_out;
        master1_data_in   = slave2master_data;
    end
    else begin
        if(grant_access_wire[0] == 1'b1)begin
            master2slave_data = master2_data_out;
            master2slave_addr = master2_addr_out;
            master2_data_in   = slave2master_data;
        end
        else begin
            master1_data_in   = 1'b0;
            master2_data_in   = 1'b0;
            master2slave_data = 1'b0;
            master2slave_addr = 1'b0;
        end
    end
end
busArbitor#(
    .NUM_OF_MASTERS(NUM_OF_MASTERS),
    .NUM_OF_SLAVES(NUM_OF_SLAVES)
)
busArbitor(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .requestIn(request_wire),
    .splitIn(split_wire),
    .unsplitIn(unsplit_wire),
    .dismissedIn(dismissed_wire),
    .masterReleasedOut(master_released_wire),
    .slaveReleasedOut(slave_released_wire),
    .masterSplitStateIn(master_split_state_wire),
    .slaveHitIn(slave_hit_wire),
    .slaveNotHitIn(slave_not_hit),
    .swapGrantIn(swap_grant_wire),
    .grantAccessOut(grant_access_wire),
    .mSplitOut(m_split_wire),
    .noAddressOut(master_no_address),
    .slaveSplitOut(master_arbitor_slave_split_wire)
);
masterInterface#(
    .STATE_REG_WIDTH(MASTER_INT_STATE_REG_WIDTH),
    .DATA_BUS_WIDTH(DATA_BUS_WIDTH),
    .ADDR_BUS_WIDTH(ADDR_BUS_WIDTH),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .DATA_SERIAL_BIT_WIDTH(DATA_SERIAL_BIT_WIDTH)
)
masterInterface_1(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .bossRequestIn(boss1RequestIn),
    .bossAddressIn(boss1AddressIn),
    .bossAddressValidIn(boss1AddressValidIn),
    .bossReadIn(boss1ReadIn),
    .bossWriteIn(boss1WriteIn),
    .bossDataIn(boss1DataIn),
    .bossDataValidIn(boss1DataValidIn),
    .splitIn(master1_split),
    .grantAccessIn(master1_grant_access),
    .preSwapIn(preswap_wire),
    .releasedIn(boss1_released),
    .dataIn(master1_data_in),
    .addrReadyIn(addrdecode_ready_wire),
    .noAddressIn(master1_no_address),
    .slaveSplitIn(master1_arbitor_slave_split),
    .noAddressOut(boss1NoAddressOut),
    .dataAddrReadyOut(boss1DataAddrReadyOut),
    .masterSplitOut(master1_split_state),
    .bossDataOut(boss1DataOut),
    .dataOut(master1_data_out),
    .requestOut(master1_request),
    .addrOut(master1_addr_out),
    .endOut(boss1DataValidOut),
    .transIncompleteOut(boss1TransIncompleteOut)
);
masterInterface#(
    .STATE_REG_WIDTH(MASTER_INT_STATE_REG_WIDTH),
    .DATA_BUS_WIDTH(DATA_BUS_WIDTH),
    .ADDR_BUS_WIDTH(ADDR_BUS_WIDTH),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .DATA_SERIAL_BIT_WIDTH(DATA_SERIAL_BIT_WIDTH)
)
masterInterface_2(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .bossRequestIn(boss2RequestIn),
    .bossAddressIn(boss2AddressIn),
    .bossAddressValidIn(boss2AddressValidIn),
    .bossReadIn(boss2ReadIn),
    .bossWriteIn(boss2WriteIn),
    .bossDataIn(boss2DataIn),
    .bossDataValidIn(boss2DataValidIn),
    .splitIn(master2_split),
    .grantAccessIn(master2_grant_access),
    .preSwapIn(preswap_wire),
    .releasedIn(boss2_released),
    .dataIn(master2_data_in),
    .addrReadyIn(addrdecode_ready_wire),
    .noAddressIn(master2_no_address),
    .slaveSplitIn(master2_arbitor_slave_split),
    .noAddressOut(boss2NoAddressOut),
    .dataAddrReadyOut(boss2DataAddrReadyOut),
    .masterSplitOut(master2_split_state),
    .bossDataOut(boss2DataOut),
    .dataOut(master2_data_out),
    .requestOut(master2_request),
    .addrOut(master2_addr_out),
    .endOut(boss2DataValidOut),
    .transIncompleteOut(boss2TransIncompleteOut)
);
addrDecode#(
    .STATE_REG_WIDTH(ADDR_DECODE_STATE_REG_WIDTH),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .ADDR_RANGE_BEGIN(SLAVE1_ADDR_RANGE_BEGIN),
    .ADDR_RANGE_END(SLAVE1_ADDR_RANGE_END)
)
addrDecode_1(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .addrIn(master2slave_addr),
    .splitIn(slave1_split),
    .doneIn(slave1_done),
    .addrReadyIn(slave1_addr_ready),
    .addrOut(slave1_addr),
    .addrValidOut(slave1_addr_valid),
    .stateRegOut(),
    .ackSignalOut(),
    .readyOut(addrdecode1_ready),
    .slaveHitOut(slave1_hit),
    .slaveNotHitOut(slave1_not_hit)
);
slaveInterface#(
    .DATA_BUS_WIDTH(DATA_BUS_WIDTH),
    .ADDR_BUS_WIDTH(ADDR_BUS_WIDTH),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .DATA_SERIAL_BIT_WIDTH(DATA_SERIAL_BIT_WIDTH)
)
slaveInterface_1(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .dataIn(master2slave_data),
    .slaveDataIn(slave1DataIn),
    .slaveDataValidIn(slave1DataValidIn),
    .addrValidIn(slave1_addr_valid),
    .addrIn(slave1_addr),
    .busyIn(slave1BusyIn),
    .releasedIn(slave1_released),
    .slaveWriteResponseIn(slave1WriteResponseIn),
    .dataOut(slave1_data_out),
    .slaveDataValidOut(slave1DataValidOut),
    .slaveDataOut(slave1DataOut),
    .slaveAddrValidOut(slave1AddrValidOut),
    .slaveAddrOut(slave1AddrOut),
    .splitOut(slave1_split),
    .unsplitOut(slave1_unsplit),
    .slaveReadEnOut(slave1ReadEnOut),
    .slaveWriteEnOut(slave1WriteEnOut),
    .slaveDataReadyOut(slave1DataReadyOut),
    .addrReadyOut(slave1_addr_ready),
    .addrDoneOut(slave1_done),
    .preSwapOut(slave1_preswap),
    .swapGrantOut(slave1_swap_grant)
);
addrDecode#(
    .STATE_REG_WIDTH(ADDR_DECODE_STATE_REG_WIDTH),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .ADDR_RANGE_BEGIN(SLAVE2_ADDR_RANGE_BEGIN),
    .ADDR_RANGE_END(SLAVE2_ADDR_RANGE_END)
)
addrDecode_2(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .addrIn(master2slave_addr),
    .splitIn(slave2_split),
    .doneIn(slave2_done),
    .addrReadyIn(slave2_addr_ready),
    .addrOut(slave2_addr),
    .addrValidOut(slave2_addr_valid),
    .stateRegOut(),
    .ackSignalOut(),
    .readyOut(addrdecode2_ready),
    .slaveHitOut(slave2_hit),
    .slaveNotHitOut(slave2_not_hit)
);
slaveInterface#(
    .DATA_BUS_WIDTH(DATA_BUS_WIDTH),
    .ADDR_BUS_WIDTH(ADDR_BUS_WIDTH),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .DATA_SERIAL_BIT_WIDTH(DATA_SERIAL_BIT_WIDTH)
)
slaveInterface_2(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .dataIn(master2slave_data),
    .slaveDataIn(slave2DataIn),
    .slaveDataValidIn(slave2DataValidIn),
    .addrValidIn(slave2_addr_valid),
    .addrIn(slave2_addr),
    .busyIn(slave2BusyIn),
    .releasedIn(slave2_released),
    .slaveWriteResponseIn(slave2WriteResponseIn),
    .dataOut(slave2_data_out),
    .slaveDataValidOut(slave2DataValidOut),
    .slaveDataOut(slave2DataOut),
    .slaveAddrValidOut(slave2AddrValidOut),
    .slaveAddrOut(slave2AddrOut),
    .splitOut(slave2_split),
    .unsplitOut(slave2_unsplit),
    .slaveReadEnOut(slave2ReadEnOut),
    .slaveWriteEnOut(slave2WriteEnOut),
    .slaveDataReadyOut(slave2DataReadyOut),
    .addrReadyOut(slave2_addr_ready),
    .addrDoneOut(slave2_done),
    .preSwapOut(slave2_preswap),
    .swapGrantOut(slave2_swap_grant)
);
addrDecode#(
    .STATE_REG_WIDTH(ADDR_DECODE_STATE_REG_WIDTH),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .ADDR_RANGE_BEGIN(SLAVE3_ADDR_RANGE_BEGIN),
    .ADDR_RANGE_END(SLAVE3_ADDR_RANGE_END)
)
addrDecode_3(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .addrIn(master2slave_addr),
    .splitIn(slave3_split),
    .doneIn(slave3_done),
    .addrReadyIn(slave3_addr_ready),
    .addrOut(slave3_addr),
    .addrValidOut(slave3_addr_valid),
    .stateRegOut(),
    .ackSignalOut(),
    .readyOut(addrdecode3_ready),
    .slaveHitOut(slave3_hit),
    .slaveNotHitOut(slave3_not_hit)
);
slaveInterface#(
    .DATA_BUS_WIDTH(DATA_BUS_WIDTH),
    .ADDR_BUS_WIDTH(ADDR_BUS_WIDTH),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .DATA_SERIAL_BIT_WIDTH(DATA_SERIAL_BIT_WIDTH)
)
slaveInterface_3(
    .clk(clk),
    .rst_reset(rst_reset),
    .reset(reset),
    .dataIn(master2slave_data),
    .slaveDataIn(slave3DataIn),
    .slaveDataValidIn(slave3DataValidIn),
    .addrValidIn(slave3_addr_valid),
    .addrIn(slave3_addr),
    .busyIn(slave3BusyIn),
    .releasedIn(slave3_released),
    .slaveWriteResponseIn(slave3WriteResponseIn),
    .dataOut(slave3_data_out),
    .slaveDataValidOut(slave3DataValidOut),
    .slaveDataOut(slave3DataOut),
    .slaveAddrValidOut(slave3AddrValidOut),
    .slaveAddrOut(slave3AddrOut),
    .splitOut(slave3_split),
    .unsplitOut(slave3_unsplit),
    .slaveReadEnOut(slave3ReadEnOut),
    .slaveWriteEnOut(slave3WriteEnOut),
    .slaveDataReadyOut(slave3DataReadyOut),
    .addrReadyOut(slave3_addr_ready),
    .addrDoneOut(slave3_done),
    .preSwapOut(slave3_preswap),
    .swapGrantOut(slave3_swap_grant)
);
endmodule
