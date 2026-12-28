module uart_rx #(parameter integer CLKS_PER_BIT = 16) (
    input wire clk, input wire rst_n, input wire rx_serial,
    output reg [7:0] rx_data, output reg rx_valid,
    output reg framing_error
);
    localparam [1:0] IDLE=2'd0, START_BIT=2'd1, DATA_BITS=2'd2, STOP_BIT=2'd3;
    reg [1:0] state;
    reg [15:0] clk_count;
    reg [2:0] bit_index;
    reg [7:0] data_reg;
    reg rx_meta, rx_sync;

    // Synchronize the asynchronous serial input into the local clock domain.
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin rx_meta<=1'b1; rx_sync<=1'b1; end
        else begin rx_meta<=rx_serial; rx_sync<=rx_meta; end
    end

    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state<=IDLE; clk_count<=0; bit_index<=0; data_reg<=0;
            rx_data<=0; rx_valid<=1'b0; framing_error<=1'b0;
        end else begin
            rx_valid<=1'b0; framing_error<=1'b0;
            case(state)
                IDLE: begin
                    clk_count<=0; bit_index<=0;
                    if(rx_sync==1'b0) state<=START_BIT;
                end
                START_BIT: begin
                    if(clk_count==(CLKS_PER_BIT/2)-1) begin
                        clk_count<=0;
                        if(rx_sync==1'b0) state<=DATA_BITS;
                        else state<=IDLE;
                    end else clk_count<=clk_count+1'b1;
                end
                DATA_BITS: begin
                    if(clk_count==CLKS_PER_BIT-1) begin
                        clk_count<=0; data_reg[bit_index]<=rx_sync;
                        if(bit_index==3'd7) begin bit_index<=0; state<=STOP_BIT; end
                        else bit_index<=bit_index+1'b1;
                    end else clk_count<=clk_count+1'b1;
                end
                STOP_BIT: begin
                    if(clk_count==CLKS_PER_BIT-1) begin
                        clk_count<=0;
                        if(rx_sync==1'b1) begin rx_data<=data_reg; rx_valid<=1'b1; end
                        else framing_error<=1'b1;
                        state<=IDLE;
                    end else clk_count<=clk_count+1'b1;
                end
                default: state<=IDLE;
            endcase
        end
    end
endmodule
