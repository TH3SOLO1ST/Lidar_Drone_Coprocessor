`timescale 1ns / 1ps

module lidar_parser(
    input wire clk,
    input wire [7:0] i_rx_byte,    // Byte from UART module
    input wire i_rx_dv,            // "Data Valid" pulse from UART module
    output reg [15:0] o_distance,  // Combined Distance (in cm)
    output reg o_dist_ready        // Pulse when distance is updated
    );

    // States for our machine
    localparam S_HEADER1 = 0;
    localparam S_HEADER2 = 1;
    localparam S_DIST_L  = 2;
    localparam S_DIST_H  = 3;
    localparam S_SKIP    = 4;

    reg [2:0] state = S_HEADER1;
    reg [2:0] byte_counter = 0; // To count the bytes we want to skip
    reg [7:0] temp_dist_l = 0;

    always @(posedge clk) begin
        o_dist_ready <= 0; // Default to 0

        // Only react when a new byte arrives (dv is High)
        if (i_rx_dv) begin
            case (state)
                
                // 1. Look for first 0x59
                S_HEADER1: begin
                    if (i_rx_byte == 8'h59)
                        state <= S_HEADER2;
                    else
                        state <= S_HEADER1;
                end

                // 2. Look for second 0x59
                S_HEADER2: begin
                    if (i_rx_byte == 8'h59)
                        state <= S_DIST_L;
                    else
                        state <= S_HEADER1; // Reset if we don't get the second header
                end

                // 3. Save Low Byte
                S_DIST_L: begin
                    temp_dist_l <= i_rx_byte;
                    state <= S_DIST_H;
                end

                // 4. Save High Byte & Output Result
                S_DIST_H: begin
                    o_distance <= {i_rx_byte, temp_dist_l}; // Combine High and Low
                    o_dist_ready <= 1; // Tell the system we have new data
                    byte_counter <= 0;
                    state <= S_SKIP;
                end

                // 5. Skip the next 5 bytes (Strength, Temp, Checksum)
                S_SKIP: begin
                    if (byte_counter < 4) begin
                        byte_counter <= byte_counter + 1;
                    end else begin
                        state <= S_HEADER1; // Packet done, look for next one
                    end
                end
                
            endcase
        end
    end
endmodule