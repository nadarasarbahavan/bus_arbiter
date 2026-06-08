`timescale 1ns / 1ps
// Company: ENTC, University of Moratuwa
// Author: Miyuru Thathsara | Nadarasar Bahavan
// Create Date: 12/17/2020 12:45:05 AM
// Design Name: Number of Bits calc
// Module Name: log
// Project Name: System Bus

function integer count2width(input integer value);
    if (value <= 1) begin
        count2width = 1;
    end
    else begin
        value = value - 1;
        for (count2width = 0; value > 0; count2width = count2width + 1) begin
            value = value >> 1;
        end
    end
endfunction
