`timescale 1ns / 1ps

module tb_digital_power_system();
    reg clk;
    reg rst_n;
    real analog_v_out = 0.0;
    wire ds_stream;
    wire signed [15:0] fb_val;
    wire fb_valid;
    wire signed [15:0] duty_val;
    wire pwm_sig;
    reg signed [15:0] target_v = 16'sd12000;

    // クロック生成 (100MHz)
    initial clk = 0;
    always #5 clk = ~clk;

    // ADCモデル
    ds_modulator_model u_adc (
        .clk(clk), .rst_n(rst_n),
        .analog_in(analog_v_out),
        .ds_out(ds_stream)
    );

    // CICフィルタ (DECIMATION=64)
    cic_decimator_ds #(.DECIMATION(64), .OUT_WIDTH(16)) u_cic (
        .clk(clk), .rst_n(rst_n),
        .ds_in(ds_stream),
        .d_out(fb_val), .d_valid(fb_valid)
    );

    // PIコントローラ
    pi_controller u_pi (
        .clk(clk), .rst_n(rst_n), .clk_en(fb_valid),
        .ref_val(target_v), .fb_val(fb_val),
        .kp(16'sd2), .ki(16'sd4),
        .control_out(duty_val), .out_valid()
    );

    // PWMジェネレータ
    pwm_generator u_pwm (
        .clk(clk), .rst_n(rst_n),
        .period(16'd512), .duty(duty_val),
        .pwm_out(pwm_sig)
    );

    // アナログ挙動
    always @(posedge clk) begin
        if (pwm_sig) analog_v_out <= analog_v_out + 0.002; // 少し速く動かす
        else analog_v_out <= analog_v_out - 0.002;
        if (analog_v_out < 0) analog_v_out <= 0;
    end

    // --- ログ出力の修正 ---
    // fb_validが来た時だけ表示（csvとして読み込める形式を徹底）
    always @(posedge clk) begin
        if (fb_valid && rst_n) begin
            $display("Time=%0d | Target=%d | FB=%d | Duty=%d", $time, target_v, fb_val, duty_val);
        end
    end

    initial begin
        // 初期化
        rst_n = 0;
        #1000;
        rst_n = 1;
        $display("Simulation Started");

        // 12,000へ向かう
        #2000000; 

        // 目標値変更
        target_v = 16'sd15000;
        #2000000;

        // 目標値変更
        target_v = 16'sd8000;
        #2000000;

        $display("Simulation Finished");
        $finish;
    end
endmodule
