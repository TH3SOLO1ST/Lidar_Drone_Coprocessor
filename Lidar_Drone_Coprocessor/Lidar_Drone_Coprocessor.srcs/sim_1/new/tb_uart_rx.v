`timescale 1ns / 1ps

module tb_uart_rx();

  reg r_Clock = 0;
  reg r_Rx_Serial = 1;
  wire w_Rx_DV;
  wire [7:0] w_Rx_Byte;

  // Clock period for 12MHz (approx 83.33 ns)
  localparam CLK_PERIOD = 83.33; 
  // Bit period for 115200 baud (approx 8680 ns)
  localparam BIT_PERIOD = 8680;  

  // Instantiate the Unit Under Test (UUT)
  uart_rx #(.CLKS_PER_BIT(104)) UUT (
    .i_Clock(r_Clock),
    .i_Rx_Serial(r_Rx_Serial),
    .o_Rx_DV(w_Rx_DV),
    .o_Rx_Byte(w_Rx_Byte)
  );

  // Generate Clock
  always #(CLK_PERIOD/2) r_Clock = ~r_Clock;

  // Task to send a byte just like a UART line would
  task UART_WRITE_BYTE;
    input [7:0] i_Data;
    integer     ii;
    begin
      // Start Bit (Low)
      r_Rx_Serial = 0;
      #(BIT_PERIOD);
      
      // Data Bits
      for (ii=0; ii<8; ii=ii+1) begin
        r_Rx_Serial = i_Data[ii];
        #(BIT_PERIOD);
      end
      
      // Stop Bit (High)
      r_Rx_Serial = 1;
      #(BIT_PERIOD);
    end
  endtask

  // Main Test
  initial begin
    // Wait a bit
    #1000;
    
    // Send 0x37 (Hex for '7')
    UART_WRITE_BYTE(8'h37);
    
    // Wait
    #10000;
    
    // Send 0xA5 (Random check)
    UART_WRITE_BYTE(8'hA5);
    
    #10000;
    $finish;
  end

endmodule