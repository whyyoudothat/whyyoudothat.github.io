import unittest
from datetime import date, datetime, timedelta, timezone

import bot

CFG = {"symbol": "X", "startkapital": 1000.0, "monate": 10, "gebuehr_pro_order": 1.0,
       "spread_prozent": 0.1, "max_kursalter_tage": 5}


def make(end, price, start=date(2020, 1, 1), today=None, splits=()):
    dates = []
    d = start
    while d <= end:
        if d.weekday() < 5:
            dates.append(d)
        d += timedelta(days=1)
    values = [price(d) for d in dates]
    return bot.Prices(dates, values, values, list(splits), today or end, "EUR")


up = lambda d: 100 + (d - date(2020, 1, 1)).days * 0.1
down = lambda d: 500 - (d - date(2020, 1, 1)).days * 0.1


class Rule(unittest.TestCase):
    def test_running_month_is_ignored(self):
        p = make(date(2021, 6, 15), lambda d: 1.0 if (d.year, d.month) == (2021, 6) else up(d))
        self.assertEqual(bot.month_ends(p.dates, p.adj, p.today)[-1][0], (2021, 5))
        self.assertEqual(bot.step(None, p, CFG)[0]["orders"][0]["aktion"], "KAUF")

    def test_month_end_date_itself_is_not_complete(self):
        p = make(date(2021, 6, 30), up)
        self.assertEqual(bot.month_ends(p.dates, p.adj, p.today)[-1][0], (2021, 5))

    def test_average(self):
        ends = [((2020, m), float(m)) for m in range(1, 11)]
        self.assertEqual(bot.signals(ends, 10), {(2020, 10): (True, 10.0, 5.5)})


class Depot(unittest.TestCase):
    def test_buy_costs(self):
        p = make(date(2021, 6, 15), up)
        s, _ = bot.step(None, p, CFG)
        self.assertAlmostEqual(s["anteile"], 999 / (p.close[-1] * 1.0005))
        self.assertEqual(s["bargeld"], 0)

    def test_stays_in_cash_when_falling(self):
        s, _ = bot.step(None, make(date(2021, 6, 15), down), CFG)
        self.assertEqual((s["bargeld"], s["anteile"], s["orders"]), (1000.0, 0.0, []))

    def test_same_month_runs_only_once(self):
        s, _ = bot.step(None, make(date(2021, 6, 15), up), CFG)
        again, _ = bot.step(s, make(date(2021, 6, 15), up), CFG)
        self.assertEqual(again, s)
        later, _ = bot.step(s, make(date(2021, 6, 22), up), CFG)
        self.assertEqual(len(later["orders"]), 1)

    def test_sells_after_crash(self):
        s, _ = bot.step(None, make(date(2021, 6, 15), up), CFG)
        crash = make(date(2021, 7, 2), lambda d: up(d) if d < date(2021, 6, 20) else 50.0)
        s, _ = bot.step(s, crash, CFG)
        self.assertEqual([o["aktion"] for o in s["orders"]], ["KAUF", "VERKAUF"])
        self.assertEqual(s["anteile"], 0)
        self.assertLess(s["bargeld"], 1000)

    def test_split_keeps_value(self):
        s, _ = bot.step(None, make(date(2021, 6, 15), up), CFG)
        day = date(2021, 6, 16)
        p = make(day, up, splits=[(day, 2.0)])
        p = p._replace(close=[c / 2 for c in p.close], adj=[c / 2 for c in p.adj])
        after, _ = bot.step(s, p, CFG)
        self.assertAlmostEqual(bot.worth(after), bot.worth(s), delta=1)
        twice, _ = bot.step(after, p, CFG)
        self.assertEqual(twice["anteile"], after["anteile"])

    def test_refuses_bad_input(self):
        old = make(date(2021, 6, 15), up, today=date(2021, 6, 25))
        short = make(date(2020, 5, 15), up)
        no_trade_yet = make(date(2021, 4, 30), up, today=date(2021, 5, 2))
        for p in (old, short, no_trade_yet):
            with self.assertRaises(bot.BotError):
                bot.step(None, p, CFG)
        s, _ = bot.step(None, make(date(2021, 6, 15), up), CFG)
        with self.assertRaises(bot.BotError):
            bot.step(s, make(date(2021, 6, 15), up), {**CFG, "symbol": "Y"})


class Backtest(unittest.TestCase):
    def test_no_lookahead(self):
        """Spätere Kurse dürfen frühere Depotwerte nicht verändern."""
        wave = lambda d: up(d) + 30 * ((d.month % 7) - 3)
        cut = date(2022, 6, 1)
        long = make(date(2023, 6, 15), lambda d: wave(d) if d <= cut else 5.0)
        short = make(cut, wave)
        curves = []
        original = bot.measure
        bot.measure = lambda curve, *a: curves.append(curve) or original(curve, *a)
        try:
            bot.backtest(short, CFG, 10)
            bot.backtest(long, CFG, 10)
        finally:
            bot.measure = original
        self.assertEqual(curves[2][:len(curves[0])], curves[0])

    def test_crash_is_only_sold_next_month(self):
        p = make(date(2021, 12, 31), lambda d: up(d) if d < date(2021, 6, 10) else 50.0)
        r = bot.backtest(p, CFG, 10)
        self.assertEqual(r["orders"], 2)
        self.assertLess(r["bot"]["max_verlust"], -0.6)


class Yahoo(unittest.TestCase):
    def test_empty_prices_are_skipped(self):
        ts = [int(datetime(2026, 12, d, 8, tzinfo=timezone.utc).timestamp()) for d in (17, 18, 22)]
        payload = {"chart": {"result": [{"meta": {"gmtoffset": 3600, "currency": "EUR"}, "timestamp": ts,
                   "indicators": {"quote": [{"close": [1.0, None, 3.0]}],
                                  "adjclose": [{"adjclose": [1.0, None, 3.0]}]}}]}}
        p = bot.parse_yahoo(payload, datetime(2026, 12, 22, 9, tzinfo=timezone.utc))
        self.assertEqual(p.dates, [date(2026, 12, 17), date(2026, 12, 22)])

    def test_error_answer(self):
        with self.assertRaises(bot.BotError):
            bot.parse_yahoo({"chart": {"result": None, "error": "x"}}, datetime.now(timezone.utc))


if __name__ == "__main__":
    unittest.main()
