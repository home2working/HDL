import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import pandas as pd
import re
import numpy as np

def safe_int(val):
    try:
        # 数字とマイナス記号以外を削除して数値化
        cleaned = re.sub(r'[^0-9\-]', '', str(val))
        return int(cleaned) if cleaned not in ('', '-') else None
    except:
        return None

data = []
# result.csvから正規表現でデータを抽出
try:
    with open('result.csv', 'r') as f:
        for line in f:
            match = re.search(r'Time=(\d+)\s*\|\s*Target=([^|]+)\s*\|\s*FB=([^|]+)\s*\|\s*Duty=([^|]+)', line)
            if match:
                t = int(match.group(1))
                tgt = safe_int(match.group(2))
                fb = safe_int(match.group(3))
                dty = safe_int(match.group(4))
                
                if all(v is not None for v in [t, tgt, fb, dty]):
                    data.append([t / 1e6, tgt, fb, dty])
except FileNotFoundError:
    print("Error: result.csv が見つかりません。")

if not data:
    print("Error: 有効なデータが見つかりませんでした。")
    print("result.csv の中身を確認してください。'Time=...' で始まる行はありますか？")
else:
    df = pd.DataFrame(data, columns=['time_ms', 'target', 'fb', 'duty'])
    
    # 確実に数値型(float)に変換
    for col in df.columns:
        df[col] = pd.to_numeric(df[col], errors='coerce')
    
    # 念のためNaNを削除
    df = df.dropna()

    if df.empty:
        print("Error: データ処理後のDataFrameが空です。")
    else:
        fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(10, 8), sharex=True)
        plt.subplots_adjust(hspace=0.3)

        # 上段：Target vs Feedback
        ax1.plot(df['time_ms'], df['target'], 'r--', label='Target', alpha=0.9, drawstyle='steps-post')
        ax1.plot(df['time_ms'], df['fb'], 'b-', label='Feedback', alpha=0.6)
        
        if len(df) > 20:
            df['fb_smooth'] = df['fb'].rolling(window=20, center=True).mean()
            ax1.plot(df['time_ms'], df['fb_smooth'], 'g-', label='FB (Smoothed)', linewidth=2)

        ax1.set_ylabel('Digital Value')
        ax1.set_title('PI Control: Target Tracking Response')
        ax1.legend(loc='upper right')
        ax1.grid(True, linestyle='--', alpha=0.5)

        # 下段：Duty (エラー回避のため astype(float) を明示)
        ax2.fill_between(df['time_ms'].values, 0, df['duty'].values.astype(float), color='orange', alpha=0.3, label='PWM Duty')
        ax2.plot(df['time_ms'], df['duty'], color='darkorange', linewidth=1)
        ax2.set_ylabel('Duty Cycle (0-511)')
        ax2.set_xlabel('Time (ms)')
        ax2.set_title('Controller Output (Duty)')
        ax2.legend(loc='upper right')
        ax2.grid(True, linestyle='--', alpha=0.5)

        plt.savefig('system_response.png', dpi=300)
        print("Success: system_response.png を保存しました。")
