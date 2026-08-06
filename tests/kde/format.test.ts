import { describe, it, expect } from 'vitest'
import {
  formatCost,
  formatTokensCompact,
  formatPanelCost,
} from '../../kde/package/contents/ui/lib/format.mjs'
import { formatCount, formatPercent, formatSignedPercent } from '../../kde/package/contents/ui/lib/format.mjs'

describe('formatCost', () => {
  it('renders two decimals with the currency symbol', () => {
    expect(formatCost(13.637934, '$')).toBe('$13.64')
  })

  it('applies an FX rate', () => {
    expect(formatCost(10, '€', 0.9)).toBe('€9.00')
  })

  it('renders zero rather than an empty string', () => {
    expect(formatCost(0, '$')).toBe('$0.00')
  })

  it('treats null and undefined as zero', () => {
    expect(formatCost(null as unknown as number, '$')).toBe('$0.00')
    expect(formatCost(undefined as unknown as number, '$')).toBe('$0.00')
  })
})

describe('formatTokensCompact', () => {
  it('abbreviates millions', () => {
    expect(formatTokensCompact(3_515_566)).toBe('3.5M')
  })

  it('abbreviates thousands', () => {
    expect(formatTokensCompact(27_533)).toBe('27.5K')
  })

  it('leaves small numbers alone', () => {
    expect(formatTokensCompact(186)).toBe('186')
  })
})

describe('formatPanelCost', () => {
  it('keeps cents for small amounts', () => {
    expect(formatPanelCost(13.64, '$')).toBe('$13.64')
  })

  it('drops cents once the number reaches three digits', () => {
    expect(formatPanelCost(310.39, '$')).toBe('$310')
  })

  it('abbreviates four-digit totals so the panel stays narrow', () => {
    expect(formatPanelCost(6096.97, '$')).toBe('$6.1K')
  })
})

describe('formatCount', () => {
  it('groups thousands', () => {
    expect(formatCount(5634)).toBe('5,634')
  })

  it('leaves small numbers alone', () => {
    expect(formatCount(42)).toBe('42')
  })

  it('treats rubbish as zero', () => {
    expect(formatCount(undefined as unknown as number)).toBe('0')
  })
})

describe('formatPercent', () => {
  it('renders a whole percentage by default', () => {
    expect(formatPercent(0.83)).toBe('83%')
  })

  it('renders a dash for null', () => {
    expect(formatPercent(null)).toBe('—')
  })

  it('honours a digit count', () => {
    expect(formatPercent(0.8333, 1)).toBe('83.3%')
  })
})

describe('formatSignedPercent', () => {
  it('prefixes a plus for growth', () => {
    expect(formatSignedPercent(33.333)).toBe('+33.3%')
  })

  it('keeps the minus for a fall', () => {
    expect(formatSignedPercent(-12.5)).toBe('-12.5%')
  })

  it('renders zero without a sign quirk', () => {
    expect(formatSignedPercent(0)).toBe('+0.0%')
  })
})
