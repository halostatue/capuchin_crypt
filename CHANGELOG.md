# `capuchin_crypt` Changelog

## 2.0.0 / 2026-12-15

All `capuchin_crypt` operations are atomic. For Erlang/OTP 28.4 or higher, the
atomic behaviour is native; older versions without `persistent_term:put_new/2`
use `global:trans`. The use of `global:trans` may result in a small
performance hit for write operations on those OTP versions. The JavaScript FFI
implementation is atomic under any single-threaded runtime.

- Removed `get_default`. Use `get(key) |> result.unwrap(or: default)` instead.

- `put` no longer returns the stored value.

- `put_new` no longer returns the stored or existing value, but `Ok(Nil)` when
  the value is stored, or `Error(Nil)` if a value already exists.

## 1.0.0 / 2026-04-24

- Initial release.
