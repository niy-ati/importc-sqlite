import sq = sqlite3;
import core.stdc.stdio : printf;

void main()
{
    sq.sqlite3* db;
    int rc = sq.sqlite3_open(":memory:", &db);
    assert(rc == sq.SQLITE_OK, "sqlite3_open() failed");

    rc = sq.sqlite3_exec(db, "CREATE TABLE t(x INTEGER); INSERT INTO t VALUES (42);", null, null, null);
    assert(rc == sq.SQLITE_OK, "sqlite3_exec() failed");

    sq.sqlite3_stmt* stmt;
    sq.sqlite3_prepare_v2(db, "SELECT x FROM t", -1, &stmt, null);
    rc = sq.sqlite3_step(stmt);
    assert(rc == sq.SQLITE_ROW, "sqlite3_step() did not return a row");

    int result = sq.sqlite3_column_int(stmt, 0);
    assert(result == 42, "round-trip value mismatch");

    sq.sqlite3_finalize(stmt);
    sq.sqlite3_close(db);

    printf("sqlite %s\n", sq.sqlite3_libversion());
    printf("SQLITE ZERO-WRAPPER ROUNDTRIP PASSED\n");
}
