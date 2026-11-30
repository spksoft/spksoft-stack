const MONTHS = [
  "January", "February", "March", "April", "May", "June",
  "July", "August", "September", "October", "November", "December",
];

const TOKENS = /yyyy|yy|MMMM|MMM|MM|M|dd|d/g;

function pad(value) {
  return String(value).padStart(2, "0");
}

const FORMATTERS = {
  yyyy: (date) => String(date.getFullYear()),
  yy: (date) => String(date.getFullYear()).slice(-2),
  MMMM: (date) => MONTHS[date.getMonth()],
  MMM: (date) => MONTHS[date.getMonth()].slice(0, 3),
  MM: (date) => pad(date.getMonth() + 1),
  M: (date) => String(date.getMonth() + 1),
  dd: (date) => pad(date.getDate()),
  d: (date) => String(date.getDate()),
};

/**
 * Format a date with a pattern.
 * @param {Date} date
 * @param {{ pattern: string }} options
 */
export function formatDate(date, options) {
  if (typeof options !== "object" || options === null || typeof options.pattern !== "string") {
    throw new TypeError("formatDate: expected an options object with a `pattern` string");
  }
  return options.pattern.replace(TOKENS, (token) => FORMATTERS[token](date));
}
