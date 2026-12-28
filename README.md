# sqlite

[SQLite](https://sqlite.org/), imported directly into D via [ImportC](https://dlang.org/spec/importc.html). No hand-written bindings, the real amalgamation source is parsed and used as-is.

```d
import sqlite3;

void main()
{
    sqlite3* db;
    sqlite3_open(":memory:", &db);
    scope(exit) sqlite3_close(db);

    // use sqlite's normal C API, called from D
}
```

## Requirements

None beyond dmd itself. The sqlite amalgamation (`sqlite_src/sqlite3.c`) is vendored in this package and built from source by ImportC, there's nothing to install separately.

Needs dmd built from master, not a stable release zip, see the platform notes below.

## Platform notes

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

## Why this works as a zero-wrapper package

`sqlite_src/sqlite3.c` is sqlite's own amalgamation source. ImportC parses it directly, so this package is always as current and complete as whatever sqlite version the amalgamation came from. There is nothing to keep in sync by hand: if sqlite adds a function, importing it from D needs no new binding, just the function name.

## Example

See `examples/roundtrip` for a real `CREATE TABLE` / `INSERT` / `SELECT` through sqlite's amalgamation with zero hand-written D bindings.

Part of [SAOC 2026](https://gist.github.com/niy-ati/9d2c587a818711f3fc2f59e962d50ebc), ImportC: Zero-Wrapper Integration for Real-World C Libraries.
