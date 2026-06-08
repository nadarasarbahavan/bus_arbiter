`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: ENTC, University of Moratuwa
// Author: Miyuru Thathsara | Nadarasar Bahavan
//
// Create Date: 12/16/2020 04:51:49 PM
// Design Name: Address Decoder
// Module Name: addrDecode
// Project Name: System Bus
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////
module addrDecode(
clk,
rst_reset,
reset,
addrIn,
splitIn,
doneIn,
addrReadyIn,
addrOut,
addrValidOut,
stateRegOut,
ackSignalOut,
readyOut,
slaveHitOut,
slaveNotHitOut
);
/////////////////////////////////////////////////////////////////////////////////
// Parameters
/////////////////////////////////////////////////////////////////////////////////
parameter STATE_REG_WIDTH       = 2;
parameter ADDR_SERIAL_BIT_WIDTH = 19;
parameter ADDR_RANGE_BEGIN      = 0;
parameter ADDR_RANGE_END        = 100;
/////////////////////////////////////////////////////////////////////////////////
// Local Parameters
/////////////////////////////////////////////////////////////////////////////////
localparam CASE_REG_WIDTH       = 2;
localparam IDLE_STATE           = 2'b00;
localparam CHECK_RANGE_STATE    = 2'b01;
localparam SPLIT_STATE          = 2'b10;
localparam ADDR_OUT_BIT_WIDTH   = ADDR_SERIAL_BIT_WIDTH - 1;
/////////////////////////////////////////////////////////////////////////////////
// I/O pin configuration
/////////////////////////////////////////////////////////////////////////////////
input clk;
input rst_reset;
input reset;
input addrIn;
input splitIn;
input doneIn;
input addrReadyIn;
output reg [ ADDR_OUT_BIT_WIDTH - 1 : 0 ] addrOut; //The address of the system being given out.
output reg addrValidOut;
output reg [ STATE_REG_WIDTH - 1 : 0 ] stateRegOut;
output reg ackSignalOut;
//To the Slave and Master to initiate the next phase of transactions
output reg readyOut; //From the Address Decoder to the Arbiter.
output reg slaveHitOut;
output reg slaveNotHitOut;
/////////////////////////////////////////////////////////////////////////////////
// Wires & Registers
/////////////////////////////////////////////////////////////////////////////////
reg [ CASE_REG_WIDTH - 1 : 0 ] case_reg;
reg [ ADDR_SERIAL_BIT_WIDTH - 1 : 0 ] shift_reg;
reg reset_a;
reg reset_b;
wire reset_wire;
/////////////////////////////////////////////////////////////////////////////////
// Implementation
/////////////////////////////////////////////////////////////////////////////////
assign reset_wire = reset | reset_b;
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
        stateRegOut    <= { STATE_REG_WIDTH{1'b0} };
        case_reg       <= { CASE_REG_WIDTH {1'b0} };
        shift_reg      <= { ADDR_SERIAL_BIT_WIDTH {1'b0} };
        addrOut        <= { ADDR_OUT_BIT_WIDTH {1'b0} };
        addrValidOut   <= 1'b0;
        readyOut       <= 1'b1;
        ackSignalOut   <= 1'b0;
        slaveHitOut    <= 1'b0;
        slaveNotHitOut <= 1'b0;
    end
    else begin
        case(case_reg)
        IDLE_STATE:
        begin
            if(readyOut)begin
                slaveHitOut    <= 1'b0;
                slaveNotHitOut <= 1'b0;
                stateRegOut    <= 2'b00;
                if(shift_reg[ ADDR_SERIAL_BIT_WIDTH - 1 ])begin
                    case_reg <= CHECK_RANGE_STATE;
                    readyOut <= 1'b0;
                end
                else begin
                    shift_reg    <= shift_reg << 1;
                    shift_reg[0] <= addrIn;
                    case_reg     <= IDLE_STATE;
                    readyOut     <= 1'b1;
                end
            end
        end
        CHECK_RANGE_STATE:
        begin
            if( (shift_reg[ ADDR_SERIAL_BIT_WIDTH - 4 : 0 ] >= ADDR_RANGE_BEGIN) &&
                (shift_reg[ ADDR_SERIAL_BIT_WIDTH - 4 : 0 ] < ADDR_RANGE_END) )begin
                slaveHitOut <= 1'b1;
                if(splitIn)begin
                    case_reg    <= IDLE_STATE;
                    stateRegOut <= 2'b10; //Indicates out of range and being split
                    shift_reg   <= { ADDR_SERIAL_BIT_WIDTH {1'b0} };
                    readyOut    <= 1'b1;
                end
                else begin
                    if(addrReadyIn)begin
                        case_reg     <= SPLIT_STATE;
                        addrOut      <= shift_reg[ ADDR_SERIAL_BIT_WIDTH - 1 : 0 ];
                        addrValidOut <= 1'b1;
                        ackSignalOut <= 1'b1;
                        stateRegOut  <= 2'b11;
                    end
                    else begin
                        case_reg <= CHECK_RANGE_STATE;
                    end
                end
            end
            else begin
                case_reg       <= IDLE_STATE;
                slaveNotHitOut <= 1'b1;
                stateRegOut    <= 2'b01; //Indicates out of range and being split
                shift_reg      <= { ADDR_SERIAL_BIT_WIDTH {1'b0} };
                readyOut       <= 1'b1;
            end
        end
        SPLIT_STATE:
        begin
            slaveHitOut <= 1'b0;
            if(doneIn)begin
                case_reg     <= IDLE_STATE;
                stateRegOut  <= 2'b00; //Indicates out of range and being split
                shift_reg    <= { ADDR_SERIAL_BIT_WIDTH {1'b0} };
                addrOut      <= { ADDR_OUT_BIT_WIDTH {1'b0} };
                addrValidOut <= 1'b0;
                readyOut     <= 1'b1;
                ackSignalOut <= 1'b0;
            end
            else begin
                case_reg <= SPLIT_STATE;
            end
        end
        default:
        begin
            case_reg <= IDLE_STATE;
            readyOut <= 1'b1;
        end
        endcase
    end
end
endmodule
