export type MonthMeta = {
  number: number;
  name: string;
  common_name: string;
  /** Name of the festival day that follows the month, if one does. */
  festival: string | null;
  season: string;
  phase: string;
};

export type CalendarEvent = {
  id: string;
  calendar_system: string;
  month: number;
  day: number;
  duration_days: number;
  title: string;
  desc: string;
  color_tag: string;
};

export type CalendarData = {
  today_day: number;
  today_month: number;
  today_year: number;
  today_tenday: number;
  view_month: number;
  view_year: number;
  days_in_month: number;
  days_in_tenday: number;
  /** Day number a festival day carries: one past the last day of its month. */
  festival_day: number;
  year_name: string;
  months: MonthMeta[];
  events: CalendarEvent[];
  wrap_count: number;
  era: string;
};

export const MAX_BARS_PER_DAY = 3;

export const eventsForDay = (
  events: CalendarEvent[],
  day: number,
): CalendarEvent[] =>
  events.filter((e) => day >= e.day && day < e.day + e.duration_days);

export type BarSlotMap = Map<string, number>;

export const assignBarSlots = (events: CalendarEvent[]): BarSlotMap => {
  const slotByEventId: BarSlotMap = new Map();
  const sorted = [...events].sort((a, b) => {
    if (a.day !== b.day) return a.day - b.day;
    if (a.duration_days !== b.duration_days) {
      return b.duration_days - a.duration_days;
    }
    return a.id.localeCompare(b.id);
  });

  const occupancy = new Map<number, Set<number>>();
  for (const e of sorted) {
    let slot = 0;
    while (true) {
      let collides = false;
      for (let d = e.day; d < e.day + e.duration_days; d++) {
        const used = occupancy.get(d);
        if (used?.has(slot)) {
          collides = true;
          break;
        }
      }
      if (!collides) break;
      slot++;
    }
    slotByEventId.set(e.id, slot);
    for (let d = e.day; d < e.day + e.duration_days; d++) {
      let used = occupancy.get(d);
      if (!used) {
        used = new Set<number>();
        occupancy.set(d, used);
      }
      used.add(slot);
    }
  }

  return slotByEventId;
};

export const buildTendayRows = (
  daysInMonth: number,
  daysInTenday: number,
): number[][] => {
  const tendays: number[][] = [];
  const total = Math.ceil(daysInMonth / daysInTenday);
  for (let t = 0; t < total; t++) {
    const row: number[] = [];
    for (let d = 1; d <= daysInTenday; d++) {
      row.push(t * daysInTenday + d);
    }
    tendays.push(row);
  }
  return tendays;
};
