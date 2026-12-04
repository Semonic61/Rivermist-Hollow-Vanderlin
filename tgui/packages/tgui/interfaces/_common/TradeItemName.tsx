import { useEffect, useId, useRef, useState } from 'react';
import { Floating, Icon } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { obscuredTradeText } from './tradeText';

type ArmorRating = {
  label: string;
  value: number;
  max: number;
  group: 'Absorption' | 'Block' | 'Resist';
};

export type TradeItemTooltip = {
  name: string;
  desc?: string;
  icon?: string;
  qty?: number;
  quality?: number;
  weight?: number;
  armorClassLabel?: string;
  armor?: ArmorRating[];
  coverage?: string[];
  weaponDamage?: { force: number };
  weaponCategory?: string;
  intents?: { name: string; grip: 'normal' | 'gripped' | 'alt' }[];
  specialAttack?: { name: string; desc: string };
  tags?: string[];
};

export type TradeTooltipFields = {
  tooltip?: TradeItemTooltip;
  tooltip_items?: TradeItemTooltip[];
  tooltip_random?: BooleanLike;
};

const qualityLabels: Record<number, string> = {
  4: 'Fine',
  5: 'Flawless',
  6: 'Masterwork',
};

const armorGroups: ArmorRating['group'][] = ['Absorption', 'Block', 'Resist'];

// Match armor_tier_color() and colorgrade_rating_html() in the in-game examine.
const armorTierColors = ['#808080', '#c0a739', '#e3e63c', '#1a9c00', '#339dff', '#c757af'];

function ArmorRatings({ armor }: { armor: ArmorRating[] }) {
  return (
    <dl className="TradeTooltip__armor">
      {armorGroups.map((group) => {
        const ratings = armor.filter((rating) => rating.group === group);
        if (!ratings.length) {
          return null;
        }
        return (
          <div key={group}>
            <dt>{group}</dt>
            <dd>
              {ratings.map((rating) => {
                const filled = Math.max(0, Math.min(rating.max, rating.value));
                const label = `${rating.label} ${group.toLowerCase()}: tier ${rating.value} of ${rating.max}`;
                return (
                  <span key={rating.label} className="TradeTooltip__rating" title={label} style={{ color: armorTierColors[rating.value] ?? '#ff00ff' }}>
                    {rating.label}{' '}
                    <span role="img" aria-label={label}>
                      {'●'.repeat(filled)}<span className="TradeTooltip__emptyPips">{'○'.repeat(rating.max - filled)}</span>
                    </span>
                  </span>
                );
              })}
            </dd>
          </div>
        );
      })}
    </dl>
  );
}

function ItemDetails({ item }: { item: TradeItemTooltip }) {
  const subtitle = qualityLabels[item.quality ?? -1];
  const properties = [item.armorClassLabel, item.weaponCategory, ...(item.tags ?? [])].filter(Boolean);

  return (
    <div className="TradeTooltip__item">
      <div className="TradeTooltip__heading">
        <div>
          <div className="TradeTooltip__name">
            {item.name}
            {!!item.qty && item.qty > 1 && ` × ${item.qty}`}
          </div>
          {!!subtitle && <div className="TradeTooltip__subtitle">{subtitle}</div>}
        </div>
        {!!item.icon && <img className="TradeTooltip__icon" alt="" src={item.icon} />}
      </div>
      {!!item.desc && (
        <div className="TradeTooltip__description"><Icon name="scroll" mr={0.5} />{item.desc}</div>
      )}
      {!!item.weaponDamage && <div className="TradeTooltip__damage">{item.weaponDamage.force} Damage</div>}
      {!!item.intents?.length && (
        <div className="TradeTooltip__meta">
          <Icon name="award" mr={0.5} />
          {item.intents.map((intent) => intent.name.toUpperCase()).join(' · ')}
        </div>
      )}
      {!!properties.length && (
        <div className="TradeTooltip__meta"><Icon name="shield-halved" mr={0.5} />{properties.join(' · ')}</div>
      )}
      {!!item.armor?.length && <ArmorRatings armor={item.armor} />}
      {!!item.coverage?.length && (
        <div className="TradeTooltip__meta">
          <Icon name="person" mr={0.5} />
          Covers {item.coverage.join(', ')}
        </div>
      )}
      {!!item.specialAttack && (
        <div className="TradeTooltip__special">
          <Icon name="burst" mr={0.5} />
          {item.specialAttack.name} · {item.specialAttack.desc}
        </div>
      )}
      {typeof item.weight === 'number' && item.weight > 0 && (
        <div className="TradeTooltip__footer"><Icon name="weight-hanging" mr={0.5} />Weight {item.weight}</div>
      )}
    </div>
  );
}

function ItemDetailsTrigger({ name, details, random }: { name: string; details: TradeItemTooltip[]; random: boolean }) {
  const id = useId();
  const [open, setOpen] = useState(false);
  const focused = useRef(false);
  const closeTimer = useRef<ReturnType<typeof setTimeout> | undefined>(undefined);

  const show = () => {
    clearTimeout(closeTimer.current);
    setOpen(true);
  };

  const leave = () => {
    if (!focused.current) {
      clearTimeout(closeTimer.current);
      // Give the pointer time to cross the gap into a scrollable tooltip.
      closeTimer.current = setTimeout(() => setOpen(false), 120);
    }
  };

  useEffect(() => () => clearTimeout(closeTimer.current), []);

  useEffect(() => {
    if (!open) {
      return;
    }
    const dismiss = (event: Event) => {
      if (event instanceof KeyboardEvent && event.key !== 'Escape') {
        return;
      }
      if (event.type === 'scroll' && event.target instanceof Node && document.getElementById(id)?.contains(event.target)) {
        return;
      }
      if (event instanceof KeyboardEvent) {
        event.stopPropagation();
      }
      clearTimeout(closeTimer.current);
      setOpen(false);
    };
    window.addEventListener('keydown', dismiss, true);
    window.addEventListener('scroll', dismiss, true);
    return () => {
      window.removeEventListener('keydown', dismiss, true);
      window.removeEventListener('scroll', dismiss, true);
    };
  }, [open, id]);

  return (
    <Floating
      handleOpen={open}
      placement="right-start"
      contentClasses="TradeTooltip__floating"
      content={open && (
        <div id={id} role="tooltip" className="TradeTooltip" onPointerEnter={show} onPointerLeave={leave}>
          {details.length > 1 && (
            <div className="TradeTooltip__pack">
              {random ? 'One of the following items' : 'Pack contents'}
            </div>
          )}
          {details.map((item, index) => <ItemDetails key={`${item.name}:${index}`} item={item} />)}
        </div>
      )}
    >
      <button
        type="button"
        className="TradeTooltip__trigger"
        aria-describedby={open ? id : undefined}
        onPointerEnter={show}
        onPointerLeave={leave}
        onFocus={() => {
          focused.current = true;
          show();
        }}
        onBlur={() => {
          focused.current = false;
          clearTimeout(closeTimer.current);
          setOpen(false);
        }}
        onClick={(event) => {
          event.stopPropagation();
          show();
        }}
      >
        {name}
      </button>
    </Floating>
  );
}

export function TradeItemName({ name, canRead, tooltip, tooltip_items, tooltip_random }: TradeTooltipFields & {
  name: string;
  canRead: boolean;
}) {
  if (!canRead) {
    return <strong>{obscuredTradeText(name)}</strong>;
  }
  const details = tooltip_items?.length ? tooltip_items : tooltip && [tooltip];
  return details?.length
    ? <ItemDetailsTrigger name={name} details={details} random={!!tooltip_random} />
    : <strong>{name}</strong>;
}
