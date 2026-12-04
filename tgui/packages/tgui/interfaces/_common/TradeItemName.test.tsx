import { afterEach, expect, test } from 'bun:test';
import { cleanup, fireEvent, render, waitFor, within } from '@testing-library/react';

import { TradeItemName } from './TradeItemName';
import type { TradeItemTooltip } from './TradeItemName';

const armor: TradeItemTooltip = {
  name: 'Iron vest',
  desc: 'A riveted vest.',
  armor: [{ label: 'Blunt', value: 3, max: 5, group: 'Absorption' }],
  coverage: ['chest', 'groin'],
};

afterEach(cleanup);

test('focus reveals the armor card and Escape dismisses it', async () => {
  const view = render(<TradeItemName name="Iron vest" tooltip={armor} canRead />);
  const trigger = view.getByRole('button', { name: 'Iron vest' });
  fireEvent.focus(trigger);
  const tooltip = await view.findByRole('tooltip');
  expect(trigger.getAttribute('aria-describedby')).toBe(tooltip.id);
  expect(tooltip.textContent).toContain('A riveted vest.');
  expect(within(tooltip).getByRole('img', { name: 'Blunt absorption: tier 3 of 5' }).textContent).toBe('●●●○○');
  expect(tooltip.textContent).toContain('Covers chest, groin');

  fireEvent.keyDown(trigger, { key: 'Escape' });
  await waitFor(() => expect(view.queryByRole('tooltip')).toBeNull());
});

test('unreadable goods and goods without details have no tooltip trigger', () => {
  const view = render(<>
    <TradeItemName name="Iron vest" tooltip={armor} canRead={false} />
    <TradeItemName name="Wooden stick" canRead />
  </>);
  expect(view.queryByText('Iron vest')).toBeNull();
  expect(view.getByText('Wooden stick')).toBeTruthy();
  expect(view.queryByRole('button')).toBeNull();
  expect(view.queryByRole('tooltip')).toBeNull();
});

test('hover identifies random items and carries no purchase action', async () => {
  const view = render(<TradeItemName
    name="Instruments"
    canRead
    tooltip_random
    tooltip_items={[{ name: 'Flute' }, { name: 'Lute' }]}
  />);
  fireEvent.pointerOver(view.getByRole('button', { name: 'Instruments' }));
  const tooltip = await view.findByRole('tooltip');
  expect(tooltip.textContent).toContain('One of the following items');
  expect(tooltip.textContent).toContain('Flute');
  expect(tooltip.textContent).toContain('Lute');
  expect(within(tooltip).queryByRole('button')).toBeNull();
});
