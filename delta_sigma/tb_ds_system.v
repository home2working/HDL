`timescale 1ns / 1ps
module tb_ds_system();
    reg clk;
    reg rst_n;
    real analog_sine;
    wire ds_stream;
    wire signed [15:0] cic_out;
    wire cic_valid;

    // 100MHz クロック生成
    always #5 clk = ~clk;

    // 1. ΔΣ変調器 (アナログ -> 1bit)
    ds_modulator_model u_mod (
        .clk(clk),
        .rst_n(rst_n),
        .analog_in(analog_sine),
        .ds_out(ds_stream)
    );

    // 2. CICフィルタ (1bit -> 16bit数値)
    cic_decimator_ds #(
        .STAGES(3),
        .DECIMATION(64),
        .OUT_WIDTH(16)
    ) u_cic (
        .clk(clk),
        .rst_n(rst_n),
        .ds_in(ds_stream),
        .d_out(cic_out),
        .d_valid(cic_valid)
    );

    // シミュレーションシナリオ
    integer i;
    initial begin
        clk = 0; rst_n = 0; analog_sine = 0.0;
        #100 rst_n = 1;

        // 100,000サイクル回して正弦波を入力
        for (i = 0; i < 100000; i = i + 1) begin
            // 振幅0.8（フルスケールより少し抑える）の正弦波
            analog_sine = 0.8 * $sin(2.0 * 3.14159 * i / 2000.0);
            @(posedge clk);
        end
        $finish;
    end

    // 結果出力 (Python読み取り用)
    always @(posedge clk) begin
        if (cic_valid) begin
            // 期待値(アナログ)とCIC出力を並べて表示
            $display("In=%f | Out=%d", analog_sine, cic_out);
        end
    end
endmodule
