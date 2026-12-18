// Phobias window of the Character Creator: a picker of fears grouped by category,
// then one card per chosen phobia with its reactions, emotes, cooldown and change over time.

import { useState } from 'react';
import { Icon } from 'tgui-core/components';

import { Btn, Ornament, Tip } from './CharacterCreator';
import type { CharacterCreatorStrings } from './CharacterCreator.i18n';

type Booleanish = boolean | number;

type PhobiaSource = {
  id: string;
  name: string;
  desc: string;
  category: string;
  /** Sight triggers can fire for this fear. */
  sight: Booleanish;
  /** The fear can be examined. */
  examine: Booleanish;
  /** The fear has trigger words. */
  hearing: Booleanish;
  /** The fear can turn into a Philia. */
  philia: Booleanish;
};
type PhobiaReaction = {
  id: string;
  name: string;
  desc: string;
  /** Trigger bitmasks. */
  allowed: number;
  defaults: number;
  /** Stuns or knocks out. */
  hard: Booleanish;
  /** 0 flavour, 1 mild, 2 strong, 3 severe. */
  severity: number;
};
export type PhobiaCatalog = {
  categories: { id: string; name: string }[];
  sources: PhobiaSource[];
  reactions: PhobiaReaction[];
  emotes: { key: string; name: string }[];
  triggers: { sight: number; examine: number; hearing: number };
  max: number;
  max_emotes: number;
  custom_max: number;
  cooldown_min: number;
  cooldown_max: number;
  cooldown_default: number;
  points_min: number;
  points_max: number;
  /** Quirk points by reaction severity. */
  severity_points: number[];
  progress_steps: number;
  /** Seconds between progression rolls. */
  progress_cooldown: number;
};
type PhobiaEntry = {
  source: string;
  /** Reaction id to trigger bitmask; an empty list when no reaction is on. */
  reactions: Record<string, number> | [];
  emotes: string[];
  custom: string;
  cooldown: number;
  /** This phobia's own score, before the total is clamped. */
  points: number;
  progression: Booleanish;
  philia: Booleanish;
};
export type PhobiaData = {
  entries: PhobiaEntry[];
  /** Total from all phobias. */
  points: number;
  balance: number;
};

type Trigger = 'sight' | 'examine' | 'hearing';
const TRIGGERS: Trigger[] = ['sight', 'examine', 'hearing'];
const COOLDOWN_STEP = 5;

/** Puts values into a string with {name} slots. */
const fill = (template: string, values: Record<string, number>) =>
  template.replace(/\{(\w+)\}/g, (slot, name: string) =>
    name in values ? String(values[name]) : slot,
  );

const clamp = (value: number, min: number, max: number) =>
  Math.min(max, Math.max(min, value));

const pointLabel = (points: number) =>
  points > 0 ? `+${points}` : `${points}`;

/** A field saved on Enter or when it loses focus. The parent remounts it (key) when the saved value changes. */
const CommitInput = (props: {
  value: string;
  className: string;
  number?: boolean;
  maxLength?: number;
  placeholder?: string;
  normalize: (text: string) => string;
  onSave: (text: string) => void;
}) => {
  const [draft, setDraft] = useState(props.value);
  const save = () => {
    const next = props.normalize(draft);
    setDraft(next);
    if (next !== props.value) {
      props.onSave(next);
    }
  };
  return (
    <input
      className={props.className}
      type={props.number ? 'number' : 'text'}
      value={draft}
      maxLength={props.maxLength}
      placeholder={props.placeholder}
      onChange={(event) => setDraft(event.target.value)}
      onBlur={save}
      onKeyDown={(event) => {
        if (event.key === 'Enter') {
          event.currentTarget.blur();
        }
      }}
    />
  );
};

export const PhobiasPanel = (props: {
  catalog: PhobiaCatalog;
  data: PhobiaData | undefined;
  labels: CharacterCreatorStrings;
  onAct: (params: Record<string, string | number>) => void;
}) => {
  const { catalog, onAct } = props;
  const L = props.labels;
  const entries = props.data?.entries || [];
  // undefined shows the first card; null keeps every card folded.
  const [open, setOpen] = useState<string | null | undefined>(undefined);
  const openSource = open === undefined ? entries[0]?.source : open;

  const sourceById: Record<string, PhobiaSource> = {};
  for (const source of catalog.sources) {
    sourceById[source.id] = source;
  }
  const chosen = new Set(entries.map((entry) => entry.source));
  const full = entries.length >= catalog.max;
  // Only reactions that fire on their own count towards the score.
  const scoringBits = catalog.triggers.sight | catalog.triggers.hearing;

  const sourceName = (source: PhobiaSource) =>
    L.phobiaSourceNames[source.id] || source.name;
  const sourceDesc = (source: PhobiaSource) =>
    L.phobiaSourceDescs[source.id] || source.desc;
  const reactionName = (reaction: PhobiaReaction) =>
    L.phobiaReactionNames[reaction.id] || reaction.name;
  const reactionDesc = (reaction: PhobiaReaction) =>
    L.phobiaReactionDescs[reaction.id] || reaction.desc;
  const masksOf = (entry: PhobiaEntry): Record<string, number> =>
    Array.isArray(entry.reactions) ? {} : entry.reactions;

  const addSource = (source: string) => {
    onAct({ op: 'add', source });
    setOpen(source);
  };

  const sourceChip = (source: PhobiaSource) => {
    const isChosen = chosen.has(source.id);
    const blocked = !isChosen && full;
    const desc = sourceDesc(source);
    return (
      <Tip
        key={source.id}
        className={`cc-pho-src ${isChosen ? 'chosen' : ''} ${blocked ? 'disabled' : ''}`}
        title={sourceName(source)}
        body={
          <>
            {desc ? <div>{desc}</div> : null}
            {source.hearing ? (
              <div>
                <Icon name="ear-listen" /> {L.phobiaHearing}
              </div>
            ) : null}
            <div className="cc-muted">
              {isChosen
                ? L.phobiaChipRemove
                : blocked
                  ? fill(L.phobiaFull, { max: catalog.max })
                  : L.phobiaAdd}
            </div>
          </>
        }
        onClick={
          isChosen
            ? () => onAct({ op: 'remove', source: source.id })
            : blocked
              ? undefined
              : () => addSource(source.id)
        }
      >
        <Icon name={isChosen ? 'check' : 'plus'} />
        {sourceName(source)}
        {source.hearing ? (
          <Icon className="cc-pho-ear" name="ear-listen" />
        ) : null}
      </Tip>
    );
  };

  const reactionRow = (
    entry: PhobiaEntry,
    source: PhobiaSource | undefined,
  ) => {
    const masks = masksOf(entry);
    return (reaction: PhobiaReaction) => {
      const mask = masks[reaction.id] || 0;
      const usableBit = (trigger: Trigger) =>
        !!(reaction.allowed & catalog.triggers[trigger]) && !!source?.[trigger];
      // Turning a reaction on uses its default triggers this source can fire, or any it can.
      let usable = 0;
      for (const trigger of TRIGGERS) {
        if (usableBit(trigger)) {
          usable |= catalog.triggers[trigger];
        }
      }
      const send = (triggers: number) =>
        onAct({
          op: 'reaction',
          source: entry.source,
          reaction: reaction.id,
          triggers,
        });
      const name = reactionName(reaction);
      const tierPoints = catalog.severity_points[reaction.severity] || 0;
      return (
        <div key={reaction.id} className={`cc-pho-react ${mask ? 'on' : ''}`}>
          <Btn
            className={`cc-pho-power ${mask ? 'on' : ''}`}
            icon="power-off"
            title={mask ? L.phobiaTurnOff : L.phobiaTurnOn}
            disabled={!mask && !usable}
            onClick={() =>
              send(mask ? 0 : reaction.defaults & usable || usable)
            }
          />
          <Tip
            className="cc-pho-react-name"
            title={name}
            body={reactionDesc(reaction)}
          >
            {name}
          </Tip>
          {reaction.hard ? (
            <Tip className="cc-pho-warn" title={name} body={L.phobiaHard}>
              <Icon name="triangle-exclamation" />
            </Tip>
          ) : null}
          <span className="cc-grow" />
          <span
            className={`cc-pho-tier sev-${reaction.severity} ${mask & scoringBits ? 'scoring' : ''}`}
          >
            {L.phobiaTiers[reaction.severity] || ''} {pointLabel(tierPoints)}
          </span>
          <span className="cc-pho-trigs">
            {TRIGGERS.map((trigger) => {
              const bit = catalog.triggers[trigger];
              return (
                <Btn
                  key={trigger}
                  className={`cc-pho-tbtn ${mask & bit ? 'on' : ''}`}
                  title={L.phobiaTriggerHints[trigger]}
                  disabled={!usableBit(trigger)}
                  onClick={() => send(mask ^ bit)}
                >
                  {L.phobiaTriggers[trigger]}
                </Btn>
              );
            })}
          </span>
        </div>
      );
    };
  };

  const toggle = (
    on: boolean,
    disabled: boolean,
    label: string,
    onClick: () => void,
  ) => (
    <div className={`cc-pho-toggle ${disabled ? 'off' : ''}`}>
      <Btn
        className={`cc-pho-power ${on ? 'on' : ''}`}
        icon="power-off"
        title={on ? L.phobiaTurnOff : L.phobiaTurnOnPlain}
        disabled={disabled}
        onClick={onClick}
      />
      <span className={on ? '' : 'cc-muted'}>{label}</span>
    </div>
  );

  const card = (entry: PhobiaEntry) => {
    const source = sourceById[entry.source];
    const name = source ? sourceName(source) : entry.source;
    const isOpen = openSource === entry.source;
    const active = Object.values(masksOf(entry)).filter(Boolean).length;
    const emotesFull = entry.emotes.length >= catalog.max_emotes;
    const progression = !!entry.progression;
    const cooldownSave = (seconds: number) =>
      onAct({ op: 'cooldown', source: entry.source, seconds });
    return (
      <div key={entry.source} className={`cc-pho-card ${isOpen ? 'open' : ''}`}>
        <div className="cc-pho-card-head">
          <div
            className="cc-pho-card-toggle"
            onClick={() => setOpen(isOpen ? null : entry.source)}
          >
            <Icon name={isOpen ? 'chevron-down' : 'chevron-right'} />
            <span className="cc-grow">{name}</span>
            <span className={active ? 'cc-muted' : 'cc-pros-neg'}>
              {L.phobiaReactions}: {active}
            </span>
            <span
              className={`cc-pros-points ${entry.points > 0 ? 'gives' : ''}`}
              title={L.phobiaEntryPointsHint}
            >
              {pointLabel(entry.points || 0)}
            </span>
          </div>
          <Btn
            className="square danger cc-pho-remove"
            icon="xmark"
            title={L.phobiaRemove}
            onClick={() => onAct({ op: 'remove', source: entry.source })}
          />
        </div>
        {isOpen ? (
          <div className="cc-pho-card-body">
            <div className="cc-pros-subtitle">{L.phobiaReactions}</div>
            <div className="cc-pho-note">{L.phobiaReactionsHint}</div>
            {active ? null : (
              <div className="cc-pho-note cc-pros-neg">
                {L.phobiaNoReactions}
              </div>
            )}
            <div className="cc-pho-reactions">
              {catalog.reactions.map(reactionRow(entry, source))}
            </div>

            <div className="cc-pros-subtitle">{L.phobiaEmotes}</div>
            <div className="cc-pho-note">
              {fill(L.phobiaEmotesHint, { max: catalog.max_emotes })}
            </div>
            <div className="cc-pho-emotes">
              {catalog.emotes.map((emote) => {
                const on = entry.emotes.includes(emote.key);
                return (
                  <Btn
                    key={emote.key}
                    className={`cc-pho-chip ${on ? 'selected' : ''}`}
                    disabled={!on && emotesFull}
                    onClick={() =>
                      onAct({
                        op: 'emote',
                        source: entry.source,
                        emote: emote.key,
                        on: on ? 0 : 1,
                      })
                    }
                  >
                    {L.phobiaEmoteNames[emote.key] || emote.name}
                  </Btn>
                );
              })}
            </div>
            <div className="cc-pho-label">{L.phobiaCustom}</div>
            <CommitInput
              key={`${entry.source}:${entry.custom}`}
              className="cc-se-line"
              value={entry.custom || ''}
              maxLength={catalog.custom_max}
              placeholder={L.phobiaCustomPlaceholder}
              normalize={(value) => value.trim().slice(0, catalog.custom_max)}
              onSave={(value) =>
                onAct({ op: 'custom', source: entry.source, text: value })
              }
            />
            <div className="cc-pho-note">
              {fill(L.phobiaCustomHint, { max: catalog.custom_max })}
            </div>

            <div className="cc-pros-subtitle">{L.phobiaCooldown}</div>
            <div className="cc-pho-cooldown">
              <Btn
                className="square cc-pho-step"
                icon="minus"
                disabled={entry.cooldown <= catalog.cooldown_min}
                onClick={() =>
                  cooldownSave(
                    clamp(
                      entry.cooldown - COOLDOWN_STEP,
                      catalog.cooldown_min,
                      catalog.cooldown_max,
                    ),
                  )
                }
              />
              <CommitInput
                key={`${entry.source}:${entry.cooldown}`}
                className="cc-se-line cc-pho-num"
                number
                value={String(entry.cooldown)}
                normalize={(value) => {
                  const parsed = Math.round(Number(value));
                  return value.trim() && Number.isFinite(parsed)
                    ? String(
                        clamp(
                          parsed,
                          catalog.cooldown_min,
                          catalog.cooldown_max,
                        ),
                      )
                    : String(entry.cooldown);
                }}
                onSave={(value) => cooldownSave(Number(value))}
              />
              <Btn
                className="square cc-pho-step"
                icon="plus"
                disabled={entry.cooldown >= catalog.cooldown_max}
                onClick={() =>
                  cooldownSave(
                    clamp(
                      entry.cooldown + COOLDOWN_STEP,
                      catalog.cooldown_min,
                      catalog.cooldown_max,
                    ),
                  )
                }
              />
              <span className="cc-muted">
                {`${L.phobiaSeconds} (${catalog.cooldown_min}-${catalog.cooldown_max})`}
              </span>
            </div>
            <div className="cc-pho-note">{L.phobiaCooldownHint}</div>

            <div className="cc-pros-subtitle">{L.phobiaChange}</div>
            {toggle(progression, false, L.phobiaProgression, () =>
              onAct({
                op: 'progression',
                source: entry.source,
                on: progression ? 0 : 1,
              }),
            )}
            <div className="cc-pho-note">
              {fill(L.phobiaProgressionHint, {
                steps: catalog.progress_steps,
                minutes: Math.round((catalog.progress_cooldown / 60) * 10) / 10,
              })}
            </div>
            {source?.philia ? (
              <>
                {toggle(
                  !!entry.philia,
                  !progression && !entry.philia,
                  L.phobiaPhilia,
                  () =>
                    onAct({
                      op: 'philia',
                      source: entry.source,
                      on: entry.philia ? 0 : 1,
                    }),
                )}
                <div className="cc-pho-note">{L.phobiaPhiliaHint}</div>
                {progression ? null : (
                  <div className="cc-pho-note cc-pros-neg">
                    {L.phobiaPhiliaNeeds}
                  </div>
                )}
              </>
            ) : null}
          </div>
        ) : null}
      </div>
    );
  };

  const total = props.data?.points ?? 0;
  const balance = props.data?.balance ?? 0;
  return (
    <div className="cc-pho">
      <div className="cc-pho-intro">{L.phobiaIntro}</div>
      <div className="cc-pho-note">
        {fill(L.phobiaPointsRule, {
          mild: catalog.severity_points[1] || 0,
          strong: catalog.severity_points[2] || 0,
          severe: catalog.severity_points[3] || 0,
          min: catalog.points_min,
          max: catalog.points_max,
        })}
      </div>
      <div className="cc-pho-numbers">
        <span>
          {L.phobiaPointsNow}:{' '}
          <b>
            {pointLabel(total)} / {catalog.points_max}
          </b>
        </span>
        <span>
          {L.quirkBalance}:{' '}
          <b className={balance < 0 ? 'cc-pros-neg' : ''}>{balance}</b>
        </span>
        <span>
          {L.phobiaChosen}:{' '}
          <b>
            {entries.length} / {catalog.max}
          </b>
        </span>
      </div>

      <Ornament>{L.phobiaPick}</Ornament>
      {catalog.categories.map((category) => {
        const sources = catalog.sources.filter(
          (source) => source.category === category.id,
        );
        if (!sources.length) {
          return null;
        }
        return (
          <div className="cc-pho-cat" key={category.id}>
            <div className="cc-pros-group-title">
              {L.phobiaCategoryNames[category.id] || category.name}
            </div>
            <div className="cc-pho-srcs">{sources.map(sourceChip)}</div>
          </div>
        );
      })}

      <Ornament>{L.phobiaMine}</Ornament>
      {entries.length ? (
        entries.map(card)
      ) : (
        <div className="cc-hint">{L.phobiaNone}</div>
      )}
    </div>
  );
};
