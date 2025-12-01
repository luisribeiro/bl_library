import {
  formatDate,
  formatDateTime,
  isOverdue,
  getDaysUntilDue,
  classNames,
  truncateText,
} from '../index';

describe('formatDate', () => {
  it('formats date correctly', () => {
    const result = formatDate('2024-01-15T10:00:00Z');
    expect(result).toMatch(/Jan 15, 2024|15 Jan 2024/);
  });
});

describe('formatDateTime', () => {
  it('formats date and time correctly', () => {
    const result = formatDateTime('2024-01-15T10:30:00Z');
    expect(result).toContain('2024');
  });
});

describe('isOverdue', () => {
  it('returns true for past dates', () => {
    const pastDate = new Date();
    pastDate.setDate(pastDate.getDate() - 1);
    expect(isOverdue(pastDate.toISOString())).toBe(true);
  });

  it('returns false for future dates', () => {
    const futureDate = new Date();
    futureDate.setDate(futureDate.getDate() + 1);
    expect(isOverdue(futureDate.toISOString())).toBe(false);
  });
});

describe('getDaysUntilDue', () => {
  it('returns positive number for future dates', () => {
    const futureDate = new Date();
    futureDate.setDate(futureDate.getDate() + 5);
    const days = getDaysUntilDue(futureDate.toISOString());
    expect(days).toBeGreaterThan(0);
  });

  it('returns negative number for past dates', () => {
    const pastDate = new Date();
    pastDate.setDate(pastDate.getDate() - 5);
    const days = getDaysUntilDue(pastDate.toISOString());
    expect(days).toBeLessThan(0);
  });
});

describe('classNames', () => {
  it('joins class names', () => {
    expect(classNames('a', 'b', 'c')).toBe('a b c');
  });

  it('filters falsy values', () => {
    expect(classNames('a', false, null, undefined, 'b')).toBe('a b');
  });

  it('handles empty input', () => {
    expect(classNames()).toBe('');
  });
});

describe('truncateText', () => {
  it('returns original text if shorter than max length', () => {
    expect(truncateText('Hello', 10)).toBe('Hello');
  });

  it('truncates long text with ellipsis', () => {
    expect(truncateText('Hello World', 8)).toBe('Hello...');
  });

  it('handles exact length', () => {
    expect(truncateText('Hello', 5)).toBe('Hello');
  });
});

