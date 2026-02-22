import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import re

analog_ref = []
cic_out = []

with open('../ds_result.csv', 'r') as f:
    for line in f:
        # 正規表現で数値を抽出
        match = re.search(r'In=([-+]?\d*\.\d+|\d+)\s*\|\s*Out=\s*(-?\d+)', line)
        if match:
            analog_ref.append(float(match.group(1)))
            cic_out.append(int(match.group(2)))

# スケール調整（アナログ信号を表示用に拡大）
analog_ref_scaled = [x * 16000 for x in analog_ref]

plt.figure(figsize=(12, 6))
plt.plot(analog_ref_scaled, label='Original Analog Sine (Scaled)', color='red', linestyle='--')
plt.plot(cic_out, label='CIC Recovered Output', color='blue')
plt.title("End-to-End Delta-Sigma & CIC Filter Simulation")
plt.legend()
plt.grid(True)
plt.savefig('ds_system_plot.png')
print("Successfully generated ds_system_plot.png")
