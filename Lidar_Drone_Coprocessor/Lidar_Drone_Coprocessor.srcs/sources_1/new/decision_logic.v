`timescale 1ns / 1ps

module decision_logic(
    input wire clk,
    input wire [15:0] i_distance,   // Distance from Parser
    input wire i_dist_ready,        // Pulse when new distance arrives
    output reg o_danger_flag        // 1 = STOP/LAND, 0 = SAFE TO FLY
    );

    // Settings
    localparam MIN_SAFE_DIST = 16'd50; // 50 cm limit
    
    // Watchdog: If no data for 20ms, panic!
    // 12MHz * 0.02s = 240,000 ticks.
    localparam WATCHDOG_LIMIT = 240000;
    reg [19:0] watchdog_timer = 0;

    always @(posedge clk) begin
        
        // 1. Manage the Watchdog Timer
        if (i_dist_ready) 
            watchdog_timer <= 0; // Reset timer when we get fresh data
        else if (watchdog_timer < WATCHDOG_LIMIT)
            watchdog_timer <= watchdog_timer + 1;

        // 2. The Decision Logic
        if (watchdog_timer >= WATCHDOG_LIMIT) begin
            // TIMEOUT! Lidar is broken or unplugged.
            o_danger_flag <= 1; 
        end
        else begin
            // Check the distance
            if (i_distance < MIN_SAFE_DIST)
                o_danger_flag <= 1; // Too close!
            else
                o_danger_flag <= 0; // Safe
        end
    end
endmodule