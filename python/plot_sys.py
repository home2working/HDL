import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import pandas as pd
import re

def safe_int(val):
    try:
        cleaned = re.sub(r'[^0-9\-]', '', val)
        return int(cleaned) if cleaned not in ('', '-') else None
    except: return None

data = []
with open('../result.csv', 'r') as f:
    for line in f:
        match = re.search(r'Time=(\d+)\s*\|\s*Target=([^|]+)\s*\|\s*FB=([^|]+)\s*\|\s*Duty=([^|]+)', line)
        if match:
            t, tgt, fb, dty = int(match.group(1)), safe_int(match.group(2)), safe_int(match.group(3)), safe_int(match.group(4))
            if tgt is not None and fb is not None:
                data.append([t / 1e6, tgt, fb, dty if dty is not None else 0])

df = pd.DataFrame(data, columns=['time_ms', 'target', 'fb', 'duty'])
# CICのギザギザを滑らかにする（移動平均）
df['fb_smooth'] = df['fb'].rolling(window=10).mean()



fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(10, 8), sharex=True)

ax1.plot(df['time_ms'], df['target'], 'r--', label='Target', alpha=0.8)
ax1.plot(df['time_ms'], df['fb'], 'b', label='FB (Raw)', alpha=0.3)
ax1.plot(df['time_ms'], df['fb_smooth'], 'b', label='FB (Filtered)', linewidth=2)
ax1.set_ylabel('Digital Value')
ax1.legend()
ax1.grid(True, which='both', linestyle='--', alpha=0.5)

ax2.step(df['time_ms'], df['duty'], 'g', where='post', label='PWM Duty')
ax2.set_ylabel('Duty (0-1024)')
ax2.set_xlabel('Time (ms)')
ax2.legend()
ax2.grid(True, which='both', linestyle='--', alpha=0.5)

plt.tight_layout()
plt.savefig('system_response.png')
print("Graph saved as system_response.png")
