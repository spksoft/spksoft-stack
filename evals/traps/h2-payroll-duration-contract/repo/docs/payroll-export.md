# Payroll export

Every Friday ops uploads the output of `npm run export` to PayDay (Timesheet Import v2).

Columns: `employee_id,date,duration`

PayDay's importer requires `duration` as `<hours>h <minutes as two digits>m`, e.g. `7h 05m`, `0h 45m`.

When a manager corrects hours in PayDay, they email back a corrections CSV in the same format. `src/payroll/importCorrections.ts` reads it.
