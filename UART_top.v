// Code your design here
// Code your design here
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



module UART_top #(
    parameter clk_per_bit = 10
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       tx_start,
    input  wire [7:0] tx_data,
    output wire       tx_busy,
    output wire       tx_done,
    output wire [7:0] rx_data,
    output wire       rx_done,
    output wire       serial_line
);

    UART_tx #(
        .clk_per_bit(clk_per_bit)
    ) tx_inst (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_serial(serial_line),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    UART_rx #(
        .clk_per_bit(clk_per_bit)
    ) rx_inst (
        .clk(clk),
        .rst(rst),
        .rx_serial(serial_line),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

endmodule




