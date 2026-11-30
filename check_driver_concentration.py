import numpy as np

rng = np.random.default_rng(42)
drivers, assigned, cancelled = 300, 4095, 1264
p = cancelled / assigned

shares = []
for _ in range(2000):
    n = rng.multinomial(assigned, [1 / drivers] * drivers)   # requests per driver
    c = np.sort(rng.binomial(n, p))[::-1]                    # cancellations per driver
    shares.append(100 * c[:30].sum() / c.sum())              # share of the top 30 drivers

print('mean top-decile share %:', round(float(np.mean(shares)), 1))
print('5th-95th percentile:', np.percentile(shares, [5, 95]).round(1))