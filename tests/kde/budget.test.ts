import { describe, it, expect } from 'vitest'
import { budgetStatus } from '../../kde/package/contents/ui/lib/budget.mjs'

describe('budgetStatus', () => {
  it('reports no alert while spend is under the threshold', () => {
    expect(budgetStatus(true, 10, 4.2, 1).exceeded).toBe(false)
  })

  it('alerts once spend reaches the threshold exactly', () => {
    expect(budgetStatus(true, 10, 10, 1).exceeded).toBe(true)
  })

  it('alerts once spend passes the threshold', () => {
    expect(budgetStatus(true, 10, 12.5, 1).exceeded).toBe(true)
  })

  it('stays silent when the alert is disabled', () => {
    expect(budgetStatus(false, 10, 999, 1).exceeded).toBe(false)
  })

  it('treats a zero or negative threshold as unset', () => {
    expect(budgetStatus(true, 0, 999, 1).exceeded).toBe(false)
    expect(budgetStatus(true, -5, 999, 1).exceeded).toBe(false)
  })

  it('converts both sides for display so the message reads in the shown currency', () => {
    const s = budgetStatus(true, 10, 12, 0.5)
    expect(s.cost).toBe(6)
    expect(s.threshold).toBe(5)
  })

  // The rate multiplies both sides, so it cancels out of the comparison. A
  // currency switch must never flip an alert on or off.
  it('does not let the exchange rate change whether the budget is exceeded', () => {
    for (const rate of [0.5, 1, 1.37, 150]) {
      expect(budgetStatus(true, 10, 9.99, rate).exceeded).toBe(false)
      expect(budgetStatus(true, 10, 10.01, rate).exceeded).toBe(true)
    }
  })

  it('coerces non-numeric input to a silent result rather than NaN', () => {
    const s = budgetStatus(true, 'lots' as unknown as number, 'more' as unknown as number, 1)
    expect(s.exceeded).toBe(false)
    expect(Number.isFinite(s.cost)).toBe(true)
    expect(Number.isFinite(s.threshold)).toBe(true)
  })

  it('falls back to a rate of 1 when the rate is missing or zero', () => {
    expect(budgetStatus(true, 10, 12, 0).cost).toBe(12)
    expect(budgetStatus(true, 10, 12, undefined as unknown as number).cost).toBe(12)
  })
})
