# ZYQTOP

**Linux system snapshot tool written in Zyq.**

ZYQTOP reads Linux `/proc` and prints a one-shot snapshot of CPU counters, memory, swap, load average, and process information. The implementation is a single Zyq source file; the language runtime/compiler is provided by [Ruraam/Zyq](https://github.com/Ruraam/Zyq).

## Requirements

- Linux with the `/proc` filesystem mounted.
- Zyq CLI built from [Ruraam/Zyq](https://github.com/Ruraam/Zyq) and available as `zyq` in `PATH`.
- Explicit Zyq capabilities: `fs.read` and `args` (provided by the ZYQTOP launcher).

## Install

Clone the repository and run the installer:

```sh
git clone https://github.com/Ruraam/Zyqtop.git
cd Zyqtop
./install.sh
```

By default, both `zyq` and `zyqtop` are installed in `$HOME/.local/bin`.
If Zyq is not already available, the installer downloads the official Linux
binary from [Ruraam/Zyq](https://github.com/Ruraam/Zyq), verifies its SHA-256
checksum, and installs it before installing ZYQTOP. The installer configures
Bash, Zsh, or Fish startup files so the user-local bin directory is added to
`PATH`; open a new terminal after installation.

For a system-wide installation:

```sh
sudo PREFIX=/usr/local ./install.sh
```

For another absolute prefix:

```sh
PREFIX=/opt/zyqtop ./install.sh
```

## Run

After installation, run:

```sh
zyqtop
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
zyqtop --sort mem --limit 20
zyqtop --sort cpu --limit 10
zyqtop --sort pid --limit 50
zyqtop --self-test
```

The launcher resolves the installed Zyq source, checks that the `zyq` CLI is available, and invokes it with the required `fs.read,args` capabilities. It does not embed, replace, or modify the Zyq runtime.

For development without installing, run from the repository root:

```sh
bin/zyqtop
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

The deterministic parser fixture can be run with:

```sh
zyqtop --self-test
```

It should print `STAT_PARSE_OK`. The launcher supplies the required capabilities; running the Zyq source directly without them is refused by Zyq.

The GitHub Actions workflow builds the pinned Zyq compiler/runtime and checks the parser fixture, capability denial, launcher, staged installation, and a live Linux snapshot on stable Rust and the Zyq MSRV.

## Scope and limitations

- One-shot snapshot; no interactive refresh.
- Plain-text output by design; no ANSI color or terminal probing.
- Read-only: no filesystem writes, signals, or subprocesses.
- No separate breakdown of omitted processes by cause.
- Requires Zyq; this repository does not fork or embed the compiler.

## License

MIT. See [LICENSE](LICENSE) when a license file is added.
