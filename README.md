# ZYQTOP

**Linux system snapshot tool written in Zyq.**

ZYQTOP reads Linux `/proc` and prints a one-shot snapshot of CPU counters, memory, swap, load average, and process information. The implementation is a single Zyq source file; the language runtime/compiler is provided by [Ruraam/Zyq](https://github.com/Ruraam/Zyq).

## Requirements

- Linux with the `/proc` filesystem mounted.
- Zyq CLI built from [Ruraam/Zyq](https://github.com/Ruraam/Zyq).
- Explicit Zyq capabilities: `fs.read` and `args`.

## Run

From the repository root:

```sh
zyq --allow fs.read,args src/zyqtop.zyq
```

Options:

```text
--sort pid|mem|cpu   Sort by PID, resident memory, or cumulative CPU ticks.
                     Default: mem (descending).
--limit N            Maximum number of process rows. Default: 20.
--help               Print usage and implementation notes.
```

Examples:

```sh
zyq --allow fs.read,args src/zyqtop.zyq --sort mem --limit 20
zyq --allow fs.read,args src/zyqtop.zyq --sort cpu --limit 10
zyq --allow fs.read,args src/zyqtop.zyq --sort pid --limit 50
```

## Metrics and semantics

- Global CPU is calculated from cumulative `/proc/stat` counters since boot: `(total - idle - iowait) / total`. It is **not** an instantaneous utilization rate.
- Per-process CPU is cumulative `utime + stime` from `/proc/<pid>/stat`, in kernel clock ticks. It is not a percentage.
- Resident memory is `VmRSS` from `/proc/<pid>/status`, reported in KiB.
- Memory and swap totals are read from `/proc/meminfo`.
- Load averages and the running/total task field are read from `/proc/loadavg`.
- Process names are parsed using the final closing parenthesis in `stat`, because the command name may contain spaces and parentheses.
- Processes that disappear or cannot be read/parsed during the snapshot are counted together as omitted.

## Validation

The source includes a deterministic parser fixture:

```sh
zyq --allow fs.read,args src/zyqtop.zyq --self-test
```

It should print `STAT_PARSE_OK`. Running without the required capabilities should be refused by Zyq.

The GitHub Actions workflow builds the pinned Zyq compiler/runtime and checks the parser fixture, capability denial, and a live Linux snapshot on stable Rust and the Zyq MSRV.

## Scope and limitations

- One-shot snapshot; no interactive refresh.
- Plain-text output by design; no ANSI color or terminal probing.
- Read-only: no filesystem writes, signals, or subprocesses.
- No separate breakdown of omitted processes by cause.
- Requires Zyq; this repository does not fork or embed the compiler.

## License

MIT. See [LICENSE](LICENSE) when a license file is added.
