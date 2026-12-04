# Physical trade warehouse mapping

Place `/obj/structure/stockpile_storage/waterdeep_banker` in a secured Banker room and `/obj/structure/stockpile_storage/waterdeep_merchant` in a secured Merchant room. Their default IDs are `waterdeep_banker_main` and `waterdeep_merchant_main`. Set `trade_warehouse_id` on markers and corresponding terminals to the same value to create additional independent networks. Use the same ID on several markers to extend coverage within a single network.

| Network | Management terminal | Public terminals |
| --- | --- | --- |
| Banker | `NERVMASTER` (`/obj/structure/fake_machine/steward`), warehouse tab | `STOCKPILE` and `STOCKPILE EXTRACTOR` |
| Merchant | `GOLDFACE` (`/obj/structure/fake_machine/merchantvend`), Warehouse tab | Ordinary `SILVERFACE` (`/obj/structure/fake_machine/merchantvend/public`) |

To configure a themed `SILVERFACE` for a local network, set its `trade_warehouse_id` explicitly. Its existing import categories still apply to standard packs. Roles and machine locks govern management access. A terminal without a connected warehouse can still offer its standard catalog. Use an empty `trade_warehouse_id` for a terminal that should have only standard offers.

Each marker covers floor tiles up to `storage_range` tiles away on the same Z-level. Coverage uses orthogonal paths inside the marker's map area and cannot pass through dense turfs, open space, or door tiles. Door position does not change coverage when a player opens it. Use a dedicated area to draw the intended room boundary, especially for open entrances. Ranges run from 0 to 8. Range 0 covers the marker's tile. Examining a marker shows its ID and coverage count. A mapping log entry gives the coordinates where distinct networks overlap. An ambiguous tile serves neither network until the overlap is resolved.

Place goods loosely on a covered floor. Anchored items, currency, admin-spawned items, storage containers and items with other objects inside are excluded. The building and its locks provide physical security. Picking up an original removes it from sale. Returning it lets the owner review and republish the listing. Removing a marker leaves all physical objects in place and only affects the coverage it supplied.

Legacy `/obj/structure/stockpile_storage` markers, including `/food` and `/metal`, are compatible map decorations after the CITY migration. Remove them when revising a map. CITY starting quantities come from stock type configuration. Keep any existing floor items that should remain physical.

CITY uses numeric stock by default. `RMH_VIRTUAL_CITY_STOCKPILE 0` selects legacy CITY at round start. Auto-import starts disabled and Merchant resale tax defaults to zero.

## Regression tests

Run the trade regressions with `tools\build\build.bat dm-test -DFOCUS_RMH_TRADE_TESTS`. The flag selects the tests for the map configured on the local test instance. The warehouse tests create their own fixtures for membership, overlap and transactional checks.
