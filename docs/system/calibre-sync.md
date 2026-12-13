# Calibre sync

The Calibre library reaches Google Drive through an intermediate copy. Calibre's
nested layout is a poor transfer format, so the sync flattens the library into a
staging directory and then makes the remote copy match it. The remote copy is a
derived artifact. Every run rewrites it from the staging directory, and it keeps
no state of its own. The sync runs only on `thinkpad`.

| Property          | Value                                      |
| :---------------- | :----------------------------------------- |
| Local library     | `~/Library`                                |
| Staging directory | `~/.cache/calibre-drive-sync/flat`         |
| Remote copy       | `gdrive:Books`                             |
| Entry point       | `calibre-drive-sync`                       |
| Transport         | [`rclone`](../glossary.md#rclone), one-way |

## Flat staging directory

Calibre stores books in deep `Author/Title (ID)/Title - Author.ext`
subdirectories. To make browsing easier on mobile Google Drive clients and
e-readers, the script hardlinks or copies each book into one flat directory and
builds a readable filename from its metadata:

```text
Author - Series 01 - Title [short-hash].ext
```

| Filename component | Meaning                                                       |
| :----------------- | :------------------------------------------------------------ |
| Author             | Book author from Calibre metadata                             |
| Series             | Series name and series index, omitted when absent             |
| Title              | Book title from Calibre metadata                              |
| Short hash         | Hash of the book metadata that disambiguates duplicate titles |

The hash also lets the script detect renamed metadata without re-uploading
unchanged book data.

## Sync behavior and warnings

This behavior applies to scheduled runs and manual ones alike.

- **One-way destructive remote sync:** The final step deletes every remote file
  that is absent from the local staging directory. Never store files in
  `gdrive:Books` unless they originate in `~/Library`.
- **`--dry-run` still updates local cache files:** No remote Google Drive
  changes occur, but the staging directory and
  `~/.cache/calibre-drive-sync/library.json` are rebuilt.

## Schedule and manual commands

Two triggers start the same service. The timer bounds how stale the remote copy
can become. The reconnection trigger avoids waiting for the next timer tick
after the laptop has been offline.

| Trigger      | Unit                          | Condition      |
| :----------- | :---------------------------- | :------------- |
| Timer        | `calibre-sync.timer`          | Every 30 min   |
| Reconnection | `calibre-sync-netmon.service` | Sequence below |

After a reconnection, the trigger waits 10 seconds and keeps at least 2 minutes
between runs. It then proceeds in order:

1. NetworkManager reports a full connection.
2. The settling delay elapses.
3. The trigger is skipped if a sync is running or the spacing hasn't elapsed.
4. Connectivity is re-checked.
5. The sync service is started.

To trigger or test a sync manually:

```bash
# Full sync to gdrive:Books
calibre-drive-sync

# Rebuild local staging and preview what rclone would upload/delete
calibre-drive-sync --dry-run

# Check timer and recent sync logs
systemctl --user status calibre-sync.timer
journalctl --user -u calibre-sync.service -n 50
```
