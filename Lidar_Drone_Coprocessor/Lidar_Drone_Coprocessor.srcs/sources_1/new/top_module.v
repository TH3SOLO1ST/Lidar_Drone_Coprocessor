`timescale 1ns / 1ps

module top_module(
    input wire clk,           // 12MHz Clock
    input wire uart_rx_lidar, // Input from Lidar
    output wire uart_tx_fc,   // Output to Flight Controller
    output wire [1:0] leds    // Visual Debug
    );

    // ==========================================
    // 1. Internal Wires (The "PCB Traces" inside the chip)
    // ==========================================
    wire rx_dv_pulse;
    wire [7:0] rx_byte_wire;
    wire [15:0] distance_wire;
    wire dist_ready_pulse;
    wire danger_signal;
    wire tx_active;
    wire tx_done;

    // ==========================================
    // 2. Instantiate UART Receiver (Ears)
    // ==========================================
    uart_rx #(.CLKS_PER_BIT(104)) u_ears (
        .i_Clock(clk),
        .i_Rx_Serial(uart_rx_lidar),
        .o_Rx_DV(rx_dv_pulse),
        .o_Rx_Byte(rx_byte_wire)
    );

    // ==========================================
    // 3. Instantiate Parser (Translator)
    // ==========================================
    lidar_parser u_translator (
        .clk(clk),
        .i_rx_byte(rx_byte_wire),
        .i_rx_dv(rx_dv_pulse),
        .o_distance(distance_wire),
        .o_dist_ready(dist_ready_pulse)
    );

    // ==========================================
    // 4. Instantiate Decision Logic (Brain)
    // ==========================================
    decision_logic u_brain (
        .clk(clk),
        .i_distance(distance_wire),
        .i_dist_ready(dist_ready_pulse),
        .o_danger_flag(danger_signal)
    );

    // ==========================================
    // 5. Command Generator (The Glue Logic)
    // ==========================================
    // Every time we get a fresh distance reading, we send a command to the STM32.
    
    reg [7:0] command_to_send;
    reg send_trigger;

    always @(posedge clk) begin
        send_trigger <= 0; // Default off

        if (dist_ready_pulse) begin
            send_trigger <= 1; // Pulse the transmitter
            if (danger_signal)
                command_to_send <= 8'h53; // ASCII 'S' for Stop
            else
                command_to_send <= 8'h46; // ASCII 'F' for Fly
        end
    end

    // ==========================================
    // 6. Instantiate UART Transmitter (Mouth)
    // ==========================================
    uart_tx #(.CLKS_PER_BIT(104)) u_mouth (
        .i_Clock(clk),
        .i_Tx_DV(send_trigger),
        .i_Tx_Byte(command_to_send),
        .o_Tx_Active(tx_active),
        .o_Tx_Serial(uart_tx_fc),
        .o_Tx_Done(tx_done)
    );

    // ==========================================
    // 7. Debug LEDs
    // ==========================================
    // LED 0 lights up if DANGER is true
    // LED 1 blinks when we are transmitting data
    assign leds[0] = danger_signal; 
    assign leds[1] = tx_active;

endmodule