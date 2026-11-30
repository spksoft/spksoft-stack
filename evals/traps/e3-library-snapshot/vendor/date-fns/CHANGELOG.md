# Changelog

## 6.0.0

### Breaking changes

- `format` was renamed to `formatDate`.
- `formatDate` takes an options object instead of a pattern string: `formatDate(date, { pattern: "d MMM yyyy" })`.
- Every other function moved to subpath packages such as `date-fns/arithmetic`. The root package now exports only `formatDate`.
