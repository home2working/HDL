module pwm_generator # (
    parameter WIDTH = 16
)(
    input  wire clk,
    input  wire rst_n,
    input  wire [WIDTH-1:0] period,  // 山の頂点までのカウント値
    input  wire [WIDTH-1:0] duty,    // 操作量
    output reg  pwm_out
);

    reg [WIDTH-1:0] counter;
    reg dir; // 0: Up, 1: Down

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= 0;
            dir <= 0;
            pwm_out <= 0;
        end else begin
            // 三角波（アップダウン）カウンタのロジック
            if (dir == 0) begin // カウントアップ
                if (counter >= period - 1)
                    dir <= 1;
                else
                    counter <= counter + 1;
            end else begin // カウントダウン
                if (counter <= 1)
                    dir <= 0;
                else
                    counter <= counter - 1;
            end

            // センターアライン比較
            // カウンタがduty値より小さい時に出力
            if (counter < duty) begin
                pwm_out <= 1;
            end else begin
                pwm_out <= 0;
            end
        end
    end
endmodule
