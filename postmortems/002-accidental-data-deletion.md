# Postmortem 002: Accidental data deletion (simulated)

**Impact:** All 1120 rows in the orders table were deleted.

**Root cause:** A DELETE statement run without a WHERE clause.

**Recovery:** Restored the latest pg_dump in a single transaction. 1120 rows came back.
The restore command took 0.22 seconds on this small dataset.

**Limitations:** Orders written after the last backup would be lost (up to 1 hour with
hourly backups). Backups are on the same disk as the database.

**Prevention:** Restrict write access, take off-host backups, use WAL archiving for
point-in-time recovery, and test restores regularly.
