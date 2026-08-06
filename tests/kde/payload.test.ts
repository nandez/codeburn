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
