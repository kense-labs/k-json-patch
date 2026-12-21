# `json_patch` API

Namespace: `json_patch`

## Public Functions

- `valid(text: const u8[:]) -> bool` — Returns `true` if `text` is valid JSON.
- `resolve_pointer(text: const u8[:], pointer: const u8[:]) -> i64, i64` — Resolves RFC 6901 JSON Pointer `pointer` in `text`, returning byte span `(lo, hi)` or `(-1, -1)`.
- `pointer_diagnostic(text: const u8[:], p: const u8[:]) -> u8[>..]` — Returns `""` if resolvable, otherwise an error message.
- `patch_diagnostic(text: const u8[:], path: const u8[:], value: const u8[:]) -> u8[>..]` — Validates both `value` and `path` in `text`.
- `apply_patch(text: const u8[:], path: const u8[:], value: const u8[:], out: u8[>..]&) -> bool` — Replaces the JSON value at `path` with `value`, appending the result to `out`.
- `replace_patch(text: const u8[:], path: const u8[:], value: const u8[:], out: u8[>..]&) -> bool` — Explicit alias for `apply_patch` (RFC 6902 `replace`).
- `test_patch(text: const u8[:], path: const u8[:], expected: const u8[:]) -> bool` — RFC 6902 `test`: checks whether the value at `path` equals `expected`.
- `copy_patch(text: const u8[:], from_path: const u8[:], to_path: const u8[:], out: u8[>..]&) -> bool` — RFC 6902 `copy`: copies the value at `from_path` to `to_path`, appending the result to `out`.
- `remove_patch(text: const u8[:], path: const u8[:], out: u8[>..]&) -> bool` — RFC 6902 `remove`: removes the object member or array element at `path`, appending the result to `out`.
