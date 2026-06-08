`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: ENTC, University of Moratuwa
// Author: Miyuru Thathsara | Nadarasar Bahavan
//
// Create Date: 12/16/2020 04:51:49 PM
// Design Name: Address Decoder
// Module Name: masterInterface
// Project Name: System Bus
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////
module masterInterface(
clk,
rst_reset,
reset,
bossRequestIn,
bossAddressIn,
bossAddressValidIn,
bossReadIn,
bossWriteIn,
bossDataIn,
bossDataValidIn,
splitIn,
grantAccessIn,
preSwapIn,
releasedIn,
dataIn,
addrReadyIn,
noAddressIn,
slaveSplitIn,
noAddressOut,
dataAddrReadyOut,
masterSplitOut,
bossDataOut,
dataOut,
requestOut,
addrOut,
endOut,
transIncompleteOut
);
`include "log.v"
/////////////////////////////////////////////////////////////////////////////////
// Parameters
/////////////////////////////////////////////////////////////////////////////////
parameter STATE_REG_WIDTH       = 3;
parameter DATA_BUS_WIDTH        = 16;
parameter ADDR_BUS_WIDTH        = 16;
parameter ADDR_SERIAL_BIT_WIDTH = 19;
parameter DATA_SERIAL_BIT_WIDTH = 17;
//////////////////////////////////////////////////////////////////////////////////
// Local Parameters
//////////////////////////////////////////////////////////////////////////////////
localparam CASE_REG_BIT_WIDTH   = 3;
localparam IDLE_STATE           = 3'b000;
localparam REQUESTING_STATE     = 3'b001;
localparam ADDRESSING_STATE     = 3'b010;
localparam JUNCTION_STATE       = 3'b011;
localparam SPLITROOM_STATE      = 3'b100;
localparam SWAP_STATE           = 3'b110;
localparam COMPLETE             = 3'b111;
localparam ADDR_COUNTER_WIDTH   = count2width(ADDR_SERIAL_BIT_WIDTH);
localparam DATA_COUNTER_WIDTH   = count2width(DATA_SERIAL_BIT_WIDTH);
//////////////////////////////////////////////////////////////////////////////////
// I/O Configuration
//////////////////////////////////////////////////////////////////////////////////
input clk;
input rst_reset;
input reset;
// Communication with the Module Side
input bossRequestIn; // Boss Makes a request here using this. It pulls it up.
input [ ADDR_BUS_WIDTH - 1 : 0 ] bossAddressIn; //Boss loads the 'Address' of the Slave here.
input bossAddressValidIn;
input bossReadIn;
input bossWriteIn;
input [ DATA_BUS_WIDTH - 1 : 0 ] bossDataIn; //If the Boss wants a 'wr_wire' operation done, it will send the data in here.
input bossDataValidIn;
input grantAccessIn;
input preSwapIn;
input releasedIn; //Message from Arbiter indicating the master has been released.
input splitIn;
input dataIn;
input addrReadyIn;
input noAddressIn;
input slaveSplitIn;
output reg noAddressOut;
output reg dataAddrReadyOut;
output reg requestOut;
//Interfaces from the Slave side. (SPLIT OPs)
output reg masterSplitOut; //(You are indicating the bus that you are in a SPLIT state)
output dataOut;
output [ DATA_BUS_WIDTH - 1 : 0 ] bossDataOut;
output addrOut;
output reg endOut;
output reg transIncompleteOut;
/////////////////////////////////////////////////////////////////////////////////
// Wires & Registers
/////////////////////////////////////////////////////////////////////////////////
reg [ DATA_SERIAL_BIT_WIDTH - 1 : 0 ] data_shift;
reg [ ADDR_SERIAL_BIT_WIDTH - 1 : 0 ] addr_shift;
reg master_busy_state;
reg [ ADDR_COUNTER_WIDTH - 1 : 0 ] addr_shift_counter;
reg [ DATA_COUNTER_WIDTH - 1 : 0 ] data_counter;
reg [ STATE_REG_WIDTH - 1 : 0 ] case_reg;
reg reset_a;
reg reset_b;
wire reset_wire;
/////////////////////////////////////////////////////////////////////////////////
// Implementation
/////////////////////////////////////////////////////////////////////////////////
assign dataOut    = data_shift[ DATA_SERIAL_BIT_WIDTH - 1 ];
assign addrOut    = addr_shift[ ADDR_SERIAL_BIT_WIDTH - 1 ];
assign reset_wire = reset | reset_b;
assign bossDataOut = data_shift[ DATA_SERIAL_BIT_WIDTH - 2 : 0 ];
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
        case_reg            <= IDLE_STATE;
        addr_shift_counter  <= { ADDR_COUNTER_WIDTH {1'b0} };
        data_counter        <= { DATA_COUNTER_WIDTH {1'b0} };
        data_shift          <= { DATA_SERIAL_BIT_WIDTH {1'b0} };
        masterSplitOut      <= 1'b0;
        dataAddrReadyOut    <= 1'b0;
        noAddressOut        <= 1'b0;
        transIncompleteOut  <= 1'b0;
    end
    else begin
        case(case_reg)
        IDLE_STATE:
        begin
            transIncompleteOut <= 1'b0;
            noAddressOut       <= 1'b0;
            if(bossRequestIn)begin //When the Boss Requests something, it will make the bus go into a requesting state.
                case_reg   <= REQUESTING_STATE;
                requestOut <= 1'b1; //Using this signal it will request the arbiter for permission to use the bus.
            end
            else begin
                endOut            <= 1'b0;
                master_busy_state <= 1'b0; //Master is not busy at the moment. Once he moves to any state other than Idle. He will become busy.
                addr_shift        <= { ADDR_SERIAL_BIT_WIDTH {1'b0} };
                requestOut        <= 1'b0;
            end
        end
        REQUESTING_STATE:
        begin
            //In this state, it will continously ask the arbiter for permission,
            //upoun granting, it will load the address into the shift.
            if(grantAccessIn)begin
                dataAddrReadyOut  <= 1'b1;
                requestOut        <= 1'b0;
                case_reg          <= ADDRESSING_STATE;
                data_shift        <= { 1'b1, bossDataIn };
                addr_shift        <= { 1'b1, bossReadIn, bossWriteIn, bossAddressIn }; //Load the address into the Shift register.
                master_busy_state <= 1'b1; //Boss request is now going to be processed, so Master becomes busy.
            end
            else begin
                dataAddrReadyOut <= 1'b0;
                case_reg         <= REQUESTING_STATE;
            end
        end
        ADDRESSING_STATE:
        begin
            dataAddrReadyOut <= 1'b0;
            if(addrReadyIn)begin
                if(addr_shift_counter < ADDR_SERIAL_BIT_WIDTH + 1)begin
                    addr_shift         <= addr_shift << 1;
                    addr_shift_counter <= addr_shift_counter + 1'b1;
                    case_reg           <= ADDRESSING_STATE;
                end
                else begin
                    addr_shift_counter <= { ADDR_COUNTER_WIDTH {1'b0} };
                    addr_shift         <= { ADDR_SERIAL_BIT_WIDTH {1'b0} };
                    case_reg           <= JUNCTION_STATE;
                end
            end
            else begin
                case_reg <= ADDRESSING_STATE;
            end
        end
        JUNCTION_STATE:
        begin
            if(splitIn)begin //Set of commands when the Master is send to the SPLIT state.
                case_reg       <= SPLITROOM_STATE;
                masterSplitOut <= 1'b1;
            end
            else begin
                if(preSwapIn)begin
                    data_counter  <= data_counter + 1'b1;
                    data_shift    <= data_shift << 1;
                    data_shift[0] <= dataIn;
                    case_reg      <= SWAP_STATE;
                end
                else begin
                    if(noAddressIn)begin
                        master_busy_state <= 1'b0;
                        data_shift        <= { DATA_SERIAL_BIT_WIDTH {1'b0} };
                        noAddressOut      <= 1'b1;
                        case_reg          <= IDLE_STATE;
                    end
                    else begin
                        if(slaveSplitIn)begin
                            master_busy_state  <= 1'b0;
                            data_shift         <= { DATA_SERIAL_BIT_WIDTH {1'b0} };
                            transIncompleteOut <= 1'b1;
                            case_reg           <= IDLE_STATE;
                        end
                        else begin
                            case_reg <= JUNCTION_STATE;
                        end
                    end
                end
            end
        end
        SPLITROOM_STATE:
        begin
            if(releasedIn)begin
                case_reg       <= JUNCTION_STATE;
                masterSplitOut <= 1'b0;
            end
            else begin
                case_reg       <= SPLITROOM_STATE;
                masterSplitOut <= 1'b1;
            end
        end
        SWAP_STATE:
        begin
            if(data_counter < DATA_SERIAL_BIT_WIDTH + 1)begin
                data_counter  <= data_counter + 1'b1;
                data_shift    <= data_shift << 1;
                data_shift[0] <= dataIn;
                case_reg      <= SWAP_STATE;
            end
            else begin
                data_counter <= { DATA_COUNTER_WIDTH {1'b0} };
                case_reg     <= COMPLETE;
                endOut       <= 1'b1;
            end
        end
        COMPLETE:
        begin
            case_reg   <= IDLE_STATE;
            data_shift <= { DATA_SERIAL_BIT_WIDTH {1'b0} };
            endOut     <= 1'b0;
            requestOut <= 1'b0;
        end
        default:
        begin
            case_reg   <= IDLE_STATE;
            requestOut <= 1'b0;
        end
        endcase
    end
end
endmodule
