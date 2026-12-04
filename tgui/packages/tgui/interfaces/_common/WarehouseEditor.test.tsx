import { afterEach, expect, test } from 'bun:test';
import { cleanup, render } from '@testing-library/react';
import { WarehouseEditor } from './WarehouseEditor';
import type { WarehouseData } from './WarehouseEditor';

afterEach(cleanup);

test('owner rows show the saved asking price through each listing state', () => {
  const listingDefaults = {
    category_id: 'goods',
    revision: 1,
    item_present: true,
  };
  const warehouse: WarehouseData = {
    id: 'warehouse',
    connected: true,
    categories: [{ id: 'goods', name: 'Local goods' }],
    unlisted: [],
    listings: [
      { ...listingDefaults, id: 'draft', name: 'Draft lot', state: 'draft', price: 25 },
      { ...listingDefaults, id: 'published', name: 'Public lot', state: 'published', price: 50 },
      { ...listingDefaults, id: 'unavailable', name: 'Missing lot', state: 'unavailable', price: 75, item_present: false },
      { ...listingDefaults, id: 'unpriced', name: 'Unpriced lot', state: 'draft', price: null },
    ],
    profit: 0,
  };
  const view = render(<WarehouseEditor warehouse={warehouse} act={() => {}} canRead />);

  expect(view.getAllByText('Asking price')).toHaveLength(3);
  expect(view.getByText('25 a')).toBeTruthy();
  expect(view.getByText('50 a')).toBeTruthy();
  expect(view.getByText('75 a')).toBeTruthy();
});
