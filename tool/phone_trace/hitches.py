"""從 Perfetto 追蹤判斷夜讀每一段動畫，眼睛看不看得出卡（判斷在 perceive.py）。

畫面換上螢幕的時刻取系統的幀時間軸（FrameTimeline，Android 12 起），沒有就用
繪製執行緒畫完的時刻代替。每一段動畫印一行結論；看得出卡的地方再列那一幀前後
主執行緒與繪製執行緒各花多久、主執行緒上幀以外的工作，方便找原因
（`frames.py`、`window.py` 往下查）。

用法：python tool/phone_trace/hitches.py trace.pftrace
"""
import sys

from perceive import Frame, Touch, beat_of, responses, segments
from trace_common import Trace

t = Trace(sys.argv[1])
presents = t.presents()
source = '系統幀時間軸'
if not presents:
    presents = [d.ts + d.dur for d in t.draws()]
    source = '繪製執行緒畫完（系統幀時間軸沒有夜讀的幀）'
beat_ns = t.beat_ns() or beat_of([Frame(p / 1e6) for p in presents]) * 1e6


def busy_ms(utid, lo, hi):
    row = t.q(f"""select sum(min(ts+dur,{hi}) - max(ts,{lo})) as d from sched
     where utid={utid} and ts < {hi} and ts+dur > {lo}""")[0]
    return (row.d or 0) / 1e6


frames = []
for i, at in enumerate(presents):
    idle = False
    if i and at - presents[i - 1] > beat_ns * 1.5:
        lo, hi = presents[i - 1], at
        gap = (hi - lo) / 1e6
        # 主執行緒和繪製執行緒在間隔裡都幾乎沒在跑：沒人要求畫新的一幀，畫面本來就靜止。
        idle = max(busy_ms(t.main, lo, hi), busy_ms(t.raster, lo, hi)) < gap * 0.3
    frames.append(Frame(at=t.ms(at), idle_before=idle))

touches = [Touch(at=t.ms(x.ts), kind=x.name.split('ACTION_')[1].split()[0]) for x in t.inputs()]
beat = beat_ns / 1e6
print(f'換上螢幕的時刻：{source}；一拍 {beat:.2f}ms；共 {len(frames)} 幀')
print('觸控：', ', '.join(f'{x.at:.0f}ms {x.kind}' for x in touches))
for r in responses(frames, touches):
    print(f'{r.at:8.0f}ms 放開到下一幀 {r.ms:5.1f}ms{"  反應慢" if r.slow else ""}')
for s in segments(frames, touches, beat):
    print(f'{s.start:8.0f}–{s.end:.0f}ms {s.verdict:6} {s.frames} 幀、最長間隔 {s.worst_gap:.1f}ms、'
          f'每秒卡頓 {s.hitch_ratio:.1f}ms')
    for stall in s.stalls:
        hi = t.ts(stall.at)
        lo = hi - stall.gap * 1e6
        ui = [b.dur / 1e6 for b in t.begin_frames() if lo - beat_ns <= b.ts < hi]
        ra = [d.dur / 1e6 for d in t.draws() if lo - beat_ns <= d.ts < hi]
        notes = [f'{o.name[:60]} {o.dur/1e6:.1f}ms' for o in t.main_work(lo, hi)]
        print(f'           停 {stall.gap:.0f}ms 到 {stall.at:.0f}ms：主 {max(ui, default=0):.1f}  '
              f'繪 {max(ra, default=0):.1f}  {"; ".join(notes)}')
