`timescale 1ns / 1ps

module tb_lidar_parser();
    reg clk = 0;
    reg [7:0] rx_byte = 0;
    reg rx_dv = 0;
    wire [15:0] distance;
    wire dist_ready;

    // Instantiate the Parser
    lidar_parser UUT (
        .clk(clk),
        .i_rx_byte(rx_byte),
        .i_rx_dv(rx_dv),
        .o_distance(distance),
        .o_dist_ready(dist_ready)
    );

    always #5 clk = ~clk; // 100MHz clock (fast enough for testing)

    // Task to send one byte to the parser
    task SEND_BYTE;
        input [7:0] data;
        begin
            @(posedge clk);
            rx_byte = data;
            rx_dv = 1;      // Pulse Data Valid
            @(posedge clk);
            rx_dv = 0;      // Turn it off
            #50;            // Wait a bit
        end
    endtask

    initial begin
        #100;
        
        // --- Packet 1: Distance = 0x0120 (288 cm) ---
        // Protocol: 59 59 Dist_L Dist_H ...
        SEND_BYTE(8'h59); // Header 1
        SEND_BYTE(8'h59); // Header 2
        SEND_BYTE(8'h20); // Low Byte (0x20)
        SEND_BYTE(8'h01); // High Byte (0x01) -> Total 0x0120
        
        // Send junk (checksums etc) to finish the packet
        repeat(5) SEND_BYTE(8'h00);

        #100;

        // --- Packet 2: Distance = 0x0010 (16 cm) ---
        SEND_BYTE(8'h59); 
        SEND_BYTE(8'h59); 
        SEND_BYTE(8'h10); // Low 
        SEND_BYTE(8'h00); // High -> Total 0x0010
        
        #200;
        $finish;
    end
endmodule