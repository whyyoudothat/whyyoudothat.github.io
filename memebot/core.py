"""Rechenkern der Papier-Simulation. Kein Netzwerk, keine Wallet, keine Order-Funktion.

Simuliert wird ein KAEUFER fremder Coins (nicht das Erstellen/Abverkaufen eigener Coins).
"""
import math
import re
from dataclasses import dataclass, field

TWEET_RE = re.compile(r"(?:twitter|x)\.com/([^/?#]+)/status/(\d{15,20})", re.I)
PUMP_K = 30 * 1.073  # virtuelle Reserven der pump.fun-Kurve (30 SOL * 1,073 Mrd. Token), in Mrd.


def tweet_ref(url):
    """(nutzer, tweet_id, unix_sekunden) aus einem Tweet-Link; die Zeit steckt in der Tweet-ID."""
    m = TWEET_RE.search(url or "")
    if not m:
        return None
    tid = int(m.group(2))
    return m.group(1).lower(), tid, ((tid >> 22) + 1288834974657) / 1000


def curve_reserve_usd(mcap_usd, sol_usd):
    """Virtuelle SOL-Seite der Bonding-Kurve in USD, aus der Marktkapitalisierung."""
    return math.sqrt(max(mcap_usd, 0) / sol_usd * PUMP_K) * sol_usd


@dataclass(frozen=True)
class Costs:
    fee: float = 0.0225        # je Seite: ca. 1,25 % Pool + 1 % Handelsplattform
    network_usd: float = 0.30  # je Transaktion: Priority Fee / Tip


def buy(usd, price, reserve_usd, c):
    """Tokenmenge fuer `usd` inkl. Gebuehren und eigenem Preiseinfluss (x*y=k)."""
    net = (usd - c.network_usd) * (1 - c.fee)
    if net <= 0 or price <= 0 or reserve_usd <= 0:
        return 0.0
    return net / (price * (1 + net / reserve_usd))


def sell(tokens, price, reserve_usd, c):
    """USD-Erloes nach Gebuehren und Preiseinfluss. Nie negativ."""
    v = tokens * price
    if v <= 0 or reserve_usd <= 0:
        return 0.0
    return max(0.0, v / (1 + v / reserve_usd) * (1 - c.fee) - c.network_usd)


@dataclass(frozen=True)
class Exit:
    stop: float = -0.35       # Verlustgrenze
    tp1: float = 1.0          # bei +100 % ...
    tp1_frac: float = 0.5     # ... die Haelfte verkaufen
    trail: float = 0.35       # Rest: 35 % unter Hoechststand raus
    trail_from: float = 0.5   # Trailing erst ab +50 % aktiv
    max_age: float = 3600     # spaetestens nach 60 Minuten raus
    dead_after: float = 600   # so lange keine Kursdaten => wertlos


@dataclass
class Position:
    mint: str
    symbol: str
    opened: float
    cost: float
    entry: float
    tokens: float
    peak: float
    seen: float
    proceeds: float = 0.0
    took_tp: bool = False
    pending: tuple = None     # (grund, anteil, signalzeit) - Ausfuehrung erst zum naechsten Kurs


@dataclass
class Book:
    """Papier-Depot. Signal und Ausfuehrung sind getrennt: gefuellt wird erst mit einem
    Kurs, der mindestens `latency` Sekunden NACH dem Signal beobachtet wurde."""
    cash: float
    stake: float
    max_open: int = 8
    latency: float = 2.0
    stale: float = 60.0       # Order verfaellt ohne Kurs nach so vielen Sekunden
    costs: Costs = field(default_factory=Costs)
    exit: Exit = field(default_factory=Exit)
    orders: dict = field(default_factory=dict)
    open: dict = field(default_factory=dict)
    closed: list = field(default_factory=list)

    def signal(self, mint, symbol, t):
        if mint in self.orders or mint in self.open or any(x["mint"] == mint for x in self.closed):
            return False
        if len(self.orders) + len(self.open) >= self.max_open:
            return False
        if self.cash < self.stake * (len(self.orders) + 1):
            return False
        self.orders[mint] = (symbol, t)
        return True

    def tick(self, mint, t, price, reserve_usd):
        if mint in self.orders:
            symbol, t0 = self.orders[mint]
            if t - t0 < self.latency:
                return
            del self.orders[mint]
            if t - t0 > self.stale:       # Kurs kam zu spaet: Order verfaellt
                return
            q = buy(self.stake, price, reserve_usd, self.costs)
            if q > 0:
                self.cash -= self.stake
                self.open[mint] = Position(mint, symbol, t, self.stake, price, q, price, t)
            return
        p = self.open.get(mint)
        if not p:
            return
        p.seen = t
        if p.pending and t - p.pending[2] >= self.latency:
            reason, frac, _ = p.pending
            p.pending = None
            q = p.tokens * frac
            got = sell(q, price, reserve_usd, self.costs)
            p.tokens -= q
            p.proceeds += got
            self.cash += got
            if frac >= 1:
                return self._close(p, t, reason, price)
            p.took_tp = True
        p.peak = max(p.peak, price)
        if p.pending:
            return
        e, gain = self.exit, price / p.entry - 1
        if gain <= e.stop:
            p.pending = ("stop", 1.0, t)
        elif p.peak / p.entry - 1 >= e.trail_from and price <= p.peak * (1 - e.trail):
            p.pending = ("trailing", 1.0, t)
        elif t - p.opened >= e.max_age:
            p.pending = ("zeit", 1.0, t)
        elif not p.took_tp and gain >= e.tp1:
            p.pending = ("tp1", e.tp1_frac, t)

    def expire(self, t):
        for m, (_, t0) in list(self.orders.items()):
            if t - t0 > self.stale:
                del self.orders[m]
        for p in list(self.open.values()):
            if t - p.seen > self.exit.dead_after:
                self._close(p, t, "tot", 0.0)

    def _close(self, p, t, reason, price):
        del self.open[p.mint]
        self.closed.append(dict(mint=p.mint, symbol=p.symbol, opened=p.opened, closed=t, cost=p.cost,
                                proceeds=p.proceeds, pnl=p.proceeds - p.cost, reason=reason,
                                entry=p.entry, exit=price, peak=p.peak))

    def equity(self, quotes):
        """Depotwert, falls alles sofort verkauft wuerde (nach Kosten)."""
        v = self.cash
        for p in self.open.values():
            price, res = quotes.get(p.mint, (0, 0))
            v += sell(p.tokens, price, res, self.costs)
        return v
