`timescale 1ns / 1ps

module tb_system_test();
    reg clk = 0;
    reg lidar_line = 1; // The wire FROM the Lidar
    wire fc_line;       // The wire TO the Flight Controller
    wire [1:0] leds;

    // Instantiate the complete FPGA design
    top_module UUT (
        .clk(clk),
        .uart_rx_lidar(lidar_line),
        .uart_tx_fc(fc_line),
        .leds(leds)
    );

    // Clock Generation (12 MHz)
    always #41.66 clk = ~clk;

    // Helper Task: Pretend to be a Lidar sending a byte
    // Note: We speed this up slightly for simulation, but keep ratio close
    localparam BIT_PERIOD = 8680; // 115200 baud
    
    task SEND_LIDAR_BYTE;
        input [7:0] data;
        integer i;
        begin
            lidar_line = 0; // Start Bit
            #(BIT_PERIOD);
            for (i=0; i<8; i=i+1) begin
                lidar_line = data[i];
                #(BIT_PERIOD);
            end
            lidar_line = 1; // Stop Bit
            #(BIT_PERIOD);
        end
    endtask

    initial begin
        // Wait for system to wake up
        #10000;

        // -------------------------------------------------
        // TEST 1: Send a SAFE distance (288 cm)
        // Packet: 59 59 20 01 ...
        // -------------------------------------------------
        SEND_LIDAR_BYTE(8'h59);
        SEND_LIDAR_BYTE(8'h59);
        SEND_LIDAR_BYTE(8'h20); // Low
        SEND_LIDAR_BYTE(8'h01); // High (Dist = 0x0120 = 288cm)
        // Checksum/Junk (Sending 5 dummy zeros to finish packet)
        repeat(5) SEND_LIDAR_BYTE(8'h00);

        // Wait for FPGA to process and Transmit 'F' (Fly)
        #200000; 

        // -------------------------------------------------
        // TEST 2: Send a DANGER distance (16 cm)
        // Packet: 59 59 10 00 ...
        // -------------------------------------------------
        SEND_LIDAR_BYTE(8'h59);
        SEND_LIDAR_BYTE(8'h59);
        SEND_LIDAR_BYTE(8'h10); // Low
        SEND_LIDAR_BYTE(8'h00); // High (Dist = 0x0010 = 16cm)
        repeat(5) SEND_LIDAR_BYTE(8'h00);
        
        // Wait for FPGA to process and Transmit 'S' (Stop)
        #200000;
        
        $finish;
    end
endmodule