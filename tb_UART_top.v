// Code your testbench here
// or browse Examples
module tb_UART_top;

    parameter clk_per_bit = 10;

    reg        clk;
    reg        rst;
    reg        tx_start;
    reg  [7:0] tx_data;
    wire       tx_busy;
    wire       tx_done;
    wire [7:0] rx_data;
    wire       rx_done;
    wire       serial_line;

    UART_top #(
        .clk_per_bit(clk_per_bit)
    ) uut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_busy(tx_busy),
        .tx_done(tx_done),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .serial_line(serial_line)
    );

    always #5 clk = ~clk;

    task send_and_check(input [7:0] byte_to_send);
        begin
            @(posedge clk);
            tx_data  <= byte_to_send;
            tx_start <= 1'b1;
            @(posedge clk);
            tx_start <= 1'b0;

            wait(rx_done == 1'b1);
            @(posedge clk);

            if (rx_data == byte_to_send)
                $display("[PASS] Sent: 8'h%h | Received: 8'h%h", byte_to_send, rx_data);
            else
                $display("[FAIL] Sent: 8'h%h | Received: 8'h%h", byte_to_send, rx_data);
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_UART_top);

        clk      = 0;
        rst      = 1;
        tx_start = 1'b0;
        tx_data  = 8'h00;

        #25 rst = 0;
        #20;

        send_and_check(8'hA5);
        #30;

        send_and_check(8'h3C);
        #30;

        send_and_check(8'hFF);
        #50;

        $finish;
    end

endmodule
