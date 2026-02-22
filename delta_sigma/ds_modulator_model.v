`timescale 1ns / 1ps
module ds_modulator_model (
    input  wire clk,
    input  wire rst_n,
    input  real analog_in,  // -1.0 ～ 1.0
    output reg  ds_out
);
    real integrator = 0.0;
    real feedback = 0.0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            integrator <= 0.0;
            ds_out <= 0;
            feedback <= -1.0;
        end else begin
            integrator <= integrator + (analog_in - feedback);
            if (integrator >= 0.0) begin
                ds_out <= 1;
                feedback <= 1.0;
            end else begin
                ds_out <= 0;
                feedback <= -1.0;
            end
        end
    end
endmodule
