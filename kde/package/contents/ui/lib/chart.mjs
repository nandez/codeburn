// Ported from gnome/indicator.js _renderChart (MIT, getagentseal/codeburn).
// Returns 0–1 fractions rather than pixel heights so QML can bind the bar
// height to the chart's actual size instead of a hardcoded constant.

const WINDOW_DAYS = 19;

function num(v) {
  const n = Number(v);
  return Number.isFinite(n) ? n : 0;
}

export function chartColumns(daily, maxHeight) {
  const days = Array.isArray(daily) ? daily.slice(-WINDOW_DAYS) : [];
  const height = num(maxHeight) || 52;

  if (days.length === 0) {
    return { visible: false, totalIn: 0, totalOut: 0, columns: [] };
  }

  let maxTotal = 1;
  let totalIn = 0;
  let totalOut = 0;
  let hasAnyTokens = false;

  const totals = days.map(d => {
    const i = num(d.inputTokens);
    const o = num(d.outputTokens);
    totalIn += i;
    totalOut += o;
    const t = i + o;
    if (t > maxTotal) maxTotal = t;
    if (t > 0) hasAnyTokens = true;
    return t;
  });

  if (!hasAnyTokens) {
    return { visible: false, totalIn: 0, totalOut: 0, columns: [] };
  }

  // Mirrors the original's Math.max(2, ...) pixel floor, expressed as a
  // fraction so a day with any traffic at all stays visible.
  const floor = 2 / height;

  return {
    visible: true,
    totalIn,
    totalOut,
    columns: days.map((d, i) => ({
      date: d.date,
      cost: num(d.cost),
      inputTokens: num(d.inputTokens),
      outputTokens: num(d.outputTokens),
      fraction: Math.max(floor, totals[i] / maxTotal),
    })),
  };
}
