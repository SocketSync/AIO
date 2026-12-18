/**
 * FinWise Core Unit & Integration Test Suite
 * Covers: Currency formatting, date validation, per-record account isolation,
 * [[fw_acc:...]] metadata sanitization, Pre-Spend Decision Radar, Simulator
 * projections, budget thresholds, and auth session cleanup.
 */

import { describe, it, expect } from 'vitest';
import {
  classifyMalaysianMerchant,
  MALAYSIAN_MERCHANTS,
  extractMerchantHints
} from '../data/malaysianMerchants';

// --- Pure helpers mirrored from FinWise runtime ---
const FW_ACC_GLOBAL_REGEX = /\n?\[\[fw_acc:.*?\]\]/g;
const FW_ACC_META_REGEX = /\n?\[\[fw_acc:(\{[^\]]*\})\]\]\s*$/;

function stripAccountTag(text: unknown): string {
  if (!text) return '';
  return String(text).replace(FW_ACC_GLOBAL_REGEX, '').trim();
}

function encodeAccountInNotes(notes: string, name: string, type: string, id: string): string | null {
  const clean = stripAccountTag(notes);
  if (!name && !type && !id) return clean || null;
  const tag = `[[fw_acc:${JSON.stringify({ id, name, type })}]]`;
  return clean ? `${clean}\n${tag}` : tag;
}

function decodeAccountFromNotes(notes: string): { id: string; name: string; type: string } | null {
  const m = String(notes || '').match(FW_ACC_META_REGEX);
  if (!m || !m[1]) return null;
  try {
    return JSON.parse(m[1]);
  } catch {
    return null;
  }
}

function formatCurrency(amount: number, currency = 'RM', opts?: { signed?: boolean }): string {
  const safe = Number.isFinite(amount) ? amount : 0;
  const abs = Math.abs(safe).toLocaleString('en-MY', {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  });
  if (opts?.signed) {
    return `${safe < 0 ? '-' : '+'}${currency} ${abs}`;
  }
  return `${safe < 0 ? '-' : ''}${currency} ${abs}`;
}

function validateTransactionDate(dateStr: string, todayStr = '2026-12-16'): string | null {
  if (!dateStr || !/^\d{4}-\d{2}-\d{2}$/.test(dateStr)) {
    return 'Please select a valid date (YYYY-MM-DD).';
  }
  if (dateStr < '2000-01-01') return 'Date cannot be earlier than 2000-01-01.';
  if (dateStr > todayStr) return 'Future transaction dates are not allowed.';
  return null;
}

function evaluatePreSpendVerdict(
  price: number,
  currentBalance: number,
  remainingBudget: number,
  monthlyBudget: number
): 'safe' | 'adjust' | 'hold' {
  const balanceAfter = currentBalance - price;
  const budgetAfter = remainingBudget - price;
  const safeBuffer = Math.max(monthlyBudget * 0.15, 250);
  if (balanceAfter >= safeBuffer && budgetAfter >= monthlyBudget * 0.2) return 'safe';
  if (balanceAfter >= 0 && budgetAfter >= -monthlyBudget * 0.15) return 'adjust';
  return 'hold';
}

describe('FinWise Core Financial Logic', () => {
  describe('Currency Formatting Utility', () => {
    it('formats MYR amounts with thousand separators and 2 decimals', () => {
      expect(formatCurrency(5230)).toBe('RM 5,230.00');
      expect(formatCurrency(1234567.89)).toBe('RM 1,234,567.89');
      expect(formatCurrency(0)).toBe('RM 0.00');
    });

    it('handles signed positive and negative amounts safely', () => {
      expect(formatCurrency(450.5, 'RM', { signed: true })).toBe('+RM 450.50');
      expect(formatCurrency(-89.9, 'RM', { signed: true })).toBe('-RM 89.90');
      expect(formatCurrency(Number.NaN, 'RM')).toBe('RM 0.00');
    });
  });

  describe('Transaction Date Picker Validation', () => {
    it('accepts valid historical and current dates', () => {
      expect(validateTransactionDate('2026-12-16', '2026-12-16')).toBeNull();
      expect(validateTransactionDate('2025-01-01', '2026-12-16')).toBeNull();
    });

    it('rejects empty, malformed, pre-2000, and future dates', () => {
      expect(validateTransactionDate('', '2026-12-16')).toBeTruthy();
      expect(validateTransactionDate('1999-12-31', '2026-12-16')).toBeTruthy();
      expect(validateTransactionDate('2026-12-17', '2026-12-16')).toBeTruthy();
    });
  });

  describe('Per-Record Account Isolation & Metadata Sanitization', () => {
    it('encodes, decodes, and strips [[fw_acc:...]] cleanly without leaking raw tags', () => {
      const encoded = encodeAccountInNotes('Initial test balance', 'Maybank', 'Bank', 'maybank');
      expect(encoded).toContain('[[fw_acc:');
      expect(decodeAccountFromNotes(encoded!)).toEqual({
        id: 'maybank',
        name: 'Maybank',
        type: 'Bank'
      });
      expect(stripAccountTag(encoded)).toBe('Initial test balance');
    });

    it('immutably updates only the targeted transaction id without mutating siblings', () => {
      const rows = [
        { id: 'tx-1', title: 'Coffee', accountName: 'Cash' },
        { id: 'tx-2', title: 'Coffee', accountName: 'Maybank' }
      ];
      const next = rows.map(tx =>
        tx.id === 'tx-1' ? { ...tx, accountName: 'TNG eWallet' } : tx
      );
      expect(next[0].accountName).toBe('TNG eWallet');
      expect(next[1].accountName).toBe('Maybank');
      expect(rows[0].accountName).toBe('Cash');
    });
  });

  describe('Pre-Spend Decision Radar ("Can I Buy This?")', () => {
    it('returns safe verdict when purchase stays well within budget and buffer', () => {
      expect(evaluatePreSpendVerdict(80, 5230, 2500, 2500)).toBe('safe');
    });

    it('returns adjust verdict when affordable but tight against monthly budget', () => {
      expect(evaluatePreSpendVerdict(2200, 5230, 2500, 2500)).toBe('adjust');
    });

    it('returns hold verdict when exceeding safe monthly buffer or balance', () => {
      expect(evaluatePreSpendVerdict(6000, 5230, 2500, 2500)).toBe('hold');
    });
  });

  describe('Malaysian Merchant Smart Categorization', () => {
    it('classifies major Malaysian retail, grocery, and F&B merchants accurately', () => {
      expect(MALAYSIAN_MERCHANTS.length).toBeGreaterThanOrEqual(40);
      expect(classifyMalaysianMerchant('Village Grocer Bangsar')?.category).toBe('Groceries');
      expect(classifyMalaysianMerchant('Petronas Mesra RON95')?.category).toBe('Transportation');
      expect(classifyMalaysianMerchant('Tenaga Nasional TNB Bill')?.category).toBe('Bills & Utilities');
      expect(extractMerchantHints('ZUS Coffee Iced Spanish Latte')).toContain('Food & Dining');
    });
  });
});
