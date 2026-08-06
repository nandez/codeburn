// Pure formatting helpers. No QML, no environment reads.

export function formatCost(value, symbol, rate = 1, exact = false) {
  const n = Number(value) || 0;
  const converted = n * (Number(rate) || 1);
  return `${symbol}${converted.toFixed(exact ? 4 : 2)}`;
}

export function formatTokensCompact(n) {
  const v = Number(n) || 0;
  if (v >= 1_000_000) return `${(v / 1_000_000).toFixed(1)}M`;
  if (v >= 1_000) return `${(v / 1_000).toFixed(1)}K`;
  return String(Math.round(v));
}

// The panel is narrow and real daily totals here run into four digits,
// so precision is traded away as the magnitude grows.
export function formatPanelCost(value, symbol) {
  const n = Number(value) || 0;
  if (n >= 1_000) return `${symbol}${(n / 1_000).toFixed(1)}K`;
  if (n >= 100) return `${symbol}${Math.round(n)}`;
  return `${symbol}${n.toFixed(2)}`;
}
