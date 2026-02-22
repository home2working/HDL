`timescale 1ns / 1ps
module tb_pi_controller();
    reg clk;
    reg rst_n;
    reg clk_en;
    reg signed [15:0] ref_val;
    reg signed [15:0] fb_val;
    reg signed [15:0] kp, ki;
    wire signed [15:0] control_out;

    // クロック生成
    always #5 clk = ~clk;

    // PIコントローラインスタンス
    pi_controller uut (
        .clk(clk), .rst_n(rst_n), .clk_en(clk_en),
        .ref_val(ref_val), .fb_val(fb_val),
        .kp(kp), .ki(ki),
        .control_out(control_out)
    );

    initial begin
        // 初期化
        clk = 0; rst_n = 0; clk_en = 0;
        ref_val = 0; fb_val = 0;
        kp = 16'sd100; ki = 16'sd1000; // ゲイン設定
        #100 rst_n = 1;

        // 試験ケース1: ステップ入力（誤差を一定にする）
        ref_val = 16'sd1000; // 目標値を1000に
        fb_val  = 16'sd0;    // フィードバックは0（誤差1000固定）

        repeat(500) begin
            #10 clk_en = 1; // 制御周期のシミュレーション
            #10 clk_en = 0;
            #80;            // 次のサンプリングまで待機
        end

        $finish;
    end

    // 波形をCSVのように表示
    always @(posedge clk) begin
        if (clk_en)
            $display("Time=%0t | Error=%d | Out=%d", $time, (ref_val - fb_val), control_out);
    end
endmodule
