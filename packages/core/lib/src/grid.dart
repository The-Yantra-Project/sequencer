/// The week grid: 30 minute slots of 25 minutes of work plus a 5 minute break.
library;

const int slotMin = 30;
const int workMin = 25;
const int breakMin = 5;
const int slotsPerDay = 48;
const int nDays = 7;
const int nSlots = slotsPerDay * nDays;

/// First and last (exclusive) slot of the day that the legacy rules treat as
/// waking hours, 07:00 to 22:00. Used only when no slot rules are given.
const int wake = 7 * 2;
const int sleep = 22 * 2;
