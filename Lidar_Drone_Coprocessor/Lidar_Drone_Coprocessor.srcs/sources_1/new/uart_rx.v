`timescale 1ns / 1ps

module uart_rx 
  #(parameter CLKS_PER_BIT = 104) // Default for 12MHz clock & 115200 baud
  (
   input wire i_Clock,
   input wire i_Rx_Serial,
   output reg o_Rx_DV,      // Data Valid pulse (1 clock cycle long)
   output reg [7:0] o_Rx_Byte // The byte we received
   );
   
  // State Machine States
  localparam s_IDLE         = 3'b000;
  localparam s_RX_START_BIT = 3'b001;
  localparam s_RX_DATA_BITS = 3'b010;
  localparam s_RX_STOP_BIT  = 3'b011;
  localparam s_CLEANUP      = 3'b100;
   
  reg [2:0] r_SM_Main     = 0;
  reg [7:0] r_Clock_Count = 0;
  reg [2:0] r_Bit_Index   = 0;
  reg [7:0] r_Rx_Byte     = 0;
  reg r_Rx_Data_R = 1;
  reg r_Rx_Data   = 1;
   
  // Double-register the incoming data to remove metastability (glitch protection)
  always @(posedge i_Clock)
  begin
    r_Rx_Data_R <= i_Rx_Serial;
    r_Rx_Data   <= r_Rx_Data_R;
  end
   
  // The Main State Machine
  always @(posedge i_Clock)
  begin
      
    case (r_SM_Main)
      
      // 1. Wait for line to go LOW (Start Bit)
      s_IDLE :
        begin
          o_Rx_DV       <= 1'b0;
          r_Clock_Count <= 0;
          r_Bit_Index   <= 0;
           
          if (r_Rx_Data == 1'b0) // Start bit detected
            r_SM_Main <= s_RX_START_BIT;
          else
            r_SM_Main <= s_IDLE;
        end
       
      // 2. Check middle of Start Bit to make sure it's still Low
      s_RX_START_BIT :
        begin
          if (r_Clock_Count == (CLKS_PER_BIT-1)/2)
          begin
            if (r_Rx_Data == 1'b0)
            begin
              r_Clock_Count <= 0;  // Reset counter
              r_SM_Main     <= s_RX_DATA_BITS;
            end
            else
              r_SM_Main <= s_IDLE; // False alarm
          end
          else
          begin
            r_Clock_Count <= r_Clock_Count + 1;
            r_SM_Main     <= s_RX_START_BIT;
          end
        end
       
      // 3. Sample the 8 Data Bits
      s_RX_DATA_BITS :
        begin
          if (r_Clock_Count < CLKS_PER_BIT-1)
          begin
            r_Clock_Count <= r_Clock_Count + 1;
            r_SM_Main     <= s_RX_DATA_BITS;
          end
          else
          begin
            r_Clock_Count          <= 0;
            r_Rx_Byte[r_Bit_Index] <= r_Rx_Data; // Save the bit
             
            if (r_Bit_Index < 7)
            begin
              r_Bit_Index <= r_Bit_Index + 1;
              r_SM_Main   <= s_RX_DATA_BITS;
            end
            else
            begin
              r_Bit_Index <= 0;
              r_SM_Main   <= s_RX_STOP_BIT;
            end
          end
        end
       
      // 4. Handle Stop Bit
      s_RX_STOP_BIT :
        begin
          if (r_Clock_Count < CLKS_PER_BIT-1)
          begin
            r_Clock_Count <= r_Clock_Count + 1;
            r_SM_Main     <= s_RX_STOP_BIT;
          end
          else
          begin
            o_Rx_DV       <= 1'b1; // Output valid flag!
            o_Rx_Byte     <= r_Rx_Byte;
            r_Clock_Count <= 0;
            r_SM_Main     <= s_CLEANUP;
          end
        end
       
      // 5. Cleanup
      s_CLEANUP :
        begin
          r_SM_Main <= s_IDLE;
          o_Rx_DV   <= 1'b0;
        end
       
      default :
        r_SM_Main <= s_IDLE;
         
    endcase
  end
   
endmodule