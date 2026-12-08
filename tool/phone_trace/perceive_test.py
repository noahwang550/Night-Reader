"""perceive.py 的判斷：用合成的出幀時刻測，不用手機。

    python tool/phone_trace/perceive_test.py
"""
import unittest

from perceive import Frame, Touch, beat_of, responses, segments

BEAT = 1000 / 120


def frames(gaps, start=0.0):
    """從 start 起，照每個間隔出一幀。"""
    out = [Frame(start)]
    for gap in gaps:
        out.append(Frame(out[-1].at + gap))
    return out


class PerceiveTest(unittest.TestCase):
    def test_steady_animation_is_smooth(self):
        [seg] = segments(frames([BEAT] * 60))
        self.assertEqual(seg.verdict, '順')
        self.assertEqual(seg.hitch_ms, 0)

    def test_short_hitch_is_not_visible(self):
        # 停 25ms（漏兩拍）：比前三幀慢兩倍以上，但不到電影兩格。
        [seg] = segments(frames([BEAT] * 30 + [25] + [BEAT] * 30))
        self.assertEqual(seg.stalls, [])
        self.assertAlmostEqual(seg.hitch_ms, 25 - BEAT)

    def test_long_stall_is_visible(self):
        [seg] = segments(frames([BEAT] * 30 + [90] + [BEAT] * 30))
        self.assertEqual(seg.verdict, '看得出卡')
        [seg] = segments(frames([BEAT] * 30 + [130] + [BEAT] * 30))
        self.assertEqual(seg.verdict, '嚴重卡')

    def test_steady_slow_rhythm_is_not_a_stall(self):
        # 從順變成 90ms 一幀，剛變慢那兩下看得出；一開始就是 90ms 一幀，節奏穩定，
        # 不算突然停住，但每秒卡頓很高。
        [seg] = segments(frames([BEAT] * 3 + [90] * 20))
        self.assertTrue(seg.stalls)
        self.assertEqual(seg.verdict, '看得出卡')
        [seg] = segments(frames([90] * 20), beat=BEAT)
        self.assertEqual(seg.stalls, [])
        self.assertEqual(seg.verdict, '每秒卡頓偏高')

    def test_many_small_hitches_raise_ratio(self):
        # 每 5 幀晚一拍：沒有一次看得出，但每秒卡頓超過 25。
        [seg] = segments(frames(([BEAT] * 4 + [2 * BEAT]) * 30))
        self.assertEqual(seg.stalls, [])
        self.assertEqual(seg.verdict, '每秒卡頓偏高')

    def test_idle_gap_splits_segments(self):
        a = frames([BEAT] * 20)
        b = frames([BEAT] * 20, start=a[-1].at + 600)
        self.assertEqual(len(segments(a + b)), 2)

    def test_quiet_main_thread_gap_is_not_a_stall(self):
        a = frames([BEAT] * 20)
        b = frames([BEAT] * 20, start=a[-1].at + 200)
        b[0].idle_before = True
        segs = segments(a + b)
        self.assertEqual(len(segs), 2)
        self.assertTrue(all(s.verdict == '順' for s in segs))

    def test_touch_down_starts_new_segment(self):
        a = frames([BEAT] * 20)
        b = frames([BEAT] * 20, start=a[-1].at + 150)
        segs = segments(a + b, [Touch(a[-1].at + 10, 'DOWN')])
        self.assertEqual(len(segs), 2)
        self.assertEqual(segs[1].stalls, [])

    def test_response(self):
        fs = frames([BEAT] * 5, start=1000)
        [r] = responses(fs, [Touch(880, 'UP')])
        self.assertAlmostEqual(r.ms, 120)
        self.assertTrue(r.slow)
        self.assertEqual(responses(fs, [Touch(-500, 'UP')]), [])

    def test_beat_from_frames(self):
        self.assertAlmostEqual(beat_of(frames([1000 / 90] * 40 + [40, 60])), 1000 / 90)


if __name__ == '__main__':
    unittest.main()
