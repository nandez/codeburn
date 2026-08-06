import { describe, it, expect } from 'vitest'
import { forecast, pulse, stats } from '../../kde/package/contents/ui/lib/insights.mjs'

const daily = [
  { date: '2026-07-30', cost: 10, calls: 100, inputTokens: 0, outputTokens: 0 },
  { date: '2026-07-31', cost: 20, calls: 200, inputTokens: 0, outputTokens: 0 },
  { date: '2026-08-01', cost: 30, calls: 300, inputTokens: 0, outputTokens: 0 },
  { date: '2026-08-02', cost: 40, calls: 400, inputTokens: 0, outputTokens: 0 },
]

describe('forecast', () => {
  const now = new Date(Date.UTC(2026, 7, 2)) // 2 August 2026, 31-day month

  it('reports not ready below three days of history', () => {
    expect(forecast(daily.slice(0, 2), now).ready).toBe(false)
  })

  it('averages the trailing seven days', () => {
    expect(forecast(daily, now).sevenDayAvg).toBe(25)
  })

  it('reads yesterday as the second-to-last day', () => {
    expect(forecast(daily, now).yesterday).toBe(30)
  })

  it('computes day-over-day against yesterday', () => {
    // today 40 vs yesterday 30 -> +33.33%
    expect(forecast(daily, now).dayOverDayPercent).toBeCloseTo(33.333, 2)
  })

  it('treats a zero yesterday as zero change rather than dividing by zero', () => {
    const d = [
      { date: '2026-08-01', cost: 1, calls: 0, inputTokens: 0, outputTokens: 0 },
      { date: '2026-08-02', cost: 0, calls: 0, inputTokens: 0, outputTokens: 0 },
      { date: '2026-08-03', cost: 5, calls: 0, inputTokens: 0, outputTokens: 0 },
    ]
    expect(forecast(d, now).dayOverDayPercent).toBe(0)
  })

  it('projects the month from the average and the real month length', () => {
    expect(forecast(daily, now).monthProjection).toBe(25 * 31)
    expect(forecast(daily, now).daysInMonth).toBe(31)
    expect(forecast(daily, now).dayOfMonth).toBe(2)
  })

  it('uses the correct length for a short month', () => {
    const feb = new Date(Date.UTC(2026, 1, 10))
    expect(forecast(daily, feb).daysInMonth).toBe(28)
  })
})

describe('pulse', () => {
  it('surfaces the current headline figures', () => {
    const r = pulse({ cost: 5, calls: 50, cacheHitPercent: 88 }, daily)
    expect(r.cost).toBe(5)
    expect(r.calls).toBe(50)
    expect(r.cacheHitPercent).toBe(88)
  })

  it('totals the trailing seven days', () => {
    const r = pulse({ cost: 0, calls: 0, cacheHitPercent: 0 }, daily)
    expect(r.weekCost).toBe(100)
    expect(r.weekCalls).toBe(1000)
  })

  it('finds the peak day in the window', () => {
    const r = pulse({ cost: 0, calls: 0, cacheHitPercent: 0 }, daily)
    expect(r.peakDate).toBe('2026-08-02')
    expect(r.peakCost).toBe(40)
  })

  it('reports no history for an empty daily list', () => {
    expect(pulse({ cost: 0, calls: 0, cacheHitPercent: 0 }, []).hasHistory).toBe(false)
  })
})

describe('stats', () => {
  it('names the highest-cost model as the favourite', () => {
    const r = stats({ models: [{ name: 'Opus 5', cost: 9, calls: 1 }] }, daily)
    expect(r.favoriteModel).toBe('Opus 5')
  })

  it('falls back to a dash with no models', () => {
    expect(stats({ models: [] }, daily).favoriteModel).toBe('-')
  })

  it('counts only days with spend as active', () => {
    const withGap = daily.concat([{ date: '2026-08-03', cost: 0, calls: 0, inputTokens: 0, outputTokens: 0 }])
    expect(stats({ models: [] }, withGap).activeDays).toBe(4)
  })

  it('counts the streak backwards from the most recent day', () => {
    expect(stats({ models: [] }, daily).streak).toBe(4)
  })

  it('breaks the streak on a zero-cost day', () => {
    const withGap = daily.concat([{ date: '2026-08-03', cost: 0, calls: 0, inputTokens: 0, outputTokens: 0 }])
    expect(stats({ models: [] }, withGap).streak).toBe(0)
  })

  it('finds the peak day across all history', () => {
    const r = stats({ models: [] }, daily)
    expect(r.peakDate).toBe('2026-08-02')
    expect(r.peakCost).toBe(40)
  })

  it('survives empty history', () => {
    const r = stats({ models: [] }, [])
    expect(r.activeDays).toBe(0)
    expect(r.streak).toBe(0)
    expect(r.peakDate).toBeNull()
  })
})
