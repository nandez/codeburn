// Ported from gnome/indicator.js _renderForecastView / _renderPulseView /
// _renderStatsView (MIT, getagentseal/codeburn). Pure arithmetic only — the
// clock arrives as a parameter so these stay testable under the repo's env
// isolation, which the GNOME original could not be.

function num(v) {
  const n = Number(v);
  return Number.isFinite(n) ? n : 0;
}

function trailing(daily, n) {
  return Array.isArray(daily) ? daily.slice(-n) : [];
}

function peakOf(days) {
  let best = null;
  for (const d of days) {
    if (best === null || num(d.cost) > num(best.cost)) best = d;
  }
  return best;
}

export function forecast(daily, now) {
  const days = Array.isArray(daily) ? daily : [];
  if (days.length < 3) {
    return {
      ready: false,
      sevenDayAvg: 0, yesterday: 0, dayOverDayPercent: 0,
      monthProjection: 0, dayOfMonth: 0, daysInMonth: 0,
    };
  }

  const last7 = trailing(days, 7);
  const sevenDayAvg = last7.reduce((s, d) => s + num(d.cost), 0) / last7.length;

  const yesterday = num(days[days.length - 2] && days[days.length - 2].cost);
  const today = num(days[days.length - 1] && days[days.length - 1].cost);
  const dayOverDayPercent = yesterday > 0 ? ((today - yesterday) / yesterday) * 100 : 0;

  const dayOfMonth = now.getUTCDate();
  // Day 0 of the following month is the last day of this one.
  const daysInMonth = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth() + 1, 0)).getUTCDate();

  return {
    ready: true,
    sevenDayAvg,
    yesterday,
    dayOverDayPercent,
    monthProjection: sevenDayAvg * daysInMonth,
    dayOfMonth,
    daysInMonth,
  };
}

export function pulse(payload, daily) {
  const p = payload || {};
  const last7 = trailing(daily, 7);
  const peak = peakOf(last7);

  return {
    cost: num(p.cost),
    calls: num(p.calls),
    cacheHitPercent: num(p.cacheHitPercent),
    hasHistory: last7.length > 0,
    weekCost: last7.reduce((s, d) => s + num(d.cost), 0),
    weekCalls: last7.reduce((s, d) => s + num(d.calls), 0),
    peakDate: peak ? peak.date : null,
    peakCost: peak ? num(peak.cost) : 0,
  };
}

export function stats(payload, daily) {
  const p = payload || {};
  const days = Array.isArray(daily) ? daily : [];
  const models = Array.isArray(p.models) ? p.models : [];

  let streak = 0;
  for (let i = days.length - 1; i >= 0; i--) {
    if (num(days[i].cost) > 0) streak++;
    else break;
  }

  const peak = peakOf(days);

  return {
    favoriteModel: models.length > 0 ? models[0].name : '-',
    activeDays: days.filter(d => num(d.cost) > 0).length,
    streak,
    peakDate: peak ? peak.date : null,
    peakCost: peak ? num(peak.cost) : 0,
  };
}
