`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: ENTC, University of Moratuwa
// Author: Miyuru Thathsara | Nadarasar Bahavan
//
// Create Date: 12/17/2020 11:34:15 PM
// Design Name: Slave Interface
// Module Name: slaveInterface
// Project Name: System Bus
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////
module slaveInterface(
clk,
rst_reset,
reset,
dataIn,
slaveDataIn,
slaveDataValidIn,
addrValidIn,
addrIn,
busyIn,
releasedIn,
slaveWriteResponseIn,
dataOut,
slaveDataValidOut,
slaveDataOut,
slaveAddrValidOut,
slaveAddrOut,
splitOut,
unsplitOut,
slaveReadEnOut,
slaveWriteEnOut,
slaveDataReadyOut,
addrReadyOut,
addrDoneOut,
preSwapOut,
swapGrantOut
);
`include "log.v"
//////////////////////////////////////////////////////////////////////////////////
// Parameters
//////////////////////////////////////////////////////////////////////////////////
parameter DATA_BUS_WIDTH        = 16;
parameter ADDR_BUS_WIDTH        = 16;
parameter ADDR_SERIAL_BIT_WIDTH = 19;
parameter DATA_SERIAL_BIT_WIDTH = 17;
//////////////////////////////////////////////////////////////////////////////////
// Local Parameters
//////////////////////////////////////////////////////////////////////////////////
localparam CASE_REG_BIT_WIDTH       = 3;
localparam IDLE_STATE               = 3'b000;
localparam JUNCTION_STATE           = 3'b001;
localparam SPLIT_STATE              = 3'b010;
localparam UNSPLIT_STATE            = 3'b011;
localparam FETCH_DATA_STATE         = 3'b100;
localparam READ_SWAP_STATE          = 3'b101;
localparam WRITE_SWAP_STATE         = 3'b110;
localparam WRITE_COMPLETE_STATE     = 3'b111;
localparam READ_CASE_REG_BIT_WIDTH  = 1;
localparam PUT_ADDR_STATE           = 1'b0;
localparam DATA_WAIT_STATE          = 1'b1;
localparam SWAP_COUNTER_WIDTH       = count2width(DATA_BUS_WIDTH + 1);
localparam ADDR_IN_BIT_WIDTH        = ADDR_SERIAL_BIT_WIDTH - 1;
//////////////////////////////////////////////////////////////////////////////////
// I/O pins
//////////////////////////////////////////////////////////////////////////////////
input clk;
input rst_reset;
input reset;
input dataIn;
input [ DATA_BUS_WIDTH - 1 : 0 ] slaveDataIn;
input slaveDataValidIn;
input addrValidIn;
input [ ADDR_IN_BIT_WIDTH - 1 : 0 ] addrIn;
input busyIn;
input releasedIn;
input slaveWriteResponseIn;
output dataOut;
output reg slaveDataValidOut;
output reg [ DATA_BUS_WIDTH - 1 : 0 ] slaveDataOut;
output reg slaveAddrValidOut;
output reg [ ADDR_BUS_WIDTH - 1 : 0 ] slaveAddrOut;
output reg splitOut;
output reg unsplitOut;
output reg slaveReadEnOut;
output reg slaveWriteEnOut;
output reg slaveDataReadyOut;
output reg addrReadyOut;
output reg addrDoneOut;
output reg preSwapOut;
output reg swapGrantOut;
//////////////////////////////////////////////////////////////////////////////////
// Wires and Registers
//////////////////////////////////////////////////////////////////////////////////
reg [ CASE_REG_BIT_WIDTH - 1 : 0 ] case_reg;
reg [ READ_CASE_REG_BIT_WIDTH - 1 : 0 ] read_case_reg;
reg [ DATA_SERIAL_BIT_WIDTH - 1 : 0 ] data_reg;
reg [ SWAP_COUNTER_WIDTH - 1 : 0 ] swap_counter;
reg swap_counter_flag;
reg reset_a;
reg reset_b;
reg [ ADDR_IN_BIT_WIDTH - 1 : 0 ] addr_integrate_reg;
wire reset_wire;
//////////////////////////////////////////////////////////////////////////////////
// Implementation
//////////////////////////////////////////////////////////////////////////////////
assign reset_wire = reset | reset_b;
assign dataOut    = data_reg[ DATA_SERIAL_BIT_WIDTH - 1 ];
always@(posedge clk)begin
    if(~rst_reset)begin
        reset_a <= 1'b0;
        reset_b <= 1'b0;
    end
    else begin
        reset_a <= reset;
        reset_b <= reset_a;
    end
end
always@(posedge clk or negedge reset_wire)begin
    if(~reset_wire)begin
        slaveDataValidOut   <= 1'b0;
        slaveDataOut        <= { DATA_BUS_WIDTH {1'b0} };
        slaveAddrValidOut   <= 1'b0;
        slaveAddrOut        <= { ADDR_BUS_WIDTH {1'b0} };
        splitOut            <= 1'b0;
        unsplitOut          <= 1'b0;
        slaveDataReadyOut   <= 1'b0;
        addrReadyOut        <= 1'b0;
        slaveReadEnOut      <= 1'b0;
        slaveWriteEnOut     <= 1'b0;
        data_reg            <= { DATA_SERIAL_BIT_WIDTH {1'b0} };
        addr_integrate_reg  <= { ADDR_IN_BIT_WIDTH {1'b0} };
        read_case_reg       <= 1'b0;
        case_reg            <= { CASE_REG_BIT_WIDTH {1'b0} };
        swap_counter        <= { SWAP_COUNTER_WIDTH {1'b0} };
        swap_counter_flag   <= 1'b0;
        addrDoneOut         <= 1'b0;
        preSwapOut          <= 1'b0;
        swapGrantOut        <= 1'b0;
    end
    else begin
        case(case_reg)
        IDLE_STATE:
        begin
            if(addrReadyOut)begin
                if(addrValidIn)begin
                    addr_integrate_reg <= addrIn;
                    addrReadyOut       <= 1'b0;
                    addrDoneOut        <= 1'b1;
                    case_reg           <= JUNCTION_STATE;
                end
                else begin
                    addrReadyOut <= 1'b1;
                    addrDoneOut  <= 1'b0;
                    case_reg     <= IDLE_STATE;
                end
            end
            else begin
                addrReadyOut <= 1'b1;
                addrDoneOut  <= 1'b0;
                case_reg     <= IDLE_STATE;
            end
        end
        JUNCTION_STATE:
        begin
            unsplitOut <= 1'b0;
            if(busyIn)begin
                swapGrantOut <= 1'b0;
                splitOut     <= 1'b1;
                case_reg     <= SPLIT_STATE;
            end
            else begin
                splitOut <= 1'b0;
                if(addr_integrate_reg[ ADDR_IN_BIT_WIDTH - 1 ])begin
                    swapGrantOut <= 1'b1;
                    case_reg     <= FETCH_DATA_STATE;
                end
                else begin
                    if(addr_integrate_reg[ADDR_IN_BIT_WIDTH - 2])begin
                        swapGrantOut <= 1'b1;
                        case_reg     <= WRITE_SWAP_STATE;
                    end
                    else begin
                        swapGrantOut       <= 1'b0;
                        addrReadyOut       <= 1'b1;
                        addrDoneOut        <= 1'b0;
                        case_reg           <= IDLE_STATE;
                        addr_integrate_reg <= { ADDR_IN_BIT_WIDTH {1'b0} };
                    end
                end
            end
        end
        SPLIT_STATE:
        begin
            splitOut <= 1'b1;
            if(~busyIn)begin
                case_reg <= UNSPLIT_STATE;
            end
            else begin
                case_reg <= SPLIT_STATE;
            end
        end
        UNSPLIT_STATE:
        begin
            if(releasedIn)begin
                unsplitOut <= 1'b0;
                splitOut   <= 1'b0;
                case_reg   <= JUNCTION_STATE;
            end
            else begin
                unsplitOut <= 1'b1;
                splitOut   <= 1'b1;
                case_reg   <= UNSPLIT_STATE;
            end
        end
        FETCH_DATA_STATE:
        begin
            case(read_case_reg)
            PUT_ADDR_STATE:
            begin
                slaveReadEnOut    <= 1'b1;
                slaveDataReadyOut <= 1'b1;
                slaveAddrOut      <= addr_integrate_reg[ ADDR_IN_BIT_WIDTH - 3 : 0 ];
                slaveAddrValidOut <= 1'b1;
                read_case_reg     <= DATA_WAIT_STATE;
                case_reg          <= FETCH_DATA_STATE;
            end
            DATA_WAIT_STATE:
            begin
                if(slaveDataValidIn)begin
                    preSwapOut        <= 1'b1;
                    slaveReadEnOut    <= 1'b0;
                    slaveDataReadyOut <= 1'b0;
                    slaveAddrValidOut <= 1'b0;
                    slaveAddrOut      <= { ADDR_BUS_WIDTH {1'b0} };
                    data_reg          <= { 1'b1, slaveDataIn };
                    read_case_reg     <= PUT_ADDR_STATE;
                    case_reg          <= READ_SWAP_STATE;
                    swap_counter      <= { SWAP_COUNTER_WIDTH {1'b0} };
                end
                else begin
                    read_case_reg <= DATA_WAIT_STATE;
                    case_reg      <= FETCH_DATA_STATE;
                end
            end
            endcase
        end
        READ_SWAP_STATE:
        begin
            if(swap_counter == 0)begin
                swap_counter <= swap_counter + 1'b1;
                preSwapOut   <= 1'b1;
                case_reg     <= READ_SWAP_STATE;
            end
            else begin
                if(swap_counter < DATA_SERIAL_BIT_WIDTH)begin
                    swap_counter <= swap_counter + 1'b1;
                    data_reg     <= data_reg << 1;
                    preSwapOut   <= 1'b1;
                    case_reg     <= READ_SWAP_STATE;
                end
                else begin
                    swapGrantOut       <= 1'b0;
                    addr_integrate_reg <= { ADDR_IN_BIT_WIDTH {1'b0} };
                    addrReadyOut       <= 1'b1;
                    addrDoneOut        <= 1'b0;
                    preSwapOut         <= 1'b0;
                    data_reg           <= { DATA_SERIAL_BIT_WIDTH {1'b0} };
                    swap_counter       <= { SWAP_COUNTER_WIDTH {1'b0} };
                    case_reg           <= IDLE_STATE;
                end
            end
        end
        WRITE_SWAP_STATE:
        begin
            if(swap_counter_flag)begin
                if(swap_counter < DATA_SERIAL_BIT_WIDTH)begin
                    swap_counter  <= swap_counter + 1'b1;
                    data_reg      <= data_reg << 1;
                    preSwapOut    <= 1'b1;
                    data_reg[0]   <= dataIn;
                    case_reg      <= WRITE_SWAP_STATE;
                end
                else begin
                    swapGrantOut      <= 1'b0;
                    swap_counter_flag <= 1'b0;
                    swap_counter      <= { SWAP_COUNTER_WIDTH {1'b0} };
                    slaveWriteEnOut   <= 1'b1;
                    slaveDataOut      <= data_reg[ DATA_SERIAL_BIT_WIDTH - 2 : 0 ];
                    slaveAddrOut      <= addr_integrate_reg[ ADDR_IN_BIT_WIDTH - 3 : 0 ];
                    slaveDataValidOut <= 1'b1;
                    slaveAddrValidOut <= 1'b1;
                    preSwapOut        <= 1'b0;
                    case_reg          <= WRITE_COMPLETE_STATE;
                end
            end
            else begin
                if(dataIn)begin
                    swap_counter_flag <= 1'b1;
                    swap_counter      <= { SWAP_COUNTER_WIDTH {1'b0} };
                    preSwapOut        <= 1'b1;
                end
                case_reg <= WRITE_SWAP_STATE;
            end
        end
        WRITE_COMPLETE_STATE:
        begin
            if(slaveWriteResponseIn)begin
                addr_integrate_reg <= { ADDR_IN_BIT_WIDTH {1'b0} };
                slaveWriteEnOut    <= 1'b0;
                slaveDataOut       <= { DATA_BUS_WIDTH {1'b0} };
                slaveAddrOut       <= { ADDR_BUS_WIDTH {1'b0} };
                slaveDataValidOut  <= 1'b0;
                slaveAddrValidOut  <= 1'b0;
                addrReadyOut       <= 1'b1;
                addrDoneOut        <= 1'b0;
                data_reg           <= { DATA_SERIAL_BIT_WIDTH {1'b0} };
                case_reg           <= IDLE_STATE;
            end
            else begin
                case_reg <= WRITE_COMPLETE_STATE;
            end
        end
        endcase
    end
end
endmodule
