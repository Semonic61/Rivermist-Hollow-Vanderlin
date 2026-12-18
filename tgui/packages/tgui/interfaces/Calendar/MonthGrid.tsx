import type { CSSProperties } from 'react';
import { DayCell } from './DayCell';
import { INK_SOFT } from './parchment';
import { AMBER_TINT_SOFT } from './parchment_calendar';
import {
  assignBarSlots,
  buildTendayRows,
  type CalendarEvent,
  eventsForDay,
  MAX_BARS_PER_DAY,
} from './shared';

const rowStyle = (columns: number, isCurrent: boolean): CSSProperties => ({
  position: 'relative',
  display: 'grid',
  gridTemplateColumns: `repeat(${columns}, 1fr)`,
  gap: '2px',
  marginBottom: '2px',
  padding: '2px',
  border: isCurrent ? `1px solid ${INK_SOFT}` : '1px solid transparent',
  borderRadius: '2px',
  background: isCurrent ? AMBER_TINT_SOFT : 'transparent',
});

type MonthGridProps = {
  events: CalendarEvent[];
  daysInMonth: number;
  daysInTenday: number;
  /** Day number of the festival day after the month. */
  festivalDay: number;
  /** Name of that festival day, or null when the month has none. */
  festivalName: string | null;
  selectedDay: number | null;
  todayDay: number;
  todayTenday: number;
  viewingToday: boolean;
  onSelectDay: (day: number) => void;
};

export const MonthGrid = (props: MonthGridProps) => {
  const {
    events,
    daysInMonth,
    daysInTenday,
    festivalDay,
    festivalName,
    selectedDay,
    todayDay,
    todayTenday,
    viewingToday,
    onSelectDay,
  } = props;

  const slotByEventId = assignBarSlots(events);
  const tendays = buildTendayRows(daysInMonth, daysInTenday);

  const renderDay = (day: number, label?: string) => {
    const dayEvents = eventsForDay(events, day);
    const slotted = dayEvents
      .map((e) => ({ event: e, slot: slotByEventId.get(e.id) ?? 0 }))
      .sort((a, b) => a.slot - b.slot);
    const visible = slotted.slice(0, MAX_BARS_PER_DAY);
    const overflow = slotted.length - visible.length;
    return (
      <DayCell
        key={day}
        day={day}
        label={label}
        isToday={viewingToday && day === todayDay}
        isSelected={selectedDay === day}
        events={dayEvents}
        visible={visible}
        overflow={overflow}
        onClick={() => onSelectDay(day)}
      />
    );
  };

  return (
    <>
      {tendays.map((row, tendayIndex) => {
        const isCurrent = viewingToday && tendayIndex + 1 === todayTenday;
        return (
          <div key={tendayIndex} style={rowStyle(daysInTenday, isCurrent)}>
            {row.map((day) => renderDay(day))}
          </div>
        );
      })}
      {festivalName && (
        <div style={rowStyle(1, viewingToday && todayDay === festivalDay)}>
          {renderDay(festivalDay, festivalName)}
        </div>
      )}
    </>
  );
};
