module cic_filter #(
    parameter WIDTH = 16,      // 入力ビット幅
    parameter STAGES = 3,     // 段数
    parameter DECIMATION = 4  // 間引き比
)(
    input  wire clk,
    input  wire rst_n,
    input  wire signed [WIDTH-1:0] d_in,
    output reg  signed [WIDTH+5:0] d_out, // ビット成長を考慮
    output reg  d_valid
);

    // 内部信号のビット幅計算 (Gain = R^N = 4^3 = 64 -> +6ビット)
    localparam ACC_WIDTH = WIDTH + 6;

    // --- 積分器セクション (Integrators) ---
    reg signed [ACC_WIDTH-1:0] itg0, itg1, itg2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            itg0 <= 0; itg1 <= 0; itg2 <= 0;
        end else begin
            itg0 <= itg0 + d_in;
            itg1 <= itg1 + itg0;
            itg2 <= itg2 + itg1;
        end
    end

    // --- 間引きセクション (Decimation) ---
    reg [2:0] count;
    reg clk_en;
    reg signed [ACC_WIDTH-1:0] itg_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 0;
            clk_en <= 0;
        end else if (count == DECIMATION - 1) begin
            count <= 0;
            clk_en <= 1;
            itg_reg <= itg2; // 積分器の出力をラッチ
        end else begin
            count <= count + 1;
            clk_en <= 0;
        end
    end

    // --- 差分器セクション (Comb stages) ---
    reg signed [ACC_WIDTH-1:0] c_itg0, c_itg1, c_itg2;
    reg signed [ACC_WIDTH-1:0] comb0, comb1, comb2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            c_itg0 <= 0; c_itg1 <= 0; c_itg2 <= 0;
            comb0  <= 0; comb1  <= 0; comb2  <= 0;
            d_valid <= 0;
        end else if (clk_en) begin
            // 差分計算: y[n] = x[n] - x[n-1]
            comb0 <= itg_reg - c_itg0;
            c_itg0 <= itg_reg;

            comb1 <= comb0 - c_itg1;
            c_itg1 <= comb0;

            comb2 <= comb1 - c_itg2;
            c_itg2 <= comb1;

            d_out <= comb2;
            d_valid <= 1;
        end else begin
            d_valid <= 0;
        end
    end

endmodule
