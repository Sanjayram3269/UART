timescale 1ns/1ps
module tb_uart_loopback;
    localparam integer CLKS_PER_BIT=16;
    reg clk=0, rst_n=0, tx_start=0;
    reg [7:0] tx_data=0;
    wire tx_serial, tx_busy, tx_done;
    wire [7:0] rx_data;
    wire rx_valid, framing_error;
    integer pass_count=0, fail_count=0;

    always #5 clk=~clk;

    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) tx (
        .clk(clk), .rst_n(rst_n), .tx_start(tx_start), .tx_data(tx_data),
        .tx_serial(tx_serial), .tx_busy(tx_busy), .tx_done(tx_done)
    );
    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) rx (
        .clk(clk), .rst_n(rst_n), .rx_serial(tx_serial), .rx_data(rx_data),
        .rx_valid(rx_valid), .framing_error(framing_error)
    );

    task send_byte(input [7:0] value);
        begin
            @(negedge clk); tx_data=value; tx_start=1'b1;
            @(negedge clk); tx_start=1'b0;
            wait(rx_valid);
            if(rx_data===value && framing_error===1'b0) begin
                pass_count=pass_count+1;
                $display("PASS: sent=%02h received=%02h",value,rx_data);
            end else begin
                fail_count=fail_count+1;
                $display("FAIL: sent=%02h received=%02h framing_error=%b",
                         value,rx_data,framing_error);
            end
            @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("uart_loopback.vcd"); $dumpvars(0,tb_uart_loopback);
        repeat(5) @(negedge clk); rst_n=1'b1;
        send_byte(8'h00); send_byte(8'hA5); send_byte(8'h3C);
        send_byte(8'hFF); send_byte(8'h81);
        if(fail_count==0 && pass_count==5)
            $display("RESULT: PASS (%0d tests)",pass_count);
        else
            $display("RESULT: FAIL (pass=%0d fail=%0d)",pass_count,fail_count);
        #20; $finish;
    end
    initial begin
        #200000; $display("TIMEOUT: testbench did not complete"); $finish;
    end
endmodule
