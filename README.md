# sqlite

Usable now. Both Milestone 2 blockers below are resolved; this package's own
`examples/roundtrip` runs a real `CREATE TABLE` / `INSERT` / `SELECT` through
sqlite's amalgamation with zero hand-written D bindings.

- **Windows:** the `cannot take address of imported symbol` failure for
  Windows API functions taken by address in a static initializer is fixed
  upstream ([dlang/dmd#24099](https://github.com/dlang/dmd/pull/24099)).
  Also needs `-P=/FIimportc_msvc_builtins.h` on the Windows side, same
  requirement sljit already has (see its README) - not yet in a stable dmd
  release, so this package needs dmd built from master, not a release zip.
- **Linux:** `__int128 not supported`, from glibc's own `linux/types.h`
  pulled in even with `-DSQLITE_DISABLE_INTRINSIC`, is fixed upstream
  ([dlang/dmd#24803](https://github.com/dlang/dmd/pull/24803), closing
  [dlang/dmd#21543](https://github.com/dlang/dmd/issues/21543)) by undef'ing
  `__SIZEOF_INT128__` for ImportC on Linux, same as already done for
  `__APPLE__`/`__ANDROID__`. Not yet in a stable dmd release, so this
  package needs dmd built from master, same as the Windows case above.

sqlite auto-enables `SQLITE_USE_SEH` under `_MSC_VER`, wrapping its WAL mmap
code in `__try`/`__except`. ImportC doesn't support that (the hardware
exception context it needs isn't preserved by the time it reaches a
catchable D exception), so this package passes `SQLITE_OMIT_SEH`, sqlite's
own documented fallback to its plain, non-SEH WAL handling. Checked that this
fallback path is actually equivalent, not just "doesn't crash": the same
amalgamation, compiled once via ImportC with this flag and once via a real
`cl.exe` build using sqlite's normal SEH path, produce byte-for-byte
identical `sqlite3_libversion()` output and the same query result for a real
create/insert/select round trip.
