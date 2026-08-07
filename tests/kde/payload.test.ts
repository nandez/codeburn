import { describe, it, expect } from 'vitest'
import { readFileSync } from 'node:fs'
import { join } from 'node:path'
import { normalize, parsePayload } from '../../kde/package/contents/ui/lib/payload.mjs'

const fixture = readFileSync(
  join(__dirname, 'fixtures/menubar-today.json'),
  'utf8',
)

describe('parsePayload', () => {
  it('parses a real captured payload', () => {
    const result = parsePayload(fixture)
    expect(result.ok).toBe(true)
    expect(typeof result.cost).toBe('number')
    expect(result.currencySymbol.length).toBeGreaterThan(0)
    expect(Array.isArray(result.activities)).toBe(true)
    expect(Array.isArray(result.daily)).toBe(true)
  })

  it('reports invalid JSON without throwing', () => {
    const result = parsePayload('not json at all')
    expect(result.ok).toBe(false)
    expect(result.error).toContain('Invalid JSON')
  })

  it('reports empty output without throwing', () => {
    expect(parsePayload('').ok).toBe(false)
  })
})

describe('normalize', () => {
  it('survives a completely empty object', () => {
    const result = normalize({})
    expect(result.ok).toBe(true)
    expect(result.cost).toBe(0)
    expect(result.currencySymbol).toBe('$')
    expect(result.activities).toEqual([])
  })

  it('survives null sections', () => {
    const result = normalize({ current: null, currency: null, history: null })
    expect(result.ok).toBe(true)
    expect(result.daily).toEqual([])
  })

  it('coerces non-numeric costs to zero', () => {
    const result = normalize({ current: { cost: 'lots' } })
    expect(result.cost).toBe(0)
  })

  it('drops malformed activity entries rather than rendering undefined', () => {
    const result = normalize({
      current: { topActivities: [{ name: 'Coding', cost: 1.5, turns: 2 }, null, {}] },
    })
    expect(result.activities).toHaveLength(1)
    expect(result.activities[0].name).toBe('Coding')
  })
})

describe('normalize — extended fields', () => {
  it('carries savings, cache hit and one-shot rate', () => {
    const r = normalize({ current: { savingsUSD: 3.5, cacheHitPercent: 91.2, oneShotRate: 0.83 } })
    expect(r.savings).toBe(3.5)
    expect(r.cacheHitPercent).toBe(91.2)
    expect(r.oneShotRate).toBe(0.83)
  })

  it('defaults a missing one-shot rate to null rather than zero', () => {
    expect(normalize({}).oneShotRate).toBeNull()
  })

  it('carries per-activity one-shot rate, null when absent', () => {
    const r = normalize({
      current: { topActivities: [
        { name: 'Coding', cost: 1, turns: 2, oneShotRate: 0.5 },
        { name: 'Testing', cost: 1, turns: 2 },
      ] },
    })
    expect(r.activities[0].oneShotRate).toBe(0.5)
    expect(r.activities[1].oneShotRate).toBeNull()
  })

  it('carries optimize finding count and savings', () => {
    const r = normalize({ optimize: { findingCount: 4, savingsUSD: 12.5 } })
    expect(r.findingCount).toBe(4)
    expect(r.findingSavings).toBe(12.5)
  })

  it('carries the top findings list', () => {
    const r = normalize({ optimize: { topFindings: [
      { title: '3 MCP servers with low tool coverage', impact: 'high', savingsUSD: 0.67 },
      { title: '2 context-heavy sessions', impact: 'medium', savingsUSD: 0.3 },
    ] } })
    expect(r.findings).toHaveLength(2)
    expect(r.findings[0].title).toBe('3 MCP servers with low tool coverage')
    expect(r.findings[0].impact).toBe('high')
    expect(r.findings[0].savings).toBe(0.67)
  })

  it('drops malformed finding entries rather than rendering undefined', () => {
    const r = normalize({ optimize: { topFindings: [
      { title: 'Real finding', impact: 'low', savingsUSD: 1 },
      null,
      {},
      { impact: 'high' },
    ] } })
    expect(r.findings).toHaveLength(1)
    expect(r.findings[0].title).toBe('Real finding')
  })

  it('defaults an unknown impact to low rather than passing it through', () => {
    const r = normalize({ optimize: { topFindings: [
      { title: 'Odd', impact: 'catastrophic', savingsUSD: 1 },
    ] } })
    expect(r.findings[0].impact).toBe('low')
  })

  it('defaults findings to an empty list under --no-optimize', () => {
    expect(normalize({ optimize: { findingCount: 0, savingsUSD: 0, topFindings: [] } }).findings)
      .toEqual([])
    expect(normalize({}).findings).toEqual([])
  })

  it('carries the currency code the CLI applied', () => {
    expect(normalize({ currency: { code: 'EUR', symbol: '€', rate: 0.9 } }).currencyCode).toBe('EUR')
  })

  it('defaults the currency code to USD', () => {
    expect(normalize({}).currencyCode).toBe('USD')
  })

  it('carries calls and token counts on daily entries', () => {
    const r = normalize({ history: { daily: [
      { date: '2026-08-01', cost: 5, calls: 120, inputTokens: 900, outputTokens: 300 },
    ] } })
    expect(r.daily[0].calls).toBe(120)
    expect(r.daily[0].inputTokens).toBe(900)
    expect(r.daily[0].outputTokens).toBe(300)
  })

  it('still survives an empty object', () => {
    const r = normalize({})
    expect(r.findingCount).toBe(0)
    expect(r.daily).toEqual([])
  })
})
