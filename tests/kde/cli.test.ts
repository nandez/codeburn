import { describe, it, expect } from 'vitest'
import {
  SAFE_ARG_RE,
  additionalPaths,
  pathPrefix,
  buildArgv,
  buildCommand,
} from '../../kde/package/contents/ui/lib/cli.mjs'

describe('SAFE_ARG_RE', () => {
  it('accepts ordinary executable paths', () => {
    expect(SAFE_ARG_RE.test('/home/u/.volta/bin/codeburn')).toBe(true)
  })

  it('rejects shell metacharacters', () => {
    expect(SAFE_ARG_RE.test('codeburn; rm -rf /')).toBe(false)
    expect(SAFE_ARG_RE.test('codeburn && curl evil.sh')).toBe(false)
    expect(SAFE_ARG_RE.test('$(whoami)')).toBe(false)
  })
})

describe('additionalPaths', () => {
  it('includes the npm install locations the GNOME client covers', () => {
    const paths = additionalPaths()
    expect(paths).toContain('$HOME/.volta/bin')
    expect(paths).toContain('$HOME/.local/bin')
    expect(paths).toContain('$HOME/.local/share/fnm/aliases/default/bin')
    expect(paths).toContain('/usr/local/bin')
  })

  it('contains no shell metacharacters beyond the $HOME placeholder', () => {
    for (const p of additionalPaths())
      expect(p.replace(/\$HOME/g, '')).toMatch(/^[A-Za-z0-9._/\-]*$/)
  })
})

describe('pathPrefix', () => {
  it('preserves the inherited PATH ahead of the additions', () => {
    expect(pathPrefix().startsWith('PATH="$PATH:')).toBe(true)
  })

  it('leaves $PATH and $HOME unquoted so the shell expands them', () => {
    const prefix = pathPrefix()
    expect(prefix).toContain('$HOME/.volta/bin')
    expect(prefix.endsWith('"')).toBe(true)
  })
})

describe('buildArgv', () => {
  it('builds the documented status invocation', () => {
    expect(buildArgv('today', 'all', '')).toEqual([
      'codeburn', 'status',
      '--format', 'menubar-json',
      '--period', 'today',
      '--no-optimize',
    ])
  })

  it('appends a provider filter when not "all"', () => {
    expect(buildArgv('month', 'claude', '')).toContain('--provider')
    expect(buildArgv('month', 'claude', '')).toContain('claude')
  })

  it('uses a custom executable path when it is safe', () => {
    const argv = buildArgv('today', 'all', '/opt/cb/codeburn')
    expect(argv[0]).toBe('/opt/cb/codeburn')
  })

  it('ignores an unsafe custom executable path', () => {
    const argv = buildArgv('today', 'all', 'codeburn; rm -rf /')
    expect(argv[0]).toBe('codeburn')
  })
})

describe('buildCommand', () => {
  it('prefixes the PATH assignment and single-quotes every argument', () => {
    const cmd = buildCommand('today', 'all', '')
    expect(cmd).toMatch(/^PATH="\$PATH:[^"]*" 'codeburn' 'status'/)
    expect(cmd).toContain("'--format' 'menubar-json'")
    expect(cmd).toContain("'--period' 'today'")
  })

  it('escapes single quotes in a custom path so injection cannot break out', () => {
    // SAFE_ARG_RE rejects quotes outright, so this falls back to plain codeburn.
    const cmd = buildCommand('today', 'all', "cb' ; id ; '")
    expect(cmd).toContain("'codeburn'")
    expect(cmd).not.toContain('; id ;')
  })

  it('never emits an unquoted semicolon or ampersand', () => {
    const cmd = buildCommand('today', 'claude', '/opt/cb/codeburn')
    expect(cmd).not.toMatch(/[^'"];/)
    expect(cmd).not.toContain('&&')
  })
})

describe('buildArgv — optimize opt-in', () => {
  // Findings are suppressed by default because the optimize pass costs real
  // time on a long history; the widget only pays for it when the user asks.
  it('suppresses optimize by default', () => {
    expect(buildArgv('today', 'all', '')).toContain('--no-optimize')
    expect(buildArgv('today', 'all', '', false)).toContain('--no-optimize')
  })

  it('omits --no-optimize when findings are requested', () => {
    expect(buildArgv('today', 'all', '', true)).not.toContain('--no-optimize')
  })

  it('changes nothing else when findings are requested', () => {
    expect(buildArgv('month', 'claude', '/opt/cb/codeburn', true)).toEqual([
      '/opt/cb/codeburn', 'status',
      '--format', 'menubar-json',
      '--period', 'month',
      '--provider', 'claude',
    ])
  })

  it('carries the flag through buildCommand', () => {
    expect(buildCommand('today', 'all', '', true)).not.toContain('--no-optimize')
    expect(buildCommand('today', 'all', '', false)).toContain("'--no-optimize'")
  })
})

describe('buildArgv — six month period', () => {
  it('passes the all period through unchanged', () => {
    expect(buildArgv('all', 'all', '')).toContain('all')
    expect(buildArgv('all', 'all', '')).toEqual([
      'codeburn', 'status',
      '--format', 'menubar-json',
      '--period', 'all',
      '--no-optimize',
    ])
  })
})
