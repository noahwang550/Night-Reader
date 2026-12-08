"""判斷一段手機上的畫面，眼睛看不看得出卡（業界標準，不是每幀超過 8.3ms 就算）。

輸入是畫面真的換上螢幕的時刻（`Frame.at`，毫秒），不是 App 算完一幀的時刻；
畫面沒在動時 App 不出幀，所以兩幀之間隔很久不一定是卡：

- **一段動畫**：連續出幀的一段。兩幀之間隔超過 [IDLE_MS]，或間隔裡主執行緒
  幾乎沒在跑（`Frame.idle_before`，沒人要求畫新的一幀），就切成下一段
  （Chrome 的流暢度只算有動畫在等的幀，畫面靜止不算）。手指按下也切段。
- **看得出卡**（PerfDog）：一幀的間隔比前三幀的平均長兩倍以上，而且超過
  [JANK_MS]（電影兩格）；超過 [BIG_JANK_MS]（電影三格）算嚴重。太短的停頓
  眼睛察覺不到，只有和剛才的節奏比突然停住才看得出。
- **每秒卡頓**（Apple 的卡頓比例）：一段裡每一幀比一拍晚了多少加總，除以
  這段的秒數。10 以內算好，25 以內要留意，超過算差（Apple 現行文件）。
- **點下去的反應**：手指放開到下一幀換上螢幕，超過 [RESPONSE_MS] 就覺得慢
  （人機互動研究的共識）。

出處與取捨見 `docs/agents/phone.md`「看不看得出卡」。
"""
from dataclasses import dataclass, field
from statistics import median

JANK_MS = 2000 / 24
BIG_JANK_MS = 3000 / 24
IDLE_MS = 400
RESPONSE_MS = 100
HITCH_GOOD = 10
HITCH_WARN = 25


@dataclass
class Frame:
    at: float
    """換上螢幕的時刻（毫秒）。"""
    idle_before: bool = False
    """和上一幀之間主執行緒幾乎沒在跑：畫面本來就靜止，不是卡住。"""


@dataclass
class Touch:
    at: float
    kind: str
    """`DOWN`、`UP`。"""


@dataclass
class Stall:
    at: float
    gap: float
    big: bool


@dataclass
class Segment:
    start: float
    end: float
    frames: int
    hitch_ms: float
    stalls: list = field(default_factory=list)
    worst_gap: float = 0.0

    @property
    def seconds(self):
        return max(self.end - self.start, 1) / 1000

    @property
    def hitch_ratio(self):
        """每秒卡頓（ms/s）。"""
        return self.hitch_ms / self.seconds

    @property
    def verdict(self):
        if any(s.big for s in self.stalls):
            return '嚴重卡'
        if self.stalls:
            return '看得出卡'
        if self.hitch_ratio > HITCH_WARN:
            return '每秒卡頓偏高'
        if self.hitch_ratio > HITCH_GOOD:
            return '留意'
        return '順'


@dataclass
class Response:
    at: float
    ms: float

    @property
    def slow(self):
        return self.ms > RESPONSE_MS


def beat_of(frames):
    """一拍多長：相鄰兩幀最常見的間隔（取較短的那幾個的中位數）。"""
    gaps = sorted(b.at - a.at for a, b in zip(frames, frames[1:]) if b.at > a.at)
    if not gaps:
        return 1000 / 120
    return median(gaps[: max(1, len(gaps) // 5)])


def segments(frames, touches=(), beat=None):
    beat = beat or beat_of(frames)
    downs = sorted(t.at for t in touches if t.kind == 'DOWN')
    out = []
    current = None
    previous = None
    recent = []
    for frame in frames:
        gap = frame.at - previous.at if previous else None
        pressed = previous is not None and any(previous.at <= d < frame.at for d in downs)
        if gap is None or gap > IDLE_MS or frame.idle_before or pressed:
            current = Segment(start=frame.at, end=frame.at, frames=1, hitch_ms=0)
            out.append(current)
            recent = []
        else:
            current.end = frame.at
            current.frames += 1
            if gap > beat * 1.5:
                current.hitch_ms += gap - beat
            current.worst_gap = max(current.worst_gap, gap)
            # 前三幀是剛才的節奏；一段剛開始、還不到三幀時沒有節奏可比。
            if len(recent) == 3 and gap > 2 * sum(recent) / 3 and gap > JANK_MS:
                current.stalls.append(Stall(at=frame.at, gap=gap, big=gap > BIG_JANK_MS))
            recent = ([gap] + recent)[:3]
        previous = frame
    return [s for s in out if s.frames >= 3]


def responses(frames, touches):
    """手指放開到下一幀換上螢幕多久；一秒內都沒有新的一幀是點了沒反應，不列。"""
    out = []
    for touch in touches:
        if touch.kind != 'UP':
            continue
        nxt = next((f.at for f in frames if f.at > touch.at), None)
        if nxt is not None and nxt - touch.at <= 1000:
            out.append(Response(at=touch.at, ms=nxt - touch.at))
    return out
