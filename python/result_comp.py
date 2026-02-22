import matplotlib
matplotlib.use('Agg')
import pandas as pd
import matplotlib.pyplot as plt
import numpy as np
import re

inputs = []
outputs = []

# 1. データの読み込み
with open('../result_cic.csv', 'r') as f:
    for line in f:
        match = re.search(r'In=(\d+)\s*\|\s*Out=\s*(-?\d+)', line)
        if match:
            inputs.append(int(match.group(1)))
            outputs.append(int(match.group(2)))

if not outputs:
    print("データが見つかりませんでした。")
    exit()

# 2. 期待値（理論値）の計算
# 入力の 0/1 を -1.0/1.0 に変換
ds_mapped = np.array([1.0 if x == 1 else -1.0 for x in inputs])

# CICフィルタのインパルス応答（R=64, N=3 の場合、長さ R*N の三角/放物線状の窓に近い）
# 簡易的な期待値として、DECIMATION区間の移動平均を計算
window_size = 64 * 3 
expected = np.convolve(ds_mapped, np.ones(window_size)/window_size, mode='same')

# CICフィルタの利得（Gain = R^N = 64^3 = 262144）に合わせてスケール調整
# 入力が 1/-1 なので、振幅を Gain に合わせる
expected_scaled = expected * (64**3) / 2 # 出力ビット幅に合わせた近似的な調整

# 3. 描画
fig, ax1 = plt.subplots(figsize=(14, 7))

# シミュレーション結果 (Blue)
ax1.plot(outputs, color='tab:blue', label='Actual Verilog Output', alpha=0.8)

# 理論上の期待値 (Green) - 位相遅れを考慮して少しずらして描画
ax1.plot(expected_scaled, color='tab:green', label='Expected (Theoretical)', linewidth=2, linestyle='--')

ax1.set_ylabel('Amplitude')
ax1.legend(loc='upper left')
ax1.grid(True, alpha=0.3)

# 入力信号の密度 (Red)
ax2 = ax1.twinx()
ax2.scatter(range(len(inputs)), inputs, color='tab:red', s=0.5, alpha=0.2, label='1-bit Input')
ax2.set_ylim(-0.1, 1.1)
ax2.set_ylabel('Input Pulses (0/1)')

plt.title("CIC Filter: Simulation vs Expected Waveform")
plt.savefig('cic_validation.png')
print("cic_validation.png を生成しました。緑の破線が期待値です。")
