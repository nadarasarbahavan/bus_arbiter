`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: ENTC, University of Moratuwa
// Author: Miyuru Thathsara
//
// Create Date: 12/18/2020 10:00:04 AM
// Design Name: Master Interface TestBench
// Module Name: addrDecodeTB
// Project Name: System Bus
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////
module MasterTb ();
/////////////////////////////////////////////////////////////////////////////////
// Parameters
/////////////////////////////////////////////////////////////////////////////////
parameter STATE_REG_WIDTH           = 3;
parameter STATE_REG_WIDTH_ADDRDECODE = 2;
parameter ADDR_SERIAL_BIT_WIDTH     = 8;
parameter ADDR_COUNTER_WIDTH        = 4;
parameter DATA_SERIAL_BIT_WIDTH     = 8;
parameter DATA_COUNTER_WIDTH        = 4;
//////////////////////////////////////////////////////////////////////////////////
// Local Parameters
//////////////////////////////////////////////////////////////////////////////////
localparam RAND_NUM_BOUND_ADDR = 100; //stick this to more than 2000 to check for address space
localparam RAND_NUM_WIDTH_ADDR = ADDR_SERIAL_BIT_WIDTH - 3;
localparam RAND_NUM_BOUND_DATA = 100; //stick this to more than 2000 to check for address space
localparam RAND_NUM_WIDTH_DATA = DATA_SERIAL_BIT_WIDTH - 1;
localparam RAND_NUM_WIDTH      = DATA_SERIAL_BIT_WIDTH;
/////////////////////////
//LOOP PARAM/////////////
//For loop integers
integer i1;
integer i2;
integer i3;
reg start_bit   = 1'b0;
reg rd_bit      = 1'b0;
reg wr_bit      = 1'b0;

reg [RAND_NUM_WIDTH_ADDR-1:0] rand_addr;
reg [RAND_NUM_WIDTH_DATA-1:0] rand_data;
reg [RAND_NUM_WIDTH_DATA-1:0] rand_data_two;

reg [3-1:0]                   rand_junction;
reg [ADDR_SERIAL_BIT_WIDTH-1:0] addr_integrate;
reg [DATA_SERIAL_BIT_WIDTH-1:0] data_integrate;
reg [DATA_SERIAL_BIT_WIDTH-1:0] data_integrate_two;

reg [ADDR_SERIAL_BIT_WIDTH-1:0] tempAddr;
reg [DATA_SERIAL_BIT_WIDTH-1:0] tempDATA;

//////////////////////////////////////////////////////////////////////////////////
// Registers and Wires
//////////////////////////////////////////////////////////////////////////////////
reg reset;

reg BossRequestIn; // Boss Makes a request here using this. It pulls it up.
//reg grantAccessIn;

reg BossRequestIn2; // Boss Makes a request here using this. It pulls it up.
//reg grantAccessIn2;

reg [ADDR_SERIAL_BIT_WIDTH-1:0] BossAddressIn; //Boss loads the 'Address' of the Slave here.
reg [DATA_SERIAL_BIT_WIDTH-1:0] BossDATAIn; //If the Boss wants a 'Write' operation done, it will send the data in here.
reg [ADDR_SERIAL_BIT_WIDTH-1:0] BossAddressIn2; //Boss loads the 'Address' of the Slave here.
reg [DATA_SERIAL_BIT_WIDTH-1:0] BossDATAIn2; //If the Boss wants a 'Write' operation done, it will send the data in here.
reg preSwapIn;

wire releasedIn; //Message from Arbiter indicating the master has been released.

wire requestOut;
wire requestOut2;

wire [ 1 : 0 ] case_reg_arbiter;
wire [ 1 : 0 ] grantAccessOut;
wire [STATE_REG_WIDTH-1:0] case_reg;
wire [STATE_REG_WIDTH-1:0] case_reg2;
wire [ADDR_SERIAL_BIT_WIDTH-1:0] AddrSHIFT;
wire [ADDR_SERIAL_BIT_WIDTH-1:0] AddrSHIFT2;

reg splitIn2;
reg splitIn;

wire DATAOUT;
wire [DATA_SERIAL_BIT_WIDTH-1:0] DATA;
wire MasterSplitOut; //(You are indicating the bus that you are in a SPLIT state)

reg preSwapIn2;

wire DATAOUT2;
wire [DATA_SERIAL_BIT_WIDTH-1:0] DATA2;
wire MasterSplitOut2; //(You are indicating the bus that you are in a SPLIT state)

/////////////////////////////////////////////////////////////////////////////////
//Create a clock
/////////////////////////////////////////////////////////////////////////////////
reg clk = 1;
localparam period = 20;
always #10 clk <= ~clk;
integer f;
reg Start;
reg load;
reg [7:0] LOAD;
reg done;
wire [7:0] SLAVEDATA;

wire DATAIN;
Shifter SHIFT (.clk(clk),
               .done(done),
               .reset(reset),
               .Start(Start),
               .load(load),
               .LOAD(LOAD),
               .DATA(SLAVEDATA),
               .DATAIN(DATAOUT),
               .DATAOUT(DATAIN));

//////////////////////////////////////////////////////////////////////////////////
// Implementation
reg splitIn_arb;
reg dismissedIn;
reg unsplitIn;

wire endOut1;
wire endOut2;
wire endOut;
assign endOut = (endOut1|endOut2);
//////////////////////////////////////////////////////////////////////////////////
Master M1(
    .clk(clk),
    .reset(reset),
    .BossRequestIn(BossRequestIn),
    .BossAddressIn(BossAddressIn),
    .BossDATAIn(BossDATAIn),
    .splitIn(splitIn),
    .MasterSplitOut(MasterSplitOut),
    .releasedIn(releasedIn),
    .DATA(DATA),
    .DATAIN(DATAIN),
    .DATAOUT(DATAOUT),
    .grantAccessIn(grantAccessOut[1]),
    .preSwapIn(preSwapIn),
    .requestOut(requestOut),
    .case_reg(case_reg),
    .AddrSHIFT(AddrSHIFT),
    .endOut(endOut1)
);
Master M2(
    .clk(clk),
    .reset(reset),
    .BossRequestIn(BossRequestIn2),
    .BossAddressIn(BossAddressIn2),
    .BossDATAIn(BossDATAIn2),
    .splitIn(splitIn2),
    .MasterSplitOut(MasterSplitOut2),
    .releasedIn(releasedIn),
    .DATA(DATA2),
    .DATAIN(DATAIN2),
    .DATAOUT(DATAOUT2),
    .grantAccessIn(grantAccessOut[0]),
    .preSwapIn(preSwapIn2),
    .requestOut(requestOut2),
    .case_reg(case_reg2),
    .AddrSHIFT(AddrSHIFT2),
    .endOut(endOut2)
);
///////////////////////////////////////////////////////
//SLAVE INTERFACE
//////////////////////////////////////////////////////
parameter ADDR_RANGE_BEGIN_ONE   = 0;
parameter ADDR_RANGE_END_ONE     = 16;

parameter ADDR_RANGE_BEGIN_TWO   = 16;
parameter ADDR_RANGE_END_TWO     = 25;

parameter ADDR_RANGE_BEGIN_THREE = 25;
parameter ADDR_RANGE_END_THREE   = 32;

reg SplitIn1;
reg SplitIn2_s;
reg SplitIn3;
reg D1;
reg D2;
reg D3;
wire [ STATE_REG_WIDTH_ADDRDECODE - 1 : 0 ] State_one;
wire [ STATE_REG_WIDTH_ADDRDECODE - 1 : 0 ] State_two;
wire [ STATE_REG_WIDTH_ADDRDECODE - 1 : 0 ] State_three;
wire [ ADDR_SERIAL_BIT_WIDTH - 1 : 0 ] Valid_addr_1;
wire [ ADDR_SERIAL_BIT_WIDTH - 1 : 0 ] Valid_addr_2;
wire [ ADDR_SERIAL_BIT_WIDTH - 1 : 0 ] Valid_addr_3;
wire Ack_one;
wire Ack_two;
wire Ack_three;
wire Ready_one;
wire Ready_two;
wire Ready_three;
////////////////////////////////////////////////////////
///ADDRESS MULTIPLEXOR
wire AddressLine;
assign AddressLine = (grantAccessOut[0]|grantAccessOut[1]) ?
                     (grantAccessOut[1] ? (AddrSHIFT[7]) : (1'b0)) :
                     (grantAccessOut[0] ? (AddrSHIFT2[7]) : (1'b0));
/////////////////////////////////////////////////////////////////////////////////////////
wire [7:0] SR1;
wire [7:0] SR2;
wire [7:0] SR3;
addrDecode #(
    .STATE_REG_WIDTH(STATE_REG_WIDTH_ADDRDECODE),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .ADDR_RANGE_BEGIN(ADDR_RANGE_BEGIN_ONE),
    .ADDR_RANGE_END(ADDR_RANGE_END_ONE)
) SlaveOne (
    .clk(clk),
    .reset(reset),
    .addrIn(AddressLine),
    .splitIn(SplitIn1),
    .addrValidOut(Valid_addr_1),
    .stateRegOut(State_one),
    .ackSignalOut(Ack_one),
    .readyOut(Ready_one),
    .DoneIn(D1),
    .shift_reg(SR1)
);
addrDecode #(
    .STATE_REG_WIDTH(STATE_REG_WIDTH_ADDRDECODE),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .ADDR_RANGE_BEGIN(ADDR_RANGE_BEGIN_TWO),
    .ADDR_RANGE_END(ADDR_RANGE_END_TWO)
) SlaveTwo (
    .clk(clk),
    .reset(reset),
    .addrIn(AddressLine),
    .splitIn(SplitIn2_s),
    .addrValidOut(Valid_addr_2),
    .stateRegOut(State_two),
    .ackSignalOut(Ack_two),
    .readyOut(Ready_two),
    .DoneIn(D2),
    .shift_reg(SR2)
);
addrDecode #(
    .STATE_REG_WIDTH(STATE_REG_WIDTH_ADDRDECODE),
    .ADDR_SERIAL_BIT_WIDTH(ADDR_SERIAL_BIT_WIDTH),
    .ADDR_RANGE_BEGIN(ADDR_RANGE_BEGIN_THREE),
    .ADDR_RANGE_END(ADDR_RANGE_END_THREE)
) SlaveThree (
    .clk(clk),
    .reset(reset),
    .addrIn(AddressLine),
    .splitIn(SplitIn3),
    .addrValidOut(Valid_addr_3),
    .stateRegOut(State_three),
    .ackSignalOut(Ack_three),
    .readyOut(Ready_three),
    .DoneIn(D3),
    .shift_reg(SR3)
);
////////////////////////////////////////////////////////////
//////////////ARBITER
//dismissedIn (extracted out)
busArbitor BA(
    .clk(clk),
    .reset(reset),
    .requestIn({requestOut, requestOut2}),
    .splitIn(splitIn_arb),
    .dismissedIn(endOut),
    .unsplitIn(unsplitIn),
    .grantAccessOut(grantAccessOut),
    .releasedIn(releasedIn),
    .Master_split_stateIn({MasterSplitOut, MasterSplitOut2}),
    .case_reg(case_reg_arbiter)
);

// Bounded Random Number generator function
function [ RAND_NUM_WIDTH - 1 : 0 ] randomBoundNum;
input integer bound;
begin
    randomBoundNum = $urandom % bound;
end
endfunction

initial begin
    unsplitIn      = 0;
    rand_addr      <= { RAND_NUM_WIDTH_ADDR {1'b0} };
    rand_data      <= { RAND_NUM_WIDTH_DATA {1'b0} };
    rand_data_two  <= { RAND_NUM_WIDTH_DATA {1'b0} };
    SplitIn1 = 0;
    SplitIn2_s = 0;
    SplitIn3 = 0;
    D1 = 0;
    D2 = 0;
    D3 = 0;
    f = $fopen("output.txt","w");
    BossRequestIn = 0;
    Start  = 0;
    load   = 0;
    done   = 0;
    preSwapIn = 0;
    splitIn = 0;
    #period;
    reset = 0;
    #period;
    reset = 1;
    #(2*period);
    reset = 0;
    #period;
    for(i1 = 0; i1 < 100; i1 = i1 + 1)begin
        $display("Iteration: ", i1);
        $fdisplay(f, "/n");
        $fdisplay(f, i1);
        //Creating the address data for the second master
        start_bit    = 1'b1;
        rd_bit       = randomBoundNum(2);
        wr_bit       = ~rd_bit;
        rand_addr    = randomBoundNum(RAND_NUM_BOUND_ADDR);
        addr_integrate = { start_bit, rd_bit, wr_bit, rand_addr };
        $display("Random Number: ", addr_integrate);
        $fdisplay(f, "%8b", addr_integrate);
        //Creating data for write or read
        start_bit        = 1'b1;
        rand_data        = randomBoundNum(RAND_NUM_BOUND_ADDR);
        rand_data_two    = randomBoundNum(RAND_NUM_BOUND_ADDR);
        data_integrate   = { start_bit, rand_data };
        data_integrate_two = { start_bit, rand_data_two };
        $display("Random Number: ", data_integrate);
        $fdisplay(f, "%8b", data_integrate);
        BossAddressIn = addr_integrate;
        if (wr_bit) begin
            BossDATAIn = data_integrate;
            LOAD = data_integrate_two;
            load = 1;
        end
        else begin
            BossDATAIn = data_integrate;
            LOAD       = data_integrate_two;
            load = 1;
        end
        #(2*period);
        load = 0;
        BossRequestIn = 1;
        #(3*period); //Waiting to see if Master requests for data. If so it will grant access.
        if (grantAccessOut[1]) begin
            #period;
            for(i2 = 0; i2 < ADDR_SERIAL_BIT_WIDTH; i2 = i2 + 1)begin
                #period;
            end
            BossRequestIn = 0;
        end
        #period;
        #period;
        //Check if the Address was unloaded successfully.
        if ( (addr_integrate[ ADDR_SERIAL_BIT_WIDTH - 4 : 0 ] >= ADDR_RANGE_BEGIN_ONE) &&
             (addr_integrate[ ADDR_SERIAL_BIT_WIDTH - 4 : 0 ] < ADDR_RANGE_END_ONE) ) begin
            $display("Slave 01");
            if ((Ack_one) && (Valid_addr_1 == addr_integrate)) begin
                $display("Address Transfer Sucess");
            end else begin
                $display("Address Transfer Fail");
            end
        end else if ( (addr_integrate[ ADDR_SERIAL_BIT_WIDTH - 4 : 0 ] >= ADDR_RANGE_BEGIN_TWO) &&
                      (addr_integrate[ ADDR_SERIAL_BIT_WIDTH - 4 : 0 ] < ADDR_RANGE_END_TWO) ) begin
            $display("Slave 02");
            if ((Ack_two) && (Valid_addr_2 == addr_integrate)) begin
                $display("Address Transfer Sucess");
            end else begin
                $display("Address Transfer Fail");
            end
        end
        else begin
            $display("Slave 03");
            if ((Ack_three) && (Valid_addr_3 == addr_integrate)) begin
                $display("Address Transfer Sucess");
            end else begin
                $display("Address Transfer Fail");
            end
        end
        //Now we are in the junction room
        //Split Check...Release Check....Preswaping
        #(period*3)
        preSwapIn = 1;
        Start = 1;
        //Part where we do the swapping.
        for(i3 = 0; i3 < DATA_SERIAL_BIT_WIDTH; i3 = i3 + 1)begin
            #(period);
        end
        Start = 0;
        #(period*(1.5))
        //Check if the data was unloaded successfully.
        if (wr_bit) begin
            if (SLAVEDATA == data_integrate) begin
                if (DATA == data_integrate_two) begin
                    $display("Write Success");
                end else begin
                    $display("Write Fail, DATA");
                end
            end else begin
                if (DATA == data_integrate_two) begin
                    $display("Write Fail, SLAVE");
                end else begin
                    $display("Write Fail, DATA,SLAVE");
                end
            end
        end else begin
            if (SLAVEDATA == data_integrate) begin
                if (DATA == data_integrate_two) begin
                    $display("Read Success");
                end else begin
                    $display("Read Fail, DATA");
                end
            end else begin
                if (DATA == data_integrate_two) begin
                    $display("Read Fail, SLAVE");
                end else begin
                    $display("Read Fail, DATA,SLAVE");
                end
            end
        end
        #(period*(0.5))
        D1 = 1;
        D2 = 1;
        D3 = 1;
        #period;
        #period;
        D1 = 0;
        D2 = 0;
        D3 = 0;
        preSwapIn = 0;
        tempAddr  = 0;
        #(2*period);
        done = 1;
        #(2*period);
    end
    $fclose(f);
end
endmodule
