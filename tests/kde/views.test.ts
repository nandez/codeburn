import { describe, it, expect } from 'vitest'
import { PROVIDERS, PERIODS, insights } from '../../kde/package/contents/ui/lib/views.mjs'
import { allProviderNames } from '../../src/providers/index.js'

describe('insights', () => {
  it('yields five views when findings are disabled', () => {
    const ids = insights(false).map(i => i.id)
    expect(ids).toEqual(['activity', 'trend', 'forecast', 'pulse', 'stats'])
  })

  it('appends Findings last when enabled', () => {
    const ids = insights(true).map(i => i.id)
    expect(ids).toHaveLength(6)
    expect(ids[ids.length - 1]).toBe('findings')
  })

  it('treats a missing argument as disabled', () => {
    expect(insights().map(i => i.id)).not.toContain('findings')
  })

  it('gives every view a label and an icon', () => {
    for (const view of insights(true)) {
      expect(view.label.length).toBeGreaterThan(0)
      expect(view.icon.length).toBeGreaterThan(0)
    }
  })

  it('returns a fresh array so a caller cannot mutate the next call', () => {
    insights(true).push({ id: 'bogus', label: 'Bogus', icon: 'x' })
    expect(insights(true).map(i => i.id)).not.toContain('bogus')
  })
})

describe('PROVIDERS', () => {
  it('leads with the all-providers entry', () => {
    expect(PROVIDERS[0].id).toBe('all')
  })

  // The widget must never offer a provider the CLI would reject, which would
  // surface as an opaque non-zero exit and a "!" in the panel.
  it('offers only providers the CLI accepts', () => {
    const known = allProviderNames()
    for (const p of PROVIDERS) {
      if (p.id === 'all') continue
      expect(known).toContain(p.id)
    }
  })

  it('has no duplicate ids', () => {
    const ids = PROVIDERS.map(p => p.id)
    expect(new Set(ids).size).toBe(ids.length)
  })

  it('gives every provider a label', () => {
    for (const p of PROVIDERS) expect(p.label.length).toBeGreaterThan(0)
  })
})

describe('PERIODS', () => {
  it('covers the periods the popup offers', () => {
    expect(PERIODS.map(p => p.id)).toEqual(['today', 'week', '30days', 'month', 'all'])
  })

  it('gives every period a label', () => {
    for (const p of PERIODS) expect(p.label.length).toBeGreaterThan(0)
  })
})
