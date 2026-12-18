import type { CSSProperties } from 'react';

import { FONT_BODY, INK, INK_FAINT, SERIF } from './parchment';
import {
  dashedHeaderStyle,
  detailPanelStyle,
  emptyHintStyle,
} from './parchment_calendar';
import type { CalendarEvent } from './shared';

const eventTitleStyle = (color: string): CSSProperties => ({
  fontFamily: SERIF,
  fontWeight: 'bold',
  fontSize: FONT_BODY,
  color: color || INK,
  marginBottom: '2px',
});

const eventDescStyle: CSSProperties = {
  fontSize: FONT_BODY,
  color: INK,
  marginBottom: '6px',
  lineHeight: 1.45,
};

const splitParagraphs = (text: string): string[] =>
  text
    .split(/\n{2,}/)
    .map((p) => p.trim())
    .filter((p) => p.length > 0);

const eventSpanStyle: CSSProperties = {
  fontSize: FONT_BODY,
  color: INK_FAINT,
};

const eventRowStyle: CSSProperties = {
  marginBottom: '10px',
};

type DayDetailProps = {
  /** A day of the shown month as it is said: "11 Nightal", or the festival day's name. */
  formatDay: (day: number) => string;
  year: number;
  era: string;
  selectedDay: number | null;
  events: CalendarEvent[];
};

export const DayDetail = (props: DayDetailProps) => {
  const { formatDay, year, era, selectedDay, events } = props;
  return (
    <div style={detailPanelStyle}>
      {selectedDay === null ? (
        <div style={emptyHintStyle}>Click a day to see its festivals.</div>
      ) : (
        <>
          <div style={dashedHeaderStyle}>
            {formatDay(selectedDay)}, {year} {era}
          </div>
          {events.length === 0 ? (
            <div style={emptyHintStyle}>No events on this date.</div>
          ) : (
            events.map((e) => (
              <div key={e.id} style={eventRowStyle}>
                <div style={eventTitleStyle(e.color_tag)}>{e.title}</div>
                {e.desc &&
                  splitParagraphs(e.desc).map((para, i) => (
                    <div key={i} style={eventDescStyle}>
                      {para}
                    </div>
                  ))}
                {e.duration_days > 1 && (
                  <div style={eventSpanStyle}>
                    {formatDay(e.day)}
                    {' - '}
                    {formatDay(e.day + e.duration_days - 1)}
                  </div>
                )}
              </div>
            ))
          )}
        </>
      )}
    </div>
  );
};
