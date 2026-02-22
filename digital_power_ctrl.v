module digital_power_ctrl (
    input  wire clk,
    input  wire rst_n,
    input  wire ds_in,          // ADCからの1bit入力
    input  wire [15:0] target,  // 目標電圧（デジタル値）
    output wire pwm_out         // 電源回路へのゲート信号
);
    wire [15:0] feedback;
    wire f_valid;
    wire [15:0] duty_val;

    // 1. CIC Filter
    cic_decimator_ds #(3, 64, 16) u_cic (
        .clk(clk), .rst_n(rst_n), .ds_in(ds_in),
        .d_out(feedback), .d_valid(f_valid)
    );

    // 2. PI Controller
    pi_controller u_pi (
        .clk(clk), .rst_n(rst_n), .clk_en(f_valid),
        .ref_val(target), .fb_val(feedback),
        .kp(16'sd400), .ki(16'sd20), // ゲインは調整用
        .control_out(duty_val)
    );

    // 3. PWM Generator
    pwm_generator u_pwm (
        .clk(clk), .rst_n(rst_n),
        .period(16'd1024), // 約100kHz (100MHzクロック時)
        .duty(duty_val),
        .pwm_out(pwm_out)
    );
endmodule
