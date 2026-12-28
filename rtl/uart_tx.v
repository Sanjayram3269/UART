module uart_tx #(parameter integer CLKS_PER_BIT = 16) (
    input wire clk, input wire rst_n, input wire tx_start,
    input wire [7:0] tx_data, output reg tx_serial,
    output reg tx_busy, output reg tx_done
);
    localparam [1:0] IDLE=2'd0, START=2'd1, DATA=2'd2, STOP=2'd3;
    reg [1:0] state;
    reg [15:0] clk_count;
    reg [2:0] bit_index;
    reg [7:0] data_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state<=IDLE; clk_count<=0; bit_index<=0; data_reg<=0;
            tx_serial<=1'b1; tx_busy<=1'b0; tx_done<=1'b0;
        end else begin
            tx_done<=1'b0;
            case(state)
                IDLE: begin
                    tx_serial<=1'b1; tx_busy<=1'b0; clk_count<=0; bit_index<=0;
                    if(tx_start) begin
                        data_reg<=tx_data; tx_busy<=1'b1;
                        tx_serial<=1'b0; state<=START;
                    end
                end
                START: begin
                    if(clk_count==CLKS_PER_BIT-1) begin
                        clk_count<=0; tx_serial<=data_reg[0]; state<=DATA;
                    end else clk_count<=clk_count+1'b1;
                end
                DATA: begin
                    if(clk_count==CLKS_PER_BIT-1) begin
                        clk_count<=0;
                        if(bit_index==3'd7) begin
                            tx_serial<=1'b1; state<=STOP;
                        end else begin
                            bit_index<=bit_index+1'b1;
                            tx_serial<=data_reg[bit_index+1'b1];
                        end
                    end else clk_count<=clk_count+1'b1;
                end
                STOP: begin
                    if(clk_count==CLKS_PER_BIT-1) begin
                        clk_count<=0; tx_done<=1'b1; tx_busy<=1'b0; state<=IDLE;
                    end else clk_count<=clk_count+1'b1;
                end
                default: state<=IDLE;
            endcase
        end
    end
endmodule
