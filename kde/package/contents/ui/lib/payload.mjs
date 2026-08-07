// menubar-json carries no schema version, so nothing here may assume a field
// exists. Every accessor degrades to a safe default.

function num(v) {
  const n = Number(v);
  return Number.isFinite(n) ? n : 0;
}

function str(v, fallback) {
  return (typeof v === 'string' && v.length > 0) ? v : fallback;
}

function numOrNull(v) {
  const n = Number(v);
  return Number.isFinite(n) ? n : null;
}

function list(v) {
  return Array.isArray(v) ? v : [];
}

// The impact drives a colour, so an unrecognised value degrades to the least
// alarming one rather than reaching the view and rendering as no colour at all.
const IMPACTS = ['high', 'medium', 'low'];

export function normalize(raw) {
  const root = (raw && typeof raw === 'object') ? raw : {};
  const current = (root.current && typeof root.current === 'object') ? root.current : {};
  const currency = (root.currency && typeof root.currency === 'object') ? root.currency : {};
  const history = (root.history && typeof root.history === 'object') ? root.history : {};
  const optimize = (root.optimize && typeof root.optimize === 'object') ? root.optimize : {};

  return {
    ok: true,
    error: null,
    label: str(current.label, ''),
    cost: num(current.cost),
    calls: num(current.calls),
    sessions: num(current.sessions),
    savings: num(current.savingsUSD),
    cacheHitPercent: num(current.cacheHitPercent),
    oneShotRate: numOrNull(current.oneShotRate),
    findingCount: num(optimize.findingCount),
    findingSavings: num(optimize.savingsUSD),
    findings: list(optimize.topFindings)
      .filter(f => f && typeof f === 'object' && typeof f.title === 'string')
      .map(f => ({
        title: f.title,
        impact: IMPACTS.indexOf(f.impact) === -1 ? 'low' : f.impact,
        savings: num(f.savingsUSD),
      })),
    currencyCode: str(currency.code, 'USD'),
    currencySymbol: str(currency.symbol, '$'),
    currencyRate: num(currency.rate) || 1,
    activities: list(current.topActivities)
      .filter(a => a && typeof a === 'object' && typeof a.name === 'string')
      .map(a => ({
        name: a.name,
        cost: num(a.cost),
        turns: num(a.turns),
        oneShotRate: numOrNull(a.oneShotRate),
      })),
    models: list(current.topModels)
      .filter(m => m && typeof m === 'object' && typeof m.name === 'string')
      .map(m => ({ name: m.name, cost: num(m.cost), calls: num(m.calls) })),
    daily: list(history.daily)
      .filter(d => d && typeof d === 'object' && typeof d.date === 'string')
      .map(d => ({
        date: d.date,
        cost: num(d.cost),
        calls: num(d.calls),
        inputTokens: num(d.inputTokens),
        outputTokens: num(d.outputTokens),
      })),
  };
}

// Object.assign rather than object spread: QML's JS engine parses ES2015-era
// syntax but rejects `{ ...obj }` in an object literal with "Unexpected token
// `...'". normalize({}) returns a fresh object every call, so assigning the
// failure fields straight into it is safe.
export function parsePayload(stdout) {
  if (!stdout || !stdout.trim()) {
    return Object.assign(normalize({}), {
      ok: false,
      error: 'No output from CodeBurn CLI',
    });
  }
  let raw;
  try {
    raw = JSON.parse(stdout);
  } catch (e) {
    return Object.assign(normalize({}), {
      ok: false,
      error: `Invalid JSON from CLI: ${e.message}`,
    });
  }
  return normalize(raw);
}
