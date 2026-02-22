`timescale 1ns / 1ps

module tb_cic_ds();
    reg clk;
    reg rst_n;
    reg ds_in;
    wire signed [15:0] d_out;
    wire d_valid;

    // クロック生成 (100MHz想定)
    always #5 clk = ~clk;

    // CICフィルタのインスタンス化 (R=64, Stages=3)
    cic_decimator_ds #(
        .STAGES(3),
        .DECIMATION(64),
        .OUT_WIDTH(16)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .ds_in(ds_in),
        .d_out(d_out),
        .d_valid(d_valid)
    );

    // 擬似ΔΣ信号の生成
    // 入力密度を変化させてサイン波のような動きをシミュレート
    integer i, j;
    real sine_val;
    integer threshold;

    initial begin
        // 波形出力用 (GTKWaveで確認可能)
        $dumpfile("tb_cic_ds.vcd");
        $dumpvars(0, tb_cic_ds);

        clk = 0;
        rst_n = 0;
        ds_in = 0;
        #100 rst_n = 1;

        // サイン波状のパルス密度を生成
        for (i = 0; i < 2000; i = i + 1) begin
            // -1.0 ~ 1.0 のサイン波
            sine_val = $sin(2.0 * 3.14159 * i / 500.0);

            // 密度のしきい値を計算 (0 ~ 100)
            threshold = $rtoi((sine_val + 1.0) * 50.0);

            // 1サンプル分（ここでは10クロック分）のパルス密度を制御
            repeat(10) begin
                @(posedge clk);
                if (($random % 100) < (threshold - 50)) 
                    ds_in <= 1;
                else
                    ds_in <= 0;
            end
        end

        #1000 $display("Simulation Finished");
        $finish;
    end

    // 結果の表示
    always @(posedge clk) begin
        if (d_valid) begin
          $display("Time=%0t | In=%b | Out=%d", $time, ds_in, d_out);
        end
    end

endmodule
