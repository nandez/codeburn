import { describe, it, expect } from 'vitest'
import {
  CURRENCIES, findCurrency, fxUrl, parseFxResponse,
} from '../../kde/package/contents/ui/lib/currency.mjs'

describe('CURRENCIES', () => {
  it('carries the same 18 currencies the GNOME picker offers', () => {
    expect(CURRENCIES).toHaveLength(18)
    expect(CURRENCIES[0]).toEqual({ code: 'USD', symbol: '$' })
    expect(CURRENCIES.map(c => c.code)).toContain('EUR')
    expect(CURRENCIES.map(c => c.code)).toContain('RON')
  })
})

describe('findCurrency', () => {
  it('finds a known currency', () => {
    expect(findCurrency('EUR')).toEqual({ code: 'EUR', symbol: '€' })
  })

  it('synthesises a symbol for an unknown code', () => {
    expect(findCurrency('XYZ')).toEqual({ code: 'XYZ', symbol: 'XYZ ' })
  })

  it('defaults to USD for a missing code', () => {
    expect(findCurrency('')).toEqual({ code: 'USD', symbol: '$' })
  })
})

describe('fxUrl', () => {
  it('needs no request for USD', () => {
    expect(fxUrl('USD')).toBeNull()
  })

  it('builds a frankfurter request for other currencies', () => {
    expect(fxUrl('EUR')).toBe('https://api.frankfurter.app/latest?from=USD&to=EUR')
  })

  it('refuses a code that is not three letters', () => {
    expect(fxUrl('E; rm -rf /')).toBeNull()
    expect(fxUrl('EURO')).toBeNull()
  })
})

describe('parseFxResponse', () => {
  it('extracts the rate for the requested code', () => {
    expect(parseFxResponse('{"rates":{"EUR":0.92}}', 'EUR')).toBe(0.92)
  })

  it('returns null for a missing or non-positive rate', () => {
    expect(parseFxResponse('{"rates":{}}', 'EUR')).toBeNull()
    expect(parseFxResponse('{"rates":{"EUR":0}}', 'EUR')).toBeNull()
  })

  it('returns null on malformed JSON rather than throwing', () => {
    expect(parseFxResponse('<html>', 'EUR')).toBeNull()
  })
})
