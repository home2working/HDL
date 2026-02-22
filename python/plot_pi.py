import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import pandas as pd
import re
import os

# --- 1. データの読み込み ---
data = []
# ファイルパスを現在のディレクトリにある前提で修正（適宜書き換えてください）
file_path = '../pi/result.csv' 

if not os.path.exists(file_path):
    print(f"エラー: ファイル '{file_path}' が見つかりません。パスを確認してください。")
    exit()

with open(file_path, 'r') as f:
    for line in f:
        # \s* を使って、数字の前の任意の数のスペースに対応させます
        # Error=\s*([-?]\d+) とすることで「Error=  1000」を正しく拾えます
        match = re.search(r'Time=(\d+)\s*\|\s*Error=\s*([-? \d]+)\s*\|\s*Out=\s*([-? \d]+)', line)
        
        if match:
            # strip() で余計な空白を消してから数値に変換
            time_val = int(match.group(1))
            error_val = int(match.group(2).strip())
            out_val = int(match.group(3).strip())
            data.append([time_val, error_val, out_val])

if not data:
    print("--------------------------------------------------")
    print("データが見つかりませんでした。以下の点を確認してください：")
    print("1. result.csv の中身が空ではないか")
    print("2. ログの形式が 'Time=... | Error=... | Out=...' になっているか")
    print("--------------------------------------------------")
    exit()

df = pd.DataFrame(data, columns=['time', 'error', 'actual_out'])

# --- 2. グラフの描画 ---
fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(12, 8), sharex=True)

ax1.step(df['time'], df['error'], where='post', color='tab:red', linewidth=1.5)
ax1.set_ylabel('Error Input (ref - fb)')
ax1.set_title('PI Controller Step Response Analysis')
ax1.grid(True, which='both', linestyle='--', alpha=0.5)

ax2.step(df['time'], df['actual_out'], where='post', color='tab:blue', linewidth=2, label='Total PI Output')
ax2.fill_between(df['time'], df['actual_out'], step="post", alpha=0.2, color='tab:blue')
ax2.set_xlabel('Simulation Time [ns]')
ax2.set_ylabel('Control Output (Duty)')
ax2.legend(loc='upper left')
ax2.grid(True, which='both', linestyle='--', alpha=0.5)

plt.tight_layout()
plt.savefig('pi_waveform.png')
print(f"成功: {len(df)} 件のデータを処理し 'pi_waveform.png' を保存しました。")
