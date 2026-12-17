module UART_rx #(
  parameter clk_per_bit=10
)(
  input wire clk,rst,
  input wire rx_serial,
  output reg [7:0] rx_data,
  output reg rx_done);
  
  localparam IDLE=2'b00;
  localparam START=2'b01;
  localparam DATA=2'b10;
  localparam STOP=2'b11;
  
  reg [1:0] state;
  reg [15:0] clk_count;
  reg [2:0] bit_index;
  
  always@(posedge clk)begin
    if(rst)begin
      rx_data<=8'd0;
      rx_done<=1'b0;
      state<=IDLE;
      clk_count<=0;
      bit_index<=0;
    end
    else begin
      rx_done<=1'b0;
      case(state)
        
        IDLE:begin
          clk_count<=0;
          bit_index<=0;
          if(rx_serial==1'b0)begin
            state<=START;
          end
        end
        
        START:begin
          
          if(clk_count==(clk_per_bit-1)/2)begin
            if(rx_serial==1'b0)begin
              clk_count<=0;
              state<=DATA;
            end
            else begin
              state<=IDLE;
            end
          end
          else begin
            clk_count<=clk_count+1'b1;
          end
        end
        
        DATA:begin
          if(clk_count<clk_per_bit-1)begin
            clk_count<=clk_count+1'b1;
          end
          else begin
            clk_count<=0;
            rx_data[bit_index]<=rx_serial;
          
          
          if(bit_index<7)begin
            bit_index<=bit_index+1'b1;
          end
          else begin
            bit_index<=0;
            state<=STOP;
          end
        end
        end
        
        STOP:begin
          if(clk_count<clk_per_bit-1)begin
            clk_count<=clk_count+1'b1;
          end
          else begin
            clk_count<=0;
            rx_done<=1'b1;
            state<=IDLE;
          end
        end
        default:state<=IDLE;
      endcase
    end
  end
    endmodule
