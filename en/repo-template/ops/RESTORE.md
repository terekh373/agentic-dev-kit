# Project backup: what is here and how to restore

Put this next to `backup-github.ps1` in the backup folder. The folder is synced by cloud storage. Every day (or at the
next PC start) the script updates it. Check: `github\LAST_OK.txt` — the date of the last successful run; if
`BACKUP-FAILED.txt` is in the root, the run broke (the reason is inside and in `github\backup.log`).

| What | Where | How it is updated |
|---|---|---|
| A repository from the PC: code, history, branches, tags | `<repo>.git` | on every `git push` (origin's second `pushurl`) |
| A repository of cloud sessions: code, history, branches, PR heads | `<repo>.git` (mirror) | the script, once a day |
| Issues (the bus), comments, PRs, reviews, labels, releases, workflows, secret names, Actions variables | `github\<repo>\*.jsonl` | the script, once a day |

Not in the backup: secret values (password manager), hosting settings (`docs/DEPLOY.md`), GitHub 2FA codes and the
cloud recovery key (keep them off the PC and not in the cloud), files outside git.

## Restore a working folder
```powershell
git clone <backup folder>\<repo>.git C:\work\<repo>
```

## Roll back a force push or a deleted branch
Every `*.git` has a ref log without expiry:
```powershell
git -C <backup folder>\<repo>.git reflog show <branch>
git -C <backup folder>\<repo>.git branch restore/<branch> <branch>@{1}
```

## GitHub is unavailable or the account is lost — moving
1. Create empty private repositories on the new host.
2. `git -C <backup folder>\<repo>.git push --mirror <new URL>` (a mirror with `refs/pull/*` may be rejected — then
   `push --all` and `push --tags`).
3. In the working folders: `git remote set-url origin <new URL>` and reconfigure `pushurl`
   (`git config --get-regexp remote.origin`).
4. The bus and decisions: `github\<repo>\issues.jsonl` + `issue-comments.jsonl`.
5. Secrets — anew from the password manager using the list in `actions-secret-names.jsonl`; hosting — connect it to
   the new repository.

## Managing the Task Scheduler task
```powershell
Get-ScheduledTask -TaskName '<Project> GitHub backup' | Get-ScheduledTaskInfo
Start-ScheduledTask -TaskName '<Project> GitHub backup'
```
