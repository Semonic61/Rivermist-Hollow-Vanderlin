import { afterEach, expect, spyOn, test } from 'bun:test';
import { cleanup, fireEvent, render, within } from '@testing-library/react';

import { gameDataAtom, store } from '../events/store';
import { Stockpile } from './Stockpile';

const ore = {
  ref: 'city:1',
  name: 'Copper Ore',
  category: 'Ore',
  desc: '',
  held: 5,
  limit: 10,
  oversupply: 5,
  price: 6,
  payout: 0,
  accept_enabled: true,
  disabled: false,
  affordable: true,
};

const data = {
  title: 'Town Stockpile',
  can_read: true,
  budget: 10,
  items: [ore],
  bounties: [{ id: 'city:2', name: 'Treasures', payout: 10, percent: true }],
};
const withdrawName = /^Withdraw \(\s*6 a\s*\)$/;

afterEach(() => {
  cleanup();
  store.set(gameDataAtom, {});
});

test('one catalog shows the payout and sends the separate withdrawal price', () => {
  store.set(gameDataAtom, { ...data, is_full: true });
  const view = render(<Stockpile />);
  const send = spyOn(Byond, 'sendMessage');

  try {
    expect(view.queryByRole('button', { name: /^(Extract|Feed)$/ })).toBeNull();
    const payout = view.getByText('Pays');
    expect(payout.textContent).toBe('Pays 0 a');
    fireEvent.click(payout);
    expect(send).not.toHaveBeenCalled();
    fireEvent.click(view.getByRole('button', { name: withdrawName }));
    expect(send).toHaveBeenCalledWith('act/withdraw', { ref: ore.ref, price: 6 });

    const balance = within(view.getByRole('group', { name: 'Stockpile balance' }));
    expect(balance.getByText('Bounties')).toBeTruthy();
    expect(balance.getByText('10%').parentElement?.title).toBe('Treasures');
    expect(view.queryByRole('button', { name: 'Bounties' })).toBeNull();
    expect(view.getByRole('button', { name: withdrawName })).toBeTruthy();
  } finally {
    send.mockRestore();
  }
});

test('extractors display withdrawals without deposit prices or bounties', () => {
  store.set(gameDataAtom, { ...data, is_full: false });
  const view = render(<Stockpile />);
  expect(view.getByRole('button', { name: withdrawName })).toBeTruthy();
  expect(view.queryByText('Pays')).toBeNull();
  expect(view.queryByText('Bounties')).toBeNull();
});

test('warehouse equipment uses its subtype within the category chosen by the owner', () => {
  store.set(gameDataAtom, {
    ...data,
    is_full: true,
    local_categories: [{ id: 'armor-lots', name: 'Blacksmith goods' }],
    local_rows: [{
      id: 'listing-1',
      category_id: 'armor-lots',
      name: 'Iron helmet',
      price: 8,
      revision: 1,
      subcategory_id: 'helmets',
      subcategory_name: 'Helmets',
    }],
  });
  const view = render(<Stockpile />);

  fireEvent.click(view.getByRole('button', { name: 'Blacksmith goods' }));
  fireEvent.click(view.getByRole('button', { name: 'Helmets' }));
  expect(view.getByText('Iron helmet')).toBeTruthy();
  expect(view.queryByText('Pays')).toBeNull();
});
