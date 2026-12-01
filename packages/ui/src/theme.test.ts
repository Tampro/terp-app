import { brandColor, brandMode, DEFAULT_PRIMARY, luminance, makeTheme, onColor, resolveMode } from './theme';

describe('brand mapping (same rules as terp-web store/brand.store.ts)', () => {
  it('brandColor: named colour, #rrggbb, or nothing', () => {
    expect(brandColor('blue')).toBe('#3b82f6');
    expect(brandColor('#AbCdEf')).toBe('#AbCdEf');
    expect(brandColor('#abc')).toBeUndefined();
    expect(brandColor('pink')).toBeUndefined();
    expect(brandColor(null)).toBeUndefined();
  });

  it('brandMode: LIGHT / DARK / SYSTEM only', () => {
    expect(brandMode('LIGHT')).toBe('light');
    expect(brandMode('DARK')).toBe('dark');
    expect(brandMode('SYSTEM')).toBe('system');
    expect(brandMode('dark')).toBeUndefined();
    expect(brandMode(undefined)).toBeUndefined();
  });
});

describe('resolveMode', () => {
  it('user pick wins over the brand, brand over the device', () => {
    expect(resolveMode('dark', 'light', 'dark')).toBe('light');
    expect(resolveMode('dark', undefined, 'light')).toBe('light');
    expect(resolveMode('dark', undefined, undefined)).toBe('dark');
  });

  it('system follows the device; unknown device = light', () => {
    expect(resolveMode('dark', 'system')).toBe('dark');
    expect(resolveMode(null, 'system')).toBe('light');
    expect(resolveMode(undefined, undefined, 'system')).toBe('light');
  });
});

describe('makeTheme', () => {
  it('uses the platform blue without a brand and the brand colour otherwise', () => {
    expect(makeTheme('light').colors.primary).toBe(DEFAULT_PRIMARY);
    expect(makeTheme('dark', '#10b981').colors.primary).toBe('#10b981');
  });

  it('light and dark differ in background and text', () => {
    const l = makeTheme('light').colors;
    const d = makeTheme('dark').colors;
    expect(l.background).not.toBe(d.background);
    expect(luminance(l.text)).toBeLessThan(luminance(d.text));
  });

  it('text on primary: white on dark colours, dark on light colours', () => {
    expect(onColor('#1d4ed8')).toBe('#ffffff');
    expect(onColor('#fde047')).toBe('#111827');
    expect(makeTheme('light', '#ef4444').colors.onPrimary).toBe('#ffffff');
  });
});
