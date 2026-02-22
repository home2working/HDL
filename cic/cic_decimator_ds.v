module cic_decimator_ds #(
    parameter STAGES = 3,       // 段数 (3段が一般的)
    parameter DECIMATION = 64,  // 間引き比 (通常 32, 64, 128など)
    parameter OUT_WIDTH = 16    // 最終的な出力精度
)(
    input  wire clk,            // ΔΣ変調器と同じ高速クロック
    input  wire rst_n,
    input  wire ds_in,          // 1ビットΔΣ入力
    output reg signed [OUT_WIDTH-1:0] d_out,
    output reg d_valid
);

    // ビット成長の計算: Gain = R^N. 64^3 = 262,144 (約18ビット成長)
    // 1ビット入力なので、内部幅は 1 + 18 = 19ビット以上必要
    localparam ACC_WIDTH = 1 + $clog2(DECIMATION**STAGES);

    // 1ビット入力を +1 / -1 に変換
    wire signed [ACC_WIDTH-1:0] d_ext = ds_in ? 1 : -1;

    // --- 積分器 (Integrators) ---
    reg signed [ACC_WIDTH-1:0] itg [0:STAGES-1];
    integer i;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i=0; i<STAGES; i=i+1) itg[i] <= 0;
        end else begin
            itg[0] <= itg[0] + d_ext;
            for (i=1; i<STAGES; i=i+1) begin
                itg[i] <= itg[i] + itg[i-1];
            end
        end
    end

    // --- 間引き (Decimation) ---
    reg [$clog2(DECIMATION)-1:0] count;
    reg clk_en;
    reg signed [ACC_WIDTH-1:0] itg_latch;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 0;
            clk_en <= 0;
        end else if (count == DECIMATION - 1) begin
            count <= 0;
            clk_en <= 1;
            itg_latch <= itg[STAGES-1];
        end else begin
            count <= count + 1;
            clk_en <= 0;
        end
    end

    // --- 差分器 (Comb stages) ---
    reg signed [ACC_WIDTH-1:0] c_delay [0:STAGES-1];
    reg signed [ACC_WIDTH-1:0] comb [0:STAGES-1];
    integer j;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (j=0; j<STAGES; j=j+1) begin
                c_delay[j] <= 0;
                comb[j] <= 0;
            end
            d_valid <= 0;
        end else if (clk_en) begin
            // 1段目
            comb[0] <= itg_latch - c_delay[0];
            c_delay[0] <= itg_latch;
            // 2段目以降
            for (j=1; j<STAGES; j=j+1) begin
                comb[j] <= comb[j-1] - c_delay[j];
                c_delay[j] <= comb[j-1];
            end

            // 出力スケーリング（上位ビットを抽出）
            d_out <= comb[STAGES-1][ACC_WIDTH-1 : ACC_WIDTH-OUT_WIDTH];
            d_valid <= 1;
        end else begin
            d_valid <= 0;
        end
    end

endmodule
