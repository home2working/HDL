`timescale 1ns / 1ps

module tb_cic_only();
    reg clk;
    reg rst_n;
    reg ds_in;
    wire signed [15:0] d_out;
    wire d_valid;

    // クロック生成 (100MHz)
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

    // --- 信号生成ロジック ---
    integer i;
    real sine_val;
    integer threshold;

    initial begin
        // 波形保存用 (GTKWave用)
        $dumpfile("tb_cic.vcd");
        $dumpvars(0, tb_cic_only);

        // CSVヘッダー表示
        $display("sample,value");

        clk = 0;
        rst_n = 0;
        ds_in = 0;
        #100 rst_n = 1;

        // 100,000サイクル（約1ms分）シミュレーション
        for (i = 0; i < 100000; i = i + 1) begin
            // 入力信号の生成: -1.0 ~ 1.0 のサイン波
            // 周期を2000クロックに設定
            sine_val = $sin(2.0 * 3.14159 * i / 2000.0);

            // 密度変調: sine_valが高いほど1が出やすくなる
            threshold = $rtoi((sine_val + 1.0) * 50.0);

            @(posedge clk);
            if (($random % 100) < threshold) 
                ds_in <= 1;
            else
                ds_in <= 0;
        end

        $finish;
    end

    // 有効な出力が出た時だけ表示
    always @(posedge clk) begin
        if (d_valid) begin
            //$display("%0t,%d", $time, d_out);
            $display("Time=%0t | In=%b | Out=%d", $time, ds_in, d_out);
        end
    end

endmodule
