`timescale 1ns / 1ps

module tb_uart_tx();
  reg r_Clock = 0;
  reg r_Tx_DV = 0;
  reg [7:0] r_Tx_Byte = 0;
  wire w_Tx_Active;
  wire w_Tx_Serial;
  wire w_Tx_Done;
   
  uart_tx #(.CLKS_PER_BIT(104)) UUT (
    .i_Clock(r_Clock),
    .i_Tx_DV(r_Tx_DV),
    .i_Tx_Byte(r_Tx_Byte),
    .o_Tx_Active(w_Tx_Active),
    .o_Tx_Serial(w_Tx_Serial),
    .o_Tx_Done(w_Tx_Done)
    );
   
  always #41.66 r_Clock = ~r_Clock; // 12 MHz
   
  initial begin
    #1000;
    
    // Send 0x55 (Binary 01010101) - Great for testing timing
    r_Tx_DV = 1;
    r_Tx_Byte = 8'h55;
    #83; // Pulse valid for 1 clock
    r_Tx_DV = 0;
    
    // Wait for it to finish
    @(posedge w_Tx_Done);
    
    #1000;
    $finish;
  end
   
endmodule