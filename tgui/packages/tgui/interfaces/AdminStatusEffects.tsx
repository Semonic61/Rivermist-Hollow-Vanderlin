/**
 * Status Effects: one mob's status effects with the time each has left, plus a searchable list of
 * every status effect to apply. Times can be extended, shortened, set or made endless.
 */
import { useMemo, useRef, useState } from 'react';
import { Button, Icon, Input } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type CatalogEntry = {
  path: string;
  name: string;
  id: string;
  kind: string;
  /** Default duration in deciseconds, -1 when endless. */
  duration: number;
  alert: number;
};

type ActiveEffect = {
  ref: string;
  path: string;
  name: string;
  id: string;
  kind: string;
  /** Deciseconds left, -1 when endless. */
  time_left: number;
  alert: number;
};

type Option = { id: string; name: string };

type Data = {
  catalog: CatalogEntry[];
  kinds: Option[];
  target_name: string;
  target_key?: string | null;
  target_valid: boolean;
  active: ActiveEffect[];
  status_message?: string | null;
  status_type: 'info' | 'good' | 'bad';
};

const LIST_LIMIT = 120;
const CONFIRM_MS = 4000;

/** Deciseconds as "45s", "2:05" or "1:02:05"; -1 is endless. */
const formatTime = (deciseconds: number) => {
  if (deciseconds < 0) {
    return 'Endless';
  }
  const total = Math.ceil(deciseconds / 10);
  if (total < 60) {
    return `${total}s`;
  }
  const hours = Math.floor(total / 3600);
  const minutes = Math.floor((total % 3600) / 60);
  const seconds = String(total % 60).padStart(2, '0');
  return hours
    ? `${hours}:${String(minutes).padStart(2, '0')}:${seconds}`
    : `${minutes}:${seconds}`;
};

const KIND_ICONS: Record<string, string> = {
  buff: 'arrow-up',
  debuff: 'arrow-down',
  incapacitating: 'bed',
  other: 'circle',
};

export const AdminStatusEffects = () => {
  const { act, data } = useBackend<Data>();
  const {
    catalog = [],
    kinds = [],
    active = [],
    target_name,
    target_key,
    target_valid,
    status_message,
    status_type,
  } = data;
  const [search, setSearch] = useState('');
  const [kind, setKind] = useState('all');
  const [applySeconds, setApplySeconds] = useState('');
  const [editing, setEditing] = useState<string | null>(null);
  const [armed, setArmed] = useState(false);
  const armTimer = useRef<ReturnType<typeof setTimeout> | null>(null);

  const kindName = (id: string) =>
    kinds.find((entry) => entry.id === id)?.name || id;

  const filtered = useMemo(() => {
    const needle = search.trim().toLowerCase();
    return catalog.filter(
      (entry) =>
        (kind === 'all' || entry.kind === kind) &&
        (!needle ||
          entry.name.toLowerCase().includes(needle) ||
          entry.path.toLowerCase().includes(needle) ||
          entry.id.toLowerCase().includes(needle)),
    );
  }, [catalog, kind, search]);

  const seconds = Number(applySeconds);
  const secondsValid = !applySeconds.trim() || seconds > 0;

  const removeAll = () => {
    if (!armed) {
      setArmed(true);
      if (armTimer.current) {
        clearTimeout(armTimer.current);
      }
      armTimer.current = setTimeout(() => setArmed(false), CONFIRM_MS);
      return;
    }
    setArmed(false);
    act('remove_all');
  };

  const setTime = (ref: string, value: string) => {
    setEditing(null);
    const parsed = Number(value);
    if (parsed > 0) {
      act('set_time', { ref, seconds: parsed });
    }
  };

  return (
    <Window title="Status Effects" width={980} height={660} theme="vanderlin">
      <Window.Content>
        <div className="StatusPanel">
          <div className="StatusPanel__top">
            <Icon
              name="heartbeat"
              size={1.8}
              className="StatusPanel__topIcon"
            />
            <div className="StatusPanel__target">
              <div className="StatusPanel__label">Target</div>
              <div className="StatusPanel__targetName">
                {target_name}
                {target_key ? ` (${target_key})` : ''}
              </div>
            </div>
            <div className="StatusPanel__spacer" />
            <Button
              icon="trash"
              color={armed ? 'bad' : undefined}
              disabled={!target_valid || !active.length}
              tooltip="Remove every status effect on this mob. Asks for a second click."
              tooltipPosition="bottom-end"
              onClick={removeAll}
            >
              {armed
                ? 'Click again to confirm'
                : `Remove all (${active.length})`}
            </Button>
          </div>

          {!target_valid && (
            <div className="StatusPanel__notice StatusPanel__notice--bad">
              <Icon name="exclamation-circle" /> The target is gone. Close this
              window and open the panel on the new mob.
            </div>
          )}
          {!!status_message && (
            <div
              className={`StatusPanel__notice StatusPanel__notice--${status_type}`}
            >
              <Icon
                name={
                  status_type === 'bad' ? 'exclamation-circle' : 'check-circle'
                }
              />{' '}
              {status_message}
            </div>
          )}

          <div className="StatusPanel__main">
            <div className="StatusPanel__column">
              <div className="StatusPanel__head">
                Active effects ({active.length})
              </div>
              <div className="StatusPanel__scroll">
                {active.length === 0 && (
                  <div className="StatusPanel__empty">No status effects.</div>
                )}
                {active.map((effect) => (
                  <div key={effect.ref} className="StatusPanel__row">
                    <div className="StatusPanel__rowMain">
                      <div className="StatusPanel__name">
                        <Icon
                          name={KIND_ICONS[effect.kind] || 'circle'}
                          className={`StatusPanel__kind StatusPanel__kind--${effect.kind}`}
                        />{' '}
                        {effect.name}
                        {!effect.alert && (
                          <span className="StatusPanel__hidden"> · hidden</span>
                        )}
                      </div>
                      <div className="StatusPanel__path">{effect.path}</div>
                    </div>
                    <div
                      className={`StatusPanel__time${effect.time_left < 0 ? ' StatusPanel__time--endless' : ''}`}
                    >
                      {formatTime(effect.time_left)}
                    </div>
                    <div className="StatusPanel__actions">
                      {editing === effect.ref ? (
                        <Input
                          autoFocus
                          className="StatusPanel__secondsInput"
                          placeholder="Seconds"
                          onEnter={(value) => setTime(effect.ref, value)}
                          onEscape={() => setEditing(null)}
                          onBlur={() => setEditing(null)}
                        />
                      ) : (
                        <>
                          <Button
                            icon="minus"
                            disabled={effect.time_left < 0}
                            tooltip="30 seconds less. Running out removes it."
                            onClick={() =>
                              act('add_time', { ref: effect.ref, seconds: -30 })
                            }
                          />
                          <Button
                            icon="plus"
                            disabled={effect.time_left < 0}
                            tooltip="30 seconds more"
                            onClick={() =>
                              act('add_time', { ref: effect.ref, seconds: 30 })
                            }
                          />
                          <Button
                            disabled={effect.time_left < 0}
                            tooltip="5 minutes more"
                            onClick={() =>
                              act('add_time', { ref: effect.ref, seconds: 300 })
                            }
                          >
                            +5m
                          </Button>
                          <Button
                            icon="clock"
                            tooltip="Set the time left in seconds"
                            onClick={() => setEditing(effect.ref)}
                          />
                          <Button
                            icon="infinity"
                            disabled={effect.time_left < 0}
                            tooltip="Make it endless: it lasts until removed"
                            onClick={() =>
                              act('set_time', { ref: effect.ref, seconds: -1 })
                            }
                          />
                        </>
                      )}
                      <Button
                        icon="times"
                        color="bad"
                        tooltip="Remove"
                        onClick={() => act('remove', { ref: effect.ref })}
                      />
                    </div>
                  </div>
                ))}
              </div>
            </div>

            <div className="StatusPanel__column StatusPanel__column--wide">
              <div className="StatusPanel__head">Apply an effect</div>
              <div className="StatusPanel__bar">
                <Input
                  className="StatusPanel__search"
                  fluid
                  autoFocus
                  placeholder="Search by name, id or type path..."
                  value={search}
                  onChange={setSearch}
                />
                <Input
                  className={`StatusPanel__secondsInput${secondsValid ? '' : ' StatusPanel__secondsInput--bad'}`}
                  placeholder="Seconds"
                  value={applySeconds}
                  onChange={setApplySeconds}
                />
              </div>
              <div className="StatusPanel__hint">
                Leave the seconds empty to use each effect&apos;s own duration.
                Some effects expect details only the game provides and may fail
                or misbehave when applied by hand.
              </div>
              <div className="StatusPanel__chips">
                {[{ id: 'all', name: 'All' }, ...kinds].map((entry) => (
                  <Button
                    key={entry.id}
                    selected={kind === entry.id}
                    onClick={() => setKind(entry.id)}
                  >
                    {entry.name}
                  </Button>
                ))}
                <span className="StatusPanel__found">
                  {filtered.length} found
                </span>
              </div>
              <div className="StatusPanel__scroll" key={`${kind}:${search}`}>
                {filtered.length === 0 && (
                  <div className="StatusPanel__empty">
                    No status effect matches.
                  </div>
                )}
                {filtered.slice(0, LIST_LIMIT).map((entry) => (
                  <div key={entry.path} className="StatusPanel__row">
                    <div className="StatusPanel__rowMain">
                      <div className="StatusPanel__name">
                        <Icon
                          name={KIND_ICONS[entry.kind] || 'circle'}
                          className={`StatusPanel__kind StatusPanel__kind--${entry.kind}`}
                        />{' '}
                        {entry.name}
                        <span className="StatusPanel__hidden">
                          {' '}
                          · {kindName(entry.kind)}
                        </span>
                      </div>
                      <div className="StatusPanel__path">{entry.path}</div>
                    </div>
                    <div className="StatusPanel__time StatusPanel__time--default">
                      {formatTime(entry.duration)}
                    </div>
                    <div className="StatusPanel__actions">
                      <Button
                        icon="plus"
                        disabled={!target_valid || !secondsValid}
                        onClick={() =>
                          act('apply', {
                            path: entry.path,
                            seconds: applySeconds.trim() ? seconds : 0,
                          })
                        }
                      >
                        Apply
                      </Button>
                    </div>
                  </div>
                ))}
                {filtered.length > LIST_LIMIT && (
                  <div className="StatusPanel__empty">
                    Showing the first {LIST_LIMIT}. Search to narrow the list.
                  </div>
                )}
              </div>
            </div>
          </div>
        </div>
      </Window.Content>
    </Window>
  );
};
