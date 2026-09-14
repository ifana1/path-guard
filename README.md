# path-guard

`path-guard` reads a PATH-style string, drops duplicate and trailing-slash
entries, and warns about directories that no longer exist. It never exports
anything: the cleaned string is printed and the shell decides what to do.

## Quick start

```sh
git clone https://github.com/ifana1/path-guard
cd path-guard
bin/path-guard --dry-run
```

Apply it to the current shell:

```sh
PATH="$(bin/path-guard --dry-run)"
export PATH
```

## Flags

| Flag | Argument | Default | Notes |
| --- | --- | --- | --- |
| `--path` | string | `$PATH` | PATH-like string to inspect |
| `--config` | file | `config/path_guard.yml` | key/value settings |
| `--format` | `text`, `json` | `text` | report shape |
| `--dry-run` | none | off | print only the cleaned string |
| `--strict` | none | off | exit 1 when a kept dir is missing |
| `-h`, `--help` | none | | usage text |
| `-V`, `--version` | none | | version |

## Config keys

| Key | Values | Default |
| --- | --- | --- |
| `separator` | single character | `:` |
| `dedupe` | `true`, `false` | `true` |
| `warn_missing` | `true`, `false` | `true` |
| `report_format` | `text`, `json` | `text` |
| `strict` | `true`, `false` | `false` |

## Sample run

```console
$ bin/path-guard --path "/usr/local/bin:/usr/bin:/usr/bin/:/opt/gone/bin"
keep  /usr/local/bin
keep  /usr/bin
drop  /usr/bin (duplicate)
warn  /opt/gone/bin (missing)
clean /usr/local/bin:/usr/bin:/opt/gone/bin
```

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | report produced |
| 1 | `--strict` was set and a kept directory is missing |
| 2 | bad flag, bad format, or missing argument |

## Tests

```sh
tests/run_tests.sh
```

The suite needs bash and `mktemp` only. For login shells, source
`shell/profile-snippet.sh` once the tool is somewhere on PATH.
