module pi_controller # (
    parameter DATA_WIDTH = 16,
    parameter COEFF_WIDTH = 16,
    parameter ACCUM_WIDTH = 32
)(
    input  wire clk,
    input  wire rst_n,
    input  wire clk_en,
    input  wire signed [DATA_WIDTH-1:0] ref_val,
    input  wire signed [DATA_WIDTH-1:0] fb_val,
    input  wire signed [COEFF_WIDTH-1:0] kp,
    input  wire signed [COEFF_WIDTH-1:0] ki,
    output reg  signed [DATA_WIDTH-1:0] control_out,
    output reg  out_valid
);
    reg signed [DATA_WIDTH:0]  error;
    reg signed [ACCUM_WIDTH-1:0] integral;

    // 内部計算用
    wire signed [DATA_WIDTH + COEFF_WIDTH:0] p_term = error * kp;
    wire signed [31:0] i_term_half = ((integral * ki) >>> 16); //>>> 1;
    wire signed [31:0] full_result = (p_term + i_term_half) >>> 8;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            error <= 0;
            integral <= 0;
            control_out <= 0;
            out_valid <= 0;
        end else if (clk_en) begin
            error <= ref_val - fb_val;

            // 積分動作 + アンチワインドアップ
            // 出力が飽和していない、または誤差を減らす方向の時のみ積分を蓄積
            /*
            if ((full_result < 1024 && full_result > 0) || 
                (full_result >= 1024 && error < 0) || 
                (full_result <= 0 && error > 0)) begin
                integral <= integral + error;
            end
            */
           if (!((control_out >= 1023 && error > 0) ||
            (control_out <= 0 && error < 0))) begin 
              integral <= integral + error; 
            end
           /*
           if (control_out < 1024 && control_out > 0) begin 
             integral <= integral + error; 
           end
           */

            // 出力リミッター (PWMのPeriod 1024に合わせる)
            if (full_result > 32'sd1024)
                control_out <= 16'sd1024;
            else if (full_result < 32'sd0)
                control_out <= 16'sd0;
            else
                control_out <= full_result[15:0];

            out_valid <= 1;
        end else begin
            out_valid <= 0;
        end
    end
endmodule
