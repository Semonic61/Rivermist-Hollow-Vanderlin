import type { CSSProperties } from 'react';

export const FONT_BODY = 'var(--p-font-body)';

export const INK = 'var(--p-ink)';
export const INK_SOFT = 'var(--p-ink-soft)';
export const INK_FAINT = 'var(--p-ink-faint)';
export const BUTTON_BG = 'var(--p-button-bg)';
export const TITLE = 'var(--p-title)';
export const TITLE_FONT = 'var(--p-title-font)';

export const SERIF = '"Lora", Georgia, serif';

export const pageStyle: CSSProperties = {
  position: 'relative',
  minHeight: '100%',
  padding: '18px 28px 28px 28px',
  fontFamily: SERIF,
  color: INK,
  fontSize: FONT_BODY,
  lineHeight: 1.5,
};

export const titleStyle: CSSProperties = {
  textAlign: 'center',
  fontSize: '22px',
  fontWeight: 'bold',
  fontFamily: TITLE_FONT,
  color: TITLE,
  margin: '0 0 4px 0',
};

export const subtitleStyle: CSSProperties = {
  textAlign: 'center',
  color: INK_SOFT,
  fontStyle: 'italic',
  fontSize: FONT_BODY,
  marginBottom: '10px',
};

export const rulerStyle: CSSProperties = {
  height: '1px',
  background: `linear-gradient(90deg, transparent 0%, ${INK_FAINT} 20%, ${INK_FAINT} 80%, transparent 100%)`,
  border: 'none',
  margin: '8px 0 14px 0',
};

export const inkButtonStyle = (
  opts: { color?: string; disabled?: boolean } = {},
): CSSProperties => {
  const col = opts.color || INK;
  return {
    fontFamily: SERIF,
    fontSize: FONT_BODY,
    fontWeight: 'bold',
    padding: '2px 10px',
    color: col,
    background: opts.disabled ? 'transparent' : BUTTON_BG,
    border: opts.disabled ? `1px dashed ${INK_FAINT}` : `1px solid ${col}`,
    borderRadius: '2px',
    cursor: opts.disabled ? 'default' : 'pointer',
    opacity: opts.disabled ? 0.7 : 1,
    transition: 'background-color 80ms linear',
  };
};
