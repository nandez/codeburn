// Currency table and FX helpers ported from gnome/indicator.js
// (MIT, getagentseal/codeburn). Pure: the caller supplies file contents and
// performs the HTTP request.

export const CURRENCIES = [
  { code: 'USD', symbol: '$' },
  { code: 'EUR', symbol: '€' },
  { code: 'GBP', symbol: '£' },
  { code: 'CAD', symbol: 'C$' },
  { code: 'AUD', symbol: 'A$' },
  { code: 'JPY', symbol: '¥' },
  { code: 'INR', symbol: '₹' },
  { code: 'BRL', symbol: 'R$' },
  { code: 'CHF', symbol: 'CHF ' },
  { code: 'SEK', symbol: 'kr ' },
  { code: 'SGD', symbol: 'S$' },
  { code: 'HKD', symbol: 'HK$' },
  { code: 'KRW', symbol: '₩' },
  { code: 'MXN', symbol: 'MX$' },
  { code: 'ZAR', symbol: 'R ' },
  { code: 'DKK', symbol: 'kr ' },
  { code: 'RON', symbol: 'lei ' },
  { code: 'CNY', symbol: '¥' },
];

const USD = CURRENCIES[0];
const CODE_RE = /^[A-Z]{3}$/;

export function findCurrency(code) {
  if (!code) return USD;
  for (const c of CURRENCIES) {
    if (c.code === code) return c;
  }
  return { code: code, symbol: `${code} ` };
}

// Null for USD (no conversion needed) and for anything that is not a plain
// three-letter code — the value is interpolated into a URL.
export function fxUrl(code) {
  if (!CODE_RE.test(String(code))) return null;
  if (code === 'USD') return null;
  return `https://api.frankfurter.app/latest?from=USD&to=${code}`;
}

export function parseFxResponse(text, code) {
  let json;
  try {
    json = JSON.parse(text);
  } catch (e) {
    return null;
  }
  const rate = json && json.rates ? json.rates[code] : undefined;
  return (typeof rate === 'number' && rate > 0) ? rate : null;
}
