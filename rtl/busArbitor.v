`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: ENTC, University of Moratuwa
// Author: Miyuru Thathsara | Nadarasar Bahavan
//
// Create Date: 12/17/2020 02:15:54 AM
// Design Name: Bus Arbitor
// Module Name: busArbitor
// Project Name: System Bus
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////
module busArbitor(
clk,
rst_reset,
reset,
requestIn,
splitIn,
unsplitIn,
dismissedIn,
masterReleasedOut,
slaveReleasedOut,
masterSplitStateIn,
slaveHitIn,
slaveNotHitIn,
swapGrantIn,
grantAccessOut,
mSplitOut,
noAddressOut,
slaveSplitOut
);
`include "log.v"
//////////////////////////////////////////////////////////////////////////////////
// Parameters
//////////////////////////////////////////////////////////////////////////////////
parameter NUM_OF_MASTERS = 2;
parameter NUM_OF_SLAVES  = 3;
//////////////////////////////////////////////////////////////////////////////////
// Local Parameters
//////////////////////////////////////////////////////////////////////////////////
localparam GRANT_ACCESS_BIT_WIDTH = 2;
localparam CASE_REG_BIT_WIDTH     = 3;
localparam NUM_OF_STATUS_REGS     = NUM_OF_MASTERS;
localparam STATUS_REG_WIDTH       = NUM_OF_MASTERS + NUM_OF_SLAVES;
localparam IDLE_STATE             = 3'b000;
localparam M1_GRANT_STATE         = 3'b001;
localparam M2_GRANT_STATE         = 3'b011; //There are two grant states.
localparam RELEASE_STATE          = 3'b010;
localparam S1_ADDRESSED           = 3'b100;
localparam S2_ADDRESSED           = 3'b101;
localparam S3_ADDRESSED           = 3'b110;
//////////////////////////////////////////////////////////////////////////////////
// I/O Configuration
//////////////////////////////////////////////////////////////////////////////////
input clk;
input rst_reset;
input reset;
input  [ NUM_OF_SLAVES - 1 : 0 ]  splitIn;
input  [ NUM_OF_SLAVES - 1 : 0 ]  unsplitIn;
input dismissedIn;
input  [ NUM_OF_MASTERS - 1 : 0 ] requestIn;
input  [ NUM_OF_MASTERS - 1 : 0 ] masterSplitStateIn;
input  [ NUM_OF_SLAVES - 1 : 0 ]  slaveHitIn;
input  [ NUM_OF_SLAVES - 1 : 0 ]  slaveNotHitIn;
input  [ NUM_OF_SLAVES - 1 : 0 ]  swapGrantIn;
output reg [ NUM_OF_MASTERS - 1 : 0 ] masterReleasedOut;
output reg [ NUM_OF_SLAVES - 1 : 0 ]  slaveReleasedOut;
output reg [ NUM_OF_MASTERS - 1 : 0 ] grantAccessOut;
output reg [ NUM_OF_MASTERS - 1 : 0 ] mSplitOut;
output reg [ NUM_OF_MASTERS - 1 : 0 ] noAddressOut;
output reg [ NUM_OF_MASTERS - 1 : 0 ] slaveSplitOut;
///////////////////////////////////////////////////////////////////////////////
// Wires and Registers
//////////////////////////////////////////////////////////////////////////////////
reg [ CASE_REG_BIT_WIDTH - 1 : 0 ] case_reg;
reg reset_a;
reg reset_b;
reg [ STATUS_REG_WIDTH - 1 : 0 ] status_reg1;
reg [ STATUS_REG_WIDTH - 1 : 0 ] status_reg2;
reg [ NUM_OF_STATUS_REGS - 1 : 0 ] occupancy_status_regs;
reg [ NUM_OF_MASTERS - 1 : 0 ] master_grant_status;
reg swap_given_flag;
reg released_flag;
reg [ NUM_OF_SLAVES - 1 : 0 ] unsplit_state;
wire reset_wire;
/////////////Priorities
// M1 has higher priority than M2
// M1 corresponds to [1,0]
// M2 corresponds to [0,1]
//This is important for the signals: RequestIn, masterSplitStateIn, grantAccessOut
//////////////////////////////////////////////////////////////////////////////////
// Implementation
//////////////////////////////////////////////////////////////////////////////////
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
        case_reg                <= IDLE_STATE;
        status_reg1             <= { STATUS_REG_WIDTH {1'b0} };
        status_reg2             <= { STATUS_REG_WIDTH {1'b0} };
        occupancy_status_regs   <= { NUM_OF_STATUS_REGS {1'b0} };
        master_grant_status     <= { NUM_OF_MASTERS {1'b0} };
        swap_given_flag         <= 1'b0;
        released_flag           <= 1'b0;
        mSplitOut               <= { NUM_OF_MASTERS {1'b0} };
        unsplit_state           <= { NUM_OF_SLAVES {1'b0} };
        masterReleasedOut       <= { NUM_OF_MASTERS {1'b0} };
        slaveReleasedOut        <= { NUM_OF_SLAVES {1'b0} };
        noAddressOut            <= { NUM_OF_MASTERS {1'b0} };
        slaveSplitOut           <= { NUM_OF_MASTERS {1'b0} };
    end
    else begin
        case(case_reg)
        IDLE_STATE:
        begin
            slaveSplitOut <= { NUM_OF_MASTERS {1'b0} };
            if(|unsplitIn) begin
                grantAccessOut      <= 2'b00;
                unsplit_state       <= unsplitIn;
                case_reg            <= RELEASE_STATE;
                masterReleasedOut   <= { NUM_OF_MASTERS {1'b0} };
                slaveReleasedOut    <= { NUM_OF_SLAVES {1'b0} };
            end
            else begin
                noAddressOut <= { NUM_OF_MASTERS {1'b0} };
                if (requestIn[1]) begin
                    grantAccessOut      <= 2'b10;
                    master_grant_status <= 2'b10;
                    case_reg            <= M1_GRANT_STATE;
                end
                else begin
                    if (requestIn[0]) begin
                        grantAccessOut      <= 2'b01;
                        master_grant_status <= 2'b01;
                        case_reg            <= M2_GRANT_STATE;
                    end
                    else begin
                        grantAccessOut      <= 2'b00;
                        master_grant_status <= 2'b00;
                        case_reg            <= IDLE_STATE;
                    end
                end
            end
        end
        M1_GRANT_STATE:
        begin
            masterReleasedOut <= { NUM_OF_MASTERS {1'b0} };
            slaveReleasedOut  <= { NUM_OF_SLAVES {1'b0} };
            if(swap_given_flag)begin
                if(dismissedIn)begin
                    status_reg1             <= { STATUS_REG_WIDTH {1'b0} };
                    occupancy_status_regs[1] <= 1'b0;
                    swap_given_flag         <= 1'b0;
                    master_grant_status     <= { NUM_OF_MASTERS {1'b0} };
                    case_reg                <= IDLE_STATE;
                end
                else begin
                    swap_given_flag <= 1'b1;
                    case_reg        <= M1_GRANT_STATE;
                end
            end
            else begin
                if(released_flag)begin
                    if(dismissedIn)begin
                        status_reg1             <= { STATUS_REG_WIDTH {1'b0} };
                        occupancy_status_regs[1] <= 1'b0;
                        released_flag           <= 1'b0;
                        master_grant_status     <= { NUM_OF_MASTERS {1'b0} };
                        case_reg                <= IDLE_STATE;
                    end
                    else begin
                        released_flag <= 1'b1;
                        case_reg      <= M1_GRANT_STATE;
                    end
                end
                else begin
                    if(|slaveHitIn)begin
                        case(slaveHitIn)
                        3'b100:
                        begin
                            if(occupancy_status_regs[0])begin
                                if(status_reg2[ NUM_OF_SLAVES - 1 : 0 ] == 3'b100)begin
                                    case_reg            <= IDLE_STATE;
                                    master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                                    grantAccessOut      <= { NUM_OF_MASTERS {1'b0} };
                                    slaveSplitOut       <= 2'b10;
                                end
                                else begin
                                    case_reg                <= S1_ADDRESSED;
                                    status_reg1             <= { master_grant_status, 3'b100 };
                                    occupancy_status_regs[1] <= 1'b1;
                                end
                            end
                            else begin
                                case_reg                <= S1_ADDRESSED;
                                status_reg1             <= { master_grant_status, 3'b100 };
                                occupancy_status_regs[1] <= 1'b1;
                            end
                        end
                        3'b010:
                        begin
                            if(occupancy_status_regs[0])begin
                                if(status_reg2[ NUM_OF_SLAVES - 1 : 0 ] == 3'b010)begin
                                    case_reg            <= IDLE_STATE;
                                    master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                                    grantAccessOut      <= { NUM_OF_MASTERS {1'b0} };
                                    slaveSplitOut       <= 2'b10;
                                end
                                else begin
                                    case_reg                <= S2_ADDRESSED;
                                    status_reg1             <= { master_grant_status, 3'b010 };
                                    occupancy_status_regs[1] <= 1'b1;
                                end
                            end
                            else begin
                                case_reg                <= S2_ADDRESSED;
                                status_reg1             <= { master_grant_status, 3'b010 };
                                occupancy_status_regs[1] <= 1'b1;
                            end
                        end
                        3'b001:
                        begin
                            if(occupancy_status_regs[0])begin
                                if(status_reg2[ NUM_OF_SLAVES - 1 : 0 ] == 3'b001)begin
                                    case_reg            <= IDLE_STATE;
                                    master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                                    grantAccessOut      <= { NUM_OF_MASTERS {1'b0} };
                                    slaveSplitOut       <= 2'b10;
                                end
                                else begin
                                    case_reg                <= S3_ADDRESSED;
                                    status_reg1             <= { master_grant_status, 3'b001 };
                                    occupancy_status_regs[1] <= 1'b1;
                                end
                            end
                            else begin
                                case_reg                <= S3_ADDRESSED;
                                status_reg1             <= { master_grant_status, 3'b001 };
                                occupancy_status_regs[1] <= 1'b1;
                            end
                        end
                        default begin
                            case_reg <= M1_GRANT_STATE;
                        end
                        endcase
                    end
                    else begin
                        if(&slaveNotHitIn)begin
                            noAddressOut        <= 2'b10;
                            master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                            case_reg            <= IDLE_STATE;
                        end
                        else begin
                            case_reg <= M1_GRANT_STATE;
                        end
                    end
                end
            end
        end
        M2_GRANT_STATE:
        begin
            masterReleasedOut <= { NUM_OF_MASTERS {1'b0} };
            slaveReleasedOut  <= { NUM_OF_SLAVES {1'b0} };
            if(swap_given_flag)begin
                if(dismissedIn)begin
                    status_reg2             <= { STATUS_REG_WIDTH {1'b0} };
                    occupancy_status_regs[0] <= 1'b0;
                    swap_given_flag         <= 1'b0;
                    master_grant_status     <= { NUM_OF_MASTERS {1'b0} };
                    case_reg                <= IDLE_STATE;
                end
                else begin
                    swap_given_flag <= 1'b1;
                    case_reg        <= M2_GRANT_STATE;
                end
            end
            else begin
                if(released_flag)begin
                    if(dismissedIn)begin
                        status_reg2             <= { STATUS_REG_WIDTH {1'b0} };
                        occupancy_status_regs[0] <= 1'b0;
                        released_flag           <= 1'b0;
                        master_grant_status     <= { NUM_OF_MASTERS {1'b0} };
                        case_reg                <= IDLE_STATE;
                    end
                    else begin
                        released_flag <= 1'b1;
                        case_reg      <= M2_GRANT_STATE;
                    end
                end
                else begin
                    if(|slaveHitIn)begin
                        case(slaveHitIn)
                        3'b100:
                        begin
                            if(occupancy_status_regs[1])begin
                                if(status_reg1[ NUM_OF_SLAVES - 1 : 0 ] == 3'b100)begin
                                    case_reg            <= IDLE_STATE;
                                    master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                                    grantAccessOut      <= { NUM_OF_MASTERS {1'b0} };
                                    slaveSplitOut       <= 2'b01;
                                end
                                else begin
                                    case_reg                <= S1_ADDRESSED;
                                    status_reg2             <= { master_grant_status, 3'b100 };
                                    occupancy_status_regs[0] <= 1'b1;
                                end
                            end
                            else begin
                                case_reg                <= S1_ADDRESSED;
                                status_reg2             <= { master_grant_status, 3'b100 };
                                occupancy_status_regs[0] <= 1'b1;
                            end
                        end
                        3'b010:
                        begin
                            if(occupancy_status_regs[1])begin
                                if(status_reg1[ NUM_OF_SLAVES - 1 : 0 ] == 3'b010)begin
                                    case_reg            <= IDLE_STATE;
                                    master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                                    grantAccessOut      <= { NUM_OF_MASTERS {1'b0} };
                                    slaveSplitOut       <= 2'b01;
                                end
                                else begin
                                    case_reg                <= S2_ADDRESSED;
                                    status_reg2             <= { master_grant_status, 3'b010 };
                                    occupancy_status_regs[0] <= 1'b1;
                                end
                            end
                            else begin
                                case_reg                <= S2_ADDRESSED;
                                status_reg2             <= { master_grant_status, 3'b010 };
                                occupancy_status_regs[0] <= 1'b1;
                            end
                        end
                        3'b001:
                        begin
                            if(occupancy_status_regs[1])begin
                                if(status_reg1[ NUM_OF_SLAVES - 1 : 0 ] == 3'b001)begin
                                    case_reg            <= IDLE_STATE;
                                    master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                                    grantAccessOut      <= { NUM_OF_MASTERS {1'b0} };
                                    slaveSplitOut       <= 2'b01;
                                end
                                else begin
                                    case_reg                <= S3_ADDRESSED;
                                    status_reg2             <= { master_grant_status, 3'b001 };
                                    occupancy_status_regs[0] <= 1'b1;
                                end
                            end
                            else begin
                                case_reg                <= S3_ADDRESSED;
                                status_reg2             <= { master_grant_status, 3'b001 };
                                occupancy_status_regs[0] <= 1'b1;
                            end
                        end
                        default begin
                            case_reg <= M2_GRANT_STATE;
                        end
                        endcase
                    end
                    else begin
                        if(&slaveNotHitIn)begin
                            noAddressOut        <= 2'b01;
                            master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                            case_reg            <= IDLE_STATE;
                        end
                        else begin
                            case_reg <= M2_GRANT_STATE;
                        end
                    end
                end
            end
        end
        RELEASE_STATE:
        begin
            if(occupancy_status_regs[1])begin
                case(status_reg1[ NUM_OF_SLAVES - 1 : 0 ])
                3'b100:
                begin
                    if(unsplit_state[2] == 1)begin
                        masterReleasedOut <= 2'b10;
                        slaveReleasedOut  <= 3'b100;
                        mSplitOut[1]      <= 1'b0;
                        grantAccessOut    <= 2'b10;
                        released_flag     <= 1'b1;
                        case_reg          <= M1_GRANT_STATE;
                    end
                    else begin
                        case_reg <= RELEASE_STATE;
                    end
                end
                3'b010:
                begin
                    if(unsplit_state[1] == 1)begin
                        masterReleasedOut <= 2'b10;
                        slaveReleasedOut  <= 3'b010;
                        mSplitOut[1]      <= 1'b0;
                        grantAccessOut    <= 2'b10;
                        released_flag     <= 1'b1;
                        case_reg          <= M1_GRANT_STATE;
                    end
                    else begin
                        case_reg <= RELEASE_STATE;
                    end
                end
                3'b001:
                begin
                    if(unsplit_state[0] == 1)begin
                        masterReleasedOut <= 2'b10;
                        slaveReleasedOut  <= 3'b001;
                        mSplitOut[1]      <= 1'b0;
                        grantAccessOut    <= 2'b10;
                        released_flag     <= 1'b1;
                        case_reg          <= M1_GRANT_STATE;
                    end
                    else begin
                        case_reg <= RELEASE_STATE;
                    end
                end
                endcase
            end
            else begin
                if(occupancy_status_regs[0])begin
                    case(status_reg2[ NUM_OF_SLAVES - 1 : 0 ])
                    3'b100:
                    begin
                        if(unsplit_state[2] == 1)begin
                            masterReleasedOut <= 2'b01;
                            slaveReleasedOut  <= 3'b100;
                            mSplitOut[0]      <= 1'b0;
                            grantAccessOut    <= 2'b01;
                            released_flag     <= 1'b1;
                            case_reg          <= M2_GRANT_STATE;
                        end
                        else begin
                            case_reg <= RELEASE_STATE;
                        end
                    end
                    3'b010:
                    begin
                        if(unsplit_state[1] == 1)begin
                            masterReleasedOut <= 2'b01;
                            slaveReleasedOut  <= 3'b010;
                            mSplitOut[0]      <= 1'b0;
                            grantAccessOut    <= 2'b01;
                            released_flag     <= 1'b1;
                            case_reg          <= M2_GRANT_STATE;
                        end
                        else begin
                            case_reg <= RELEASE_STATE;
                        end
                    end
                    3'b001:
                    begin
                        if(unsplit_state[0] == 1)begin
                            masterReleasedOut <= 2'b01;
                            slaveReleasedOut  <= 3'b001;
                            mSplitOut[0]      <= 1'b0;
                            grantAccessOut    <= 2'b01;
                            released_flag     <= 1'b1;
                            case_reg          <= M2_GRANT_STATE;
                        end
                        else begin
                            case_reg <= RELEASE_STATE;
                        end
                    end
                    endcase
                end
                else begin
                    case_reg <= RELEASE_STATE;
                end
            end
        end
        S1_ADDRESSED:
        begin
            if(swapGrantIn[2])begin
                swap_given_flag <= 1'b1;
                if(swapGrantIn == status_reg1[ NUM_OF_SLAVES - 1 : 0 ])begin
                    status_reg1             <= { STATUS_REG_WIDTH {1'b0} };
                    occupancy_status_regs[1] <= 1'b0;
                    case_reg                <= M1_GRANT_STATE;
                end
                else begin
                    if(swapGrantIn == status_reg2[ NUM_OF_SLAVES - 1 : 0 ])begin
                        status_reg2             <= { STATUS_REG_WIDTH {1'b0} };
                        occupancy_status_regs[0] <= 1'b0;
                        case_reg                <= M2_GRANT_STATE;
                    end
                    else begin
                        case_reg <= S1_ADDRESSED;
                    end
                end
            end
            else begin
                if(splitIn[2])begin
                    if(splitIn[2] == status_reg1[2])begin
                        mSplitOut[1]        <= 1'b1;
                        master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                        case_reg            <= IDLE_STATE;
                    end
                    else begin
                        if(splitIn[2] == status_reg2[2])begin
                            mSplitOut[0]        <= 1'b1;
                            master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                            case_reg            <= IDLE_STATE;
                        end
                        else begin
                            case_reg <= S1_ADDRESSED;
                        end
                    end
                end
                else begin
                    case_reg <= S1_ADDRESSED;
                end
            end
        end
        S2_ADDRESSED:
        begin
            if(swapGrantIn[1])begin
                swap_given_flag <= 1'b1;
                if(swapGrantIn == status_reg1[ NUM_OF_SLAVES - 1 : 0 ])begin
                    status_reg1             <= { STATUS_REG_WIDTH {1'b0} };
                    occupancy_status_regs[1] <= 1'b0;
                    case_reg                <= M1_GRANT_STATE;
                end
                else begin
                    if(swapGrantIn == status_reg2[ NUM_OF_SLAVES - 1 : 0 ])begin
                        status_reg2             <= { STATUS_REG_WIDTH {1'b0} };
                        occupancy_status_regs[0] <= 1'b0;
                        case_reg                <= M2_GRANT_STATE;
                    end
                    else begin
                        case_reg <= S2_ADDRESSED;
                    end
                end
            end
            else begin
                if(splitIn[1])begin
                    if(splitIn[1] == status_reg1[1])begin
                        mSplitOut[1]        <= 1'b1;
                        master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                        case_reg            <= IDLE_STATE;
                    end
                    else begin
                        if(splitIn[1] == status_reg2[1])begin
                            mSplitOut[0]        <= 1'b1;
                            master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                            case_reg            <= IDLE_STATE;
                        end
                        else begin
                            case_reg <= S2_ADDRESSED;
                        end
                    end
                end
                else begin
                    case_reg <= S2_ADDRESSED;
                end
            end
        end
        S3_ADDRESSED:
        begin
            if(swapGrantIn[0])begin
                swap_given_flag <= 1'b1;
                if(swapGrantIn == status_reg1[ NUM_OF_SLAVES - 1 : 0 ])begin
                    status_reg1             <= { STATUS_REG_WIDTH {1'b0} };
                    occupancy_status_regs[1] <= 1'b0;
                    case_reg                <= M1_GRANT_STATE;
                end
                else begin
                    if(swapGrantIn == status_reg2[ NUM_OF_SLAVES - 1 : 0 ])begin
                        status_reg2             <= { STATUS_REG_WIDTH {1'b0} };
                        occupancy_status_regs[0] <= 1'b0;
                        case_reg                <= M2_GRANT_STATE;
                    end
                    else begin
                        case_reg <= S3_ADDRESSED;
                    end
                end
            end
            else begin
                if(splitIn[0])begin
                    if(splitIn[0] == status_reg1[0])begin
                        mSplitOut[1]        <= 1'b1;
                        master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                        case_reg            <= IDLE_STATE;
                    end
                    else begin
                        if(splitIn[0] == status_reg2[0])begin
                            mSplitOut[0]        <= 1'b1;
                            master_grant_status <= { NUM_OF_MASTERS {1'b0} };
                            case_reg            <= IDLE_STATE;
                        end
                        else begin
                            case_reg <= S3_ADDRESSED;
                        end
                    end
                end
                else begin
                    case_reg <= S3_ADDRESSED;
                end
            end
        end
        default:
        begin
            case_reg <= IDLE_STATE;
        end
        endcase
    end
end
endmodule
