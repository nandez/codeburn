// The lists the popup's selectors render. Kept here rather than inline in the
// QML so vitest can pin them — in particular that every provider id is one the
// CLI actually accepts. No QML, no environment reads.

// Mirrors PROVIDERS in gnome/indicator.js:32-47. The CLI knows many more, but
// these are the ones with a panel presence in the GNOME original.
export const PROVIDERS = [
  { id: 'all',       label: 'All providers' },
  { id: 'claude',    label: 'Claude'    },
  { id: 'codex',     label: 'Codex'     },
  { id: 'cursor',    label: 'Cursor'    },
  { id: 'copilot',   label: 'Copilot'   },
  { id: 'devin',     label: 'Devin'     },
  { id: 'opencode',  label: 'OpenCode'  },
  { id: 'pi',        label: 'Pi'        },
  { id: 'droid',     label: 'Droid'     },
  { id: 'gemini',    label: 'Gemini'    },
  { id: 'kilo-code', label: 'Kilo Code' },
  { id: 'kiro',      label: 'Kiro'      },
  { id: 'kimi',      label: 'Kimi'      },
  { id: 'roo-code',  label: 'Roo Code'  },
];

export const PERIODS = [
  { id: 'today',  label: 'Today'    },
  { id: 'week',   label: '7 Days'   },
  { id: '30days', label: '30 Days'  },
  { id: 'month',  label: 'Month'    },
  { id: 'all',    label: '6 Months' },
];

const BASE_INSIGHTS = [
  { id: 'activity', label: 'Activity', icon: 'view-list-details' },
  { id: 'trend',    label: 'Trend',    icon: 'office-chart-line' },
  { id: 'forecast', label: 'Forecast', icon: 'view-calendar-upcoming-days' },
  { id: 'pulse',    label: 'Pulse',    icon: 'office-chart-area' },
  { id: 'stats',    label: 'Stats',    icon: 'office-chart-pie' },
];

const FINDINGS_INSIGHT = { id: 'findings', label: 'Findings', icon: 'games-hint' };

// Returns a fresh array each call so a caller cannot mutate the module's state.
// Findings is opt-in: without the setting the CLI runs with --no-optimize and
// the view would only ever show zeros.
export function insights(showFindings) {
  const list = BASE_INSIGHTS.slice();
  if (showFindings)
    list.push(FINDINGS_INSIGHT);
  return list;
}
