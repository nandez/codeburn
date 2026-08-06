import { describe, it, expect } from 'vitest'
import { chartColumns } from '../../kde/package/contents/ui/lib/chart.mjs'

const day = (date: string, i: number, o: number, cost = 1) =>
  ({ date, inputTokens: i, outputTokens: o, cost, calls: 0 })

describe('chartColumns', () => {
  it('hides itself with no history', () => {
    expect(chartColumns([], 52).visible).toBe(false)
  })

  it('hides itself when every day has zero tokens', () => {
    expect(chartColumns([day('2026-08-01', 0, 0)], 52).visible).toBe(false)
  })

  it('keeps at most the last 19 days', () => {
    const many = Array.from({ length: 30 }, (_, i) => day(`2026-08-${i + 1}`, 10, 10))
    const r = chartColumns(many, 52)
    expect(r.columns).toHaveLength(19)
    expect(r.columns[18].date).toBe('2026-08-30')
  })

  it('scales the tallest column to a full fraction', () => {
    const r = chartColumns([day('a', 10, 10), day('b', 40, 60)], 52)
    expect(r.columns[1].fraction).toBe(1)
    expect(r.columns[0].fraction).toBeCloseTo(0.2, 5)
  })

  it('gives a non-zero day a visible floor', () => {
    const r = chartColumns([day('a', 1, 0), day('b', 10000, 0)], 52)
    // 1/10000 would round to nothing; the floor is 2px of maxHeight.
    expect(r.columns[0].fraction).toBeGreaterThanOrEqual(2 / 52)
  })

  it('scales only against days inside the window, not older larger ones', () => {
    // A huge day 20 slots back must not shrink the bars inside the window.
    const older = day('2026-07-01', 500_000, 500_000)
    const window19 = Array.from({ length: 19 }, (_, i) => day(`2026-08-${i + 1}`, 10, 10))
    const r = chartColumns([older, ...window19], 52)
    expect(r.columns).toHaveLength(19)
    expect(r.columns[0].fraction).toBe(1)   // uniform inside the window -> all at full height
    expect(r.totalIn).toBe(19 * 10)         // totals also exclude the out-of-window day
  })

  it('totals input and output tokens across the window', () => {
    const r = chartColumns([day('a', 10, 5), day('b', 20, 15)], 52)
    expect(r.totalIn).toBe(30)
    expect(r.totalOut).toBe(20)
  })

  it('carries date and cost through for the hover detail', () => {
    const r = chartColumns([day('2026-08-01', 10, 5, 7.25)], 52)
    expect(r.columns[0].date).toBe('2026-08-01')
    expect(r.columns[0].cost).toBe(7.25)
  })
})
