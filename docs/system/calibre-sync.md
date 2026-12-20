# Calibre sync

My Calibre library resides in `~/Library` on the `thinkpad` machine. I use
Google Drive to make the books accessible from my phone and e-readers, but
syncing Calibre's library directly doesn't work well because of its nested
directory structure. Instead, I keep a separate, flat copy in `gdrive:Books`.
The Calibre library is the one I manage, whereas the Drive copy is just a copy
that gets refreshed from the staging directory whenever the sync runs.

| Property          | Value                                      |
| :---------------- | :----------------------------------------- |
| Local library     | `~/Library`                                |
| Staging directory | `~/.cache/calibre-drive-sync/flat`         |
| Remote copy       | `gdrive:Books`                             |
| Entry point       | `calibre-drive-sync`                       |
| Transport         | [`rclone`](../glossary.md#rclone), one-way |

## Flat staging directory

Calibre stores books in deep `Author/Title (ID)/Title - Author.ext`
subdirectories. That layout suits Calibre and gets in the way when I browse the
same files from a mobile Google Drive client or an e-reader. The script
hardlinks or copies each book into one flat directory and builds a readable
filename from its metadata:

```text
Author - Series 01 - Title [short-hash].ext
```

| Filename component | Meaning                                                       |
| :----------------- | :------------------------------------------------------------ |
| Author             | Book author from Calibre metadata                             |
| Series             | Series name and series index, omitted when absent             |
| Title              | Book title from Calibre metadata                              |
| Short hash         | Hash of the book metadata that disambiguates duplicate titles |

Hardlinking keeps the staging copy from costing a second copy of every book, and
the script falls back to a plain copy when a link is not possible. A rerun
reuses files that have not changed. The short hash also lets the script detect
renamed metadata without re-uploading unchanged book data.

## Sync behavior and warnings

This behavior applies to scheduled runs and manual ones alike.

- **One-way destructive remote sync:** The final step deletes every remote file
  that is absent from the local staging directory. I treat `gdrive:Books` as
  output only. Never store files there unless they originate in `~/Library`.
- **`--dry-run` still updates local cache files:** No remote Google Drive
  changes occur, but the staging directory and
  `~/.cache/calibre-drive-sync/library.json` are rebuilt.

## Schedule and triggers

The sync runs only on `thinkpad`, where the library lives. Two triggers start
the same service. The timer bounds how stale the remote copy can become, and the
reconnection trigger avoids waiting for the next timer tick after the laptop has
been offline.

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
