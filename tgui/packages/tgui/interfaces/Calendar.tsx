import { useState } from 'react';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { DayDetail } from './Calendar/DayDetail';
import { MonthGrid } from './Calendar/MonthGrid';
import { Nav } from './Calendar/Nav';
import {
  FONT_BODY,
  INK_FAINT,
  pageStyle,
  rulerStyle,
  subtitleStyle,
  titleStyle,
} from './Calendar/parchment';
import { type CalendarData, eventsForDay } from './Calendar/shared';

const getWrapNotes = (nextYear: number, era: string): string[] => [
  'Huh. Could have sworn this was the same year.',
  'The pages turn, and the year does not.',
  'Surely the wheel must move, and yet the year remains still.',
  `In the year ${nextYear} ${era}. There is a duchy built on-`,
  `In the year ${nextYear} ${era}. In the year ${nextYear} ${era}. In the year ${nextYear} ${era}.`,
  'Ao? Where art thou, Ao? The year remains the same, but the world is not as it was.',
  "Haven't we been here before? So many familiar sights, familiar faces, hearts broken and mended, men killed and resurrected. The year is the same?",
  'What',
  'Time has folded back upon itself once more.',
];

const wrapNoteStyle = {
  textAlign: 'center' as const,
  fontStyle: 'italic' as const,
  color: INK_FAINT,
  fontSize: FONT_BODY,
  marginTop: '-4px',
  marginBottom: '8px',
};

export const Calendar = () => {
  const { act, data } = useBackend<CalendarData>();
  const {
    today_day,
    today_month,
    today_year,
    today_tenday,
    view_month,
    view_year,
    days_in_month,
    days_in_tenday,
    festival_day,
    year_name,
    months,
    events,
    wrap_count,
    era,
  } = data;

  const wrapNotes = getWrapNotes(today_year + 1, era);
  const [selectedDay, setSelectedDay] = useState<number | null>(null);

  const viewingToday = view_month === today_month && view_year === today_year;
  const currentMeta = months.find((m) => m.number === view_month);
  const monthName = currentMeta?.name ?? `Month ${view_month}`;
  const seasonLine = currentMeta
    ? `${currentMeta.common_name}, ${currentMeta.phase} ${currentMeta.season}`
    : '';
  const festivalName = currentMeta?.festival ?? null;
  const formatDay = (day: number): string =>
    day >= festival_day && festivalName ? festivalName : `${day} ${monthName}`;

  const detailDay = selectedDay ?? (viewingToday ? today_day : null);
  const detailEvents =
    detailDay !== null ? eventsForDay(events, detailDay) : [];

  const goPrev = () => {
    setSelectedDay(null);
    act('prev_month');
  };
  const goNext = () => {
    setSelectedDay(null);
    act('next_month');
  };
  const goToday = () => {
    setSelectedDay(null);
    act('today');
  };

  return (
    <Window width={760} height={640} title="Calendar" theme="parchment">
      <Window.Content scrollable>
        <div style={pageStyle}>
          <div style={titleStyle}>The Calendar of Harptos</div>
          <div style={subtitleStyle}>
            {view_year} {era}, {year_name}
          </div>
          <hr style={rulerStyle} />

          <Nav
            monthName={monthName}
            seasonLine={seasonLine}
            showReturn={!viewingToday}
            onPrev={goPrev}
            onNext={goNext}
            onReturn={goToday}
          />

          {wrap_count > 0 && (
            <div style={wrapNoteStyle}>
              {wrapNotes[Math.min(wrap_count - 1, wrapNotes.length - 1)]}
            </div>
          )}

          <MonthGrid
            events={events}
            daysInMonth={days_in_month}
            daysInTenday={days_in_tenday}
            festivalDay={festival_day}
            festivalName={festivalName}
            selectedDay={selectedDay}
            todayDay={today_day}
            todayTenday={today_tenday}
            viewingToday={viewingToday}
            onSelectDay={setSelectedDay}
          />

          <DayDetail
            formatDay={formatDay}
            year={view_year}
            era={era}
            selectedDay={detailDay}
            events={detailEvents}
          />
        </div>
      </Window.Content>
    </Window>
  );
};
