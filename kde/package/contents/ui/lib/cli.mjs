// Ported from gnome/dataClient.js (MIT, getagentseal/codeburn).
// Pure functions only — no QML, no subprocess, no environment reads.

export const SAFE_ARG_RE = /^[A-Za-z0-9 ._/\-]+$/;

// Literal '$HOME' rather than an expanded path: Plasma 6 has no environment
// data engine, so QML cannot read HOME or PATH. The executable engine runs its
// command through a shell, which expands both for us.
export function additionalPaths() {
  return [
    '/usr/local/bin',
    '$HOME/.local/bin',
    '$HOME/.npm-global/bin',
    '$HOME/.volta/bin',
    '$HOME/.bun/bin',
    '$HOME/.cargo/bin',
    '$HOME/.asdf/shims',
    '$HOME/.local/share/fnm/aliases/default/bin',
    '$HOME/.local/share/pnpm',
  ];
}

// Double-quoted so $PATH and $HOME expand. Every entry is a hardcoded literal —
// no user input reaches this string, so expansion is safe here.
export function pathPrefix() {
  return `PATH="$PATH:${additionalPaths().join(':')}"`;
}

// includeOptimize defaults to false: the optimize pass adds noticeable latency
// on a long history, and without it the CLI reports zero findings. The widget
// only pays for it when the user turns the findings section on.
export function buildArgv(period, provider, codeburnPath, includeOptimize) {
  const base = (codeburnPath && SAFE_ARG_RE.test(codeburnPath))
    ? codeburnPath.split(' ').filter(s => s.length > 0)
    : ['codeburn'];

  const argv = [
    ...base,
    'status',
    '--format', 'menubar-json',
    '--period', period,
  ];

  if (!includeOptimize)
    argv.push('--no-optimize');

  if (provider && provider !== 'all')
    argv.push('--provider', provider);

  return argv;
}

function shellQuote(s) {
  return `'${String(s).replace(/'/g, `'\\''`)}'`;
}

export function buildCommand(period, provider, codeburnPath, includeOptimize) {
  const argv = buildArgv(period, provider, codeburnPath, includeOptimize);
  return `${pathPrefix()} ${argv.map(shellQuote).join(' ')}`;
}
