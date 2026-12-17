module UART_tx#(
  parameter clk_per_bit=10
)(
  input wire clk,rst,
  input wire tx_start,
  input wire [7:0] tx_data,
  output reg tx_serial,
  output reg tx_busy,
  output reg tx_done);
  
  localparam IDLE = 2'b00;
  localparam START = 2'b01;
  localparam DATA = 2'b10;
  localparam STOP = 2'b11;
  
  reg [1:0] state;
  reg [15:0] clk_count;
  reg [3:0] bit_index;
  reg [7:0] data_buf;
  
  always@(posedge clk)begin
    if(rst)begin
      state<=IDLE;
      tx_serial<=1'b1;
      tx_done<=1'b0;
      tx_busy<=1'b0;
      clk_count<=0;
      bit_index<=0;
      data_buf<=8'd0;
    end
    else begin
      tx_done<=1'b0;
      
      case(state)
        IDLE:begin
          tx_serial=1'b1;
          clk_count<=0;
          bit_index<=0;
          if(tx_start)begin
            tx_busy<=1'b1;
            data_buf<=tx_data;
            state<=START;
          end
        else begin
          tx_busy<=1'b0;
        end
        end
        
        START:begin
          tx_serial<=1'b0;
          if(clk_count<clk_per_bit)begin
            clk_count<=clk_count+1'b1;
          end
          else begin
            clk_count<=1'b0;
          state<=DATA;
          end
        end
        
        DATA:begin
          tx_serial<=data_buf[bit_index];
          
          if(clk_count<clk_per_bit)begin
            clk_count<=clk_count+1'b1;
          end
          else 
            clk_count<=1'b0;
            if(bit_index<7)begin
              bit_index<=bit_index+1'b1;
            end
            else begin
              bit_index<=1'b0;
              state<=STOP;
            end
        end
        
        STOP:begin
          tx_serial<=1'b1;
          if(clk_count<clk_per_bit)begin
            clk_count<=clk_count+1'b1;
          end else begin
            clk_count<=1'b0;
            tx_done<=1'b1;
            tx_busy<=1'b0;
            state<=IDLE;
          end
        end
        default: state<=IDLE;
      endcase
    end
  end
endmodule
