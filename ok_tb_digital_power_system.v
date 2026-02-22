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

    always #5 clk = ~clk;

    ds_modulator_model u_adc (
        .clk(clk), .rst_n(rst_n),
        .analog_in(analog_v_out),
        .ds_out(ds_stream)
    );

    cic_decimator_ds #(
        .STAGES(3),
        .DECIMATION(64),
        .OUT_WIDTH(16)
    ) u_cic (
        .clk(clk), .rst_n(rst_n),
        .ds_in(ds_stream),
        .d_out(fb_val), .d_valid(fb_valid)
    );

    pi_controller u_pi (
        .clk(clk), .rst_n(rst_n),
        .clk_en(fb_valid),
        .ref_val(target_v), .fb_val(fb_val),
        .kp(16'sd5), .ki(16'sd10),  // 低ゲインから開始
        .control_out(duty_val),
        .out_valid()
    );

    pwm_generator u_pwm (
        .clk(clk), .rst_n(rst_n),
        .period(16'd500), .duty(duty_val),
        .pwm_out(pwm_sig)
    );

    always @(posedge clk) begin
        if (pwm_sig) analog_v_out <= analog_v_out + 0.001;
        else analog_v_out <= analog_v_out - 0.001;
        if (analog_v_out < 0) analog_v_out <= 0;
    end

    /*
    initial begin
      // ...これまでの初期化 ...
      #100;
      rst_n = 1;

      // シミュレーションの途中で負荷を2倍重くする（10Ω -> 5Ω）
      #2000000; // 2ms経過後
      r_load = 5.0;
      $display("--- Load Changed: 10 Ohm -> 5 Ohm ---");

      // さらに1ms後、今度は負荷を軽くしてみる（5Ω -> 20Ω）
      #1000000;
      r_load = 20.0;
      $display("--- Load Changed: 5 Ohm -> 20 Ohm ---"); 
    end
    */

    initial begin
        clk = 0; rst_n = 0;
        #100 rst_n = 1;
        #4000000;
        $finish;
    end

    always @(posedge clk) begin
        if (fb_valid)
            $display("Time=%0t | Target=%d | FB=%d | Duty=%d", $time, target_v, fb_val, duty_val);
    end
endmodule
