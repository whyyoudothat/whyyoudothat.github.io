import unittest
from core import *

FREE = Costs(0, 0)

class T(unittest.TestCase):
    def test_tweet_time(self):
        u, tid, ts = tweet_ref("https://x.com/Jack/status/1212092628029698048?s=20")
        self.assertEqual(u, "jack");
        self.assertTrue(1577750000 < ts < 1577850000)
        self.assertIsNone(tweet_ref("https://x.com/jack")); self.assertIsNone(tweet_ref(None))
    def test_curve(self):
        self.assertAlmostEqual(curve_reserve_usd(27.96 * 100, 100) / 100, 30, delta=.05)
    def test_roundtrip_loses(self):
        c = Costs(); q = buy(20, .001, 5000, c)
        self.assertTrue(17.5 < sell(q, .001, 5000, c) < 19)
    def test_no_fill_at_signal_price(self):
        b = Book(100, 20, latency=2, costs=FREE); self.assertTrue(b.signal("m", "M", 0))
        b.tick("m", 1, 1, 1e12); self.assertFalse(b.open)
        b.tick("m", 3, 2, 1e12); self.assertEqual(b.open["m"].entry, 2)
    def test_stop_gaps_through(self):
        b = Book(100, 20, costs=FREE); b.signal("m", "M", 0); b.tick("m", 3, 1, 1e12)
        b.tick("m", 10, .6, 1e12); b.tick("m", 13, .1, 1e12)
        self.assertAlmostEqual(b.closed[0]["pnl"], -18, places=5); self.assertAlmostEqual(b.cash, 82, places=5)
    def test_tp_then_trail(self):
        b = Book(100, 20, costs=FREE); b.signal("m", "M", 0)
        for t, p in [(3, 1), (6, 2), (9, 2), (12, 4), (15, 2), (18, 2)]: b.tick("m", t, p, 1e12)
        self.assertEqual(b.closed[0]["reason"], "trailing"); self.assertAlmostEqual(b.closed[0]["pnl"], 20, places=5)
    def test_dead_is_total_loss(self):
        b = Book(100, 20); b.signal("m", "M", 0); b.tick("m", 3, 1, 1e12); b.expire(1000)
        self.assertEqual(b.closed[0]["pnl"], -20); self.assertEqual(b.equity({}), 80)
    def test_limits_and_stale_order(self):
        b = Book(45, 20, max_open=8); self.assertTrue(b.signal("a", "", 0)); self.assertTrue(b.signal("b", "", 0))
        self.assertFalse(b.signal("c", "", 0)); b.tick("a", 100, 1, 1e9); self.assertFalse(b.open)
        b.expire(100); self.assertFalse(b.orders); self.assertEqual(b.cash, 45)

unittest.main()
