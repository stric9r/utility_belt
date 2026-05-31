# Read-Only Allowed Tools Reference

Companion to `~/.claude/settings.json` — JSON can't have comments, so descriptions live here.

---

## Git (inspection only)

| Rule | Purpose |
|------|---------|
| `git log *` | Browse commit history, authors, dates |
| `git status *` | Show working tree / index state |
| `git diff *` | Show changes between commits, index, or working tree |
| `git show *` | Display a commit's metadata and diff |
| `git blame *` | Annotate each line of a file with the commit that last changed it |
| `git branch *` | List local and remote branches |
| `git remote *` | Show remote URLs and names |
| `git tag *` | List tags |
| `git stash list *` | List saved stashes |
| `git shortlog *` | Summarize commit history by author |
| `git describe *` | Find nearest tag and distance from HEAD |
| `git rev-parse *` | Resolve ref names and object hashes |
| `git ls-files *` | List tracked files in the index |
| `git submodule status *` | Show submodule commit SHAs |

---

## Filesystem Inspection

| Rule | Purpose |
|------|---------|
| `ls *` | List directory contents |
| `find *` | Search for files by name, type, size, mtime, permissions |
| `cat *` | Print file contents to stdout |
| `head *` | Show first N lines of a file |
| `tail *` | Show last N lines (or follow with `-f`) |
| `file *` | Identify file type (ELF, text, image, etc.) |
| `stat *` | Show file metadata: size, permissions, timestamps, inode |
| `readlink *` | Resolve symlink targets |
| `wc *` | Count lines, words, or bytes in a file |
| `du *` | Show disk usage of files and directories |
| `df *` | Show free/used space on mounted filesystems |
| `diff *` | Compare two files line by line |
| `md5sum *` | Compute MD5 checksum of a file |
| `sha256sum *` | Compute SHA-256 checksum of a file |
| `sha1sum *` | Compute SHA-1 checksum of a file |
| `xxd *` | Hex dump of a file |
| `od *` | Octal/hex/binary dump of a file |

---

## Text Search & Processing

| Rule | Purpose |
|------|---------|
| `grep *` | Search text with regex; recursive search with `-r` |
| `rg *` | ripgrep — fast recursive search, respects .gitignore |
| `awk *` | Pattern-action text processing and field extraction |
| `sed *` | Stream editing — filter/transform lines (⚠ also supports `-i` in-place edit) |
| `sort *` | Sort lines alphabetically or numerically |
| `uniq *` | Filter or count duplicate adjacent lines |
| `cut *` | Extract columns/fields from delimited text |
| `tr *` | Translate or delete characters |
| `strings *` | Extract printable ASCII strings from binaries |
| `jq *` | Parse, filter, and pretty-print JSON |

> **Note on `sed`:** Allowed as-is because read-only use (e.g. `sed -n '10,20p'`) is common. Be aware it can write with `-i`. Restrict to `sed -n *` if you want strict read-only.

---

## Process & System State

| Rule | Purpose |
|------|---------|
| `ps *` | List running processes and their state |
| `pgrep *` | Find process IDs by name or pattern |
| `pidof *` | Look up PID of a named program |
| `lsof *` | List open files, sockets, and network connections by process |
| `netstat *` | Show network connections, routing tables, interface stats |
| `ss *` | Socket statistics — faster modern replacement for netstat |

---

## System Information

| Rule | Purpose |
|------|---------|
| `uname *` | Kernel name, version, architecture |
| `hostname *` | System hostname |
| `id *` | Current user's UID, GID, and group memberships |
| `whoami` | Print effective username |
| `date *` | Show current date and time |
| `uptime *` | How long the system has been running, load averages |
| `env *` | Print all environment variables |
| `printenv *` | Print specific environment variable values |
| `echo *` | Print arguments to stdout (string expansion) |
| `pwd` | Print the current working directory |
| `which *` | Locate a command in PATH |
| `whereis *` | Locate binary, source, and man page for a command |
| `type *` | Show how a command name is interpreted (alias, builtin, etc.) |
| `lscpu *` | CPU architecture details (cores, sockets, NUMA) |
| `lsmem *` | Memory block info |
| `lsblk *` | List block devices (disks, partitions) |
| `lspci *` | List PCI devices (GPU, NIC, etc.) |
| `lsusb *` | List USB devices |
| `free *` | Show RAM and swap usage |
| `vmstat *` | Virtual memory, CPU, I/O statistics |
| `iostat *` | CPU and disk I/O statistics |

---

## Binary Inspection

| Rule | Purpose |
|------|---------|
| `ldd *` | List shared library dependencies of an ELF binary |
| `nm *` | List symbol table entries in object files |
| `readelf *` | Display ELF binary headers, sections, symbols |
| `objdump *` | Disassemble and inspect object/ELF files |
| `strace -p *` | Attach to a running PID and trace syscalls (read-only attach form) |

---

## Network Inspection

| Rule | Purpose |
|------|---------|
| `ip *` | Show/manage network interfaces, routes, addresses (read-only subcommands: `ip addr`, `ip route`, `ip link`) |
| `ifconfig *` | Show network interface configuration (legacy) |
| `curl *` | Make HTTP/HTTPS requests; inspect APIs and URLs |
| `wget *` | Fetch URLs; check HTTP response headers |
| `nslookup *` | Interactive or batch DNS queries |
| `dig *` | Detailed DNS lookup with full query/response output |
| `host *` | Simple DNS lookup |
| `ping *` | Test ICMP reachability to a host |
| `traceroute *` | Trace the network path to a host |

> **Note on `curl`/`wget`:** Can't enforce GET-only via glob rules. These allow any HTTP method. Use with awareness.

---

## Package & Service Inspection

| Rule | Purpose |
|------|---------|
| `dpkg *` | Query Debian package database (installed packages, file ownership) |
| `apt list *` | List available or installed APT packages |
| `rpm *` | Query RPM package database |
| `journalctl *` | View systemd journal logs |
| `dmesg *` | Read kernel ring buffer (boot messages, hardware events) |
| `systemctl status *` | Show status of a systemd service (read-only form) |

---

## Documentation & Misc

| Rule | Purpose |
|------|---------|
| `man *` | Display manual pages for commands |
| `tldr *` | Show simplified community man pages |
| `history *` | Show shell command history |