# System resource monitor

View CPU, memory, disk capacity and a short process list in a terminal. The two implementations use different operating system counters.

| Measurement | Windows PowerShell | Linux Bash |
|---|---|---|
| CPU | Total processor time counter | Two /proc/stat samples, treating idle and I/O wait as nonbusy |
| Memory | Visible physical memory minus free memory | Used and total from free |
| Disk | C drive | Root filesystem |
| Process ranking | Accumulated CPU seconds | Lifetime average CPU percentage from ps |

## Run locally

On Windows run `.\monitor.ps1` in PowerShell. The CPU display requires an accessible English-language performance counter. On Linux use `bash monitor.sh` with procps, awk, coreutils and clear available. Run `bash monitor.sh --once` for one Linux sample. The first CPU measurement takes about two seconds.

Press Ctrl+C to stop continuous updates. Each loop includes a two-second delay plus collection time. Check the process ranking separately from the current system CPU reading because the time windows differ.

Only the two monitor scripts are required. The log and activity generation files are unrelated to live measurement.
