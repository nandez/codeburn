// Ported from gnome/indicator.js _updateBudget (MIT, getagentseal/codeburn).
// Pure arithmetic only — the settings arrive as parameters so this stays
// testable without a KConfig instance.

function num(v) {
  const n = Number(v);
  return Number.isFinite(n) ? n : 0;
}

// The threshold is stored in USD, matching the payload's own units. Both sides
// are multiplied by the same rate, so the conversion cancels out of the
// comparison and exists only so the message reads in the displayed currency —
// switching currency can never flip an alert on or off.
export function budgetStatus(enabled, threshold, cost, rate) {
  const t = num(threshold);
  const c = num(cost);
  const r = num(rate) || 1;

  if (!enabled || t <= 0)
    return { exceeded: false, cost: c * r, threshold: t * r };

  return { exceeded: c >= t, cost: c * r, threshold: t * r };
}
