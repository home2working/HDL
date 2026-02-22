import matplotlib
matplotlib.use('Agg')
import pandas as pd
import matplotlib.pyplot as plt
import re

inputs = []
outputs = []

with open('../result_cic.csv', 'r') as f:
    for line in f:
        # In= と Out= の両方を抽出
        match = re.search(r'In=(\d+)\s*\|\s*Out=\s*(-?\d+)', line)
        if match:
            inputs.append(int(match.group(1)))
            outputs.append(int(match.group(2)))

if not outputs:
    print("エラー: データが見つかりませんでした。")
else:
    fig, ax1 = plt.subplots(figsize=(12, 6))

    # --- 左軸: CIC出力 (青色) ---
    ax1.set_xlabel('Sample Index')
    ax1.set_ylabel('CIC Output (Multi-bit)', color='tab:blue')
    ax1.plot(outputs, color='tab:blue', label='CIC Output', linewidth=1.5)
    ax1.tick_params(axis='y', labelcolor='tab:blue')
    ax1.grid(True, linestyle='--', alpha=0.5)

    # --- 右軸: ΔΣ入力 (赤色) ---
    ax2 = ax1.twinx() # 軸を共有
    ax2.set_ylabel('Delta-Sigma Input (1-bit)', color='tab:red')
    # 点(scatter)で描くと、パルスの密度が視覚的にわかりやすくなります
    ax2.scatter(range(len(inputs)), inputs, color='tab:red', s=1, alpha=0.3, label='DS Input')
    ax2.set_ylim(-0.5, 1.5) # 0と1が見やすいように調整
    ax2.tick_params(axis='y', labelcolor='tab:red')

    plt.title("Comparison of Delta-Sigma Input and CIC Filter Output")
    fig.tight_layout()
    plt.savefig('cic_comparison.png')
    print(f"成功: {len(outputs)} 件のデータを cic_comparison.png に保存しました。")

"""
import matplotlib
matplotlib.use('Agg') # 画面を出さずに保存する設定
import pandas as pd
import matplotlib.pyplot as plt
import re

# データを格納するリスト
values = []

# ファイルを1行ずつ読み込む
with open('../result_cic.csv', 'r') as f:
    for line in f:
        # "Out=" の後にある数値（正負含む）を探す
        match = re.search(r'Out=\s*(-?\d+)', line)
        if match:
            # 見つかった数値をリストに追加
            values.append(int(match.group(1)))

if not values:
    print("エラー: 有効なデータが見つかりませんでした。")
else:
    # グラフ描画
    plt.figure(figsize=(12, 5))
    plt.plot(values, color='#1f77b4', linewidth=1.5)
    
    plt.title(r"CIC Filter Output Waveform", fontsize=14)
    plt.xlabel("Sample Index", fontsize=12)
    plt.ylabel("Amplitude", fontsize=12)
    plt.grid(True, which='both', linestyle='--', alpha=0.5)

    # 保存
    plt.savefig('cic_output.png')
    print(f"成功: {len(values)} 件のデータをプロットしました。")
    print("cic_output.png を確認してください。")

"""
