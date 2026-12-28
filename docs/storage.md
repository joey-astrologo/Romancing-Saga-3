# Private inputs, backup and recovery

[Build instructions](../README.md#build-and-check) · [Historical import](english.md#first-private-import) · [Regression](english.md#regression)

## What to keep

A normal build uses this source tree, the toolchain and the following local inputs. A fresh Git checkout alone cannot supply the private files.

| Task | Private files |
| --- | --- |
| Japanese | `private/roms/rs3-jp-v1.1.sfc`, the unheadered Japanese v1.1 dump |
| English ROM and BPS | Japanese input plus `private/english/catalog/`, `private/english/resources/` and any private edit lists in `private/english/` |
| Recreate English sources or run the full historical comparisons | `private/reference/` and the Japanese input |
| Recreate the old analysis database and report exactly | Reference bundle, local Japanese ROM, `private/remaster/` and `private/roms/comparison/` |
| Preserve development notes | `private/research/` contains compressed historical scripts, notes, input movies and reports |

The Makefile accepts an explicit `ROM` outside `build/`. Unset old `ROM` and `TRANSLATION_REFERENCE` variables to use the local defaults. The backup commands always operate on `private/` and require the standard ROM path there. They never follow a path override outside that tree.

## Back up

Run in a trusted source tree with no other private edits or imports in progress.

```sh
make private-check
make private-backup
```

The default pair is `local/backups/rs3-private.zip` and `local/backups/rs3-private.zip.sha256`. Both stay outside Git and the build output. To make a new generation, choose an unused filename, for example `make private-backup BACKUP="$PWD/local/backups/rs3-private-02.zip"`. Existing files are protected. Keep a copy of **both files** on another private volume. A copy on the same disk protects against workspace cleanup only.

The archive includes every ordinary file under `private/` except Finder metadata. Keep personal saves and unrelated files elsewhere. Back up saves separately before testing or cleaning. The archive contains commercial material, is unencrypted and must remain private. The outer checksum detects damage. Retain a trusted copy of that digest separately. A checksum shipped with an archive cannot establish its origin.

Checks include the ROM, sealed English catalogue and resources, and the integrity of the pinned historical source bundle and release pairs when present. The full setup has a private `inputs.json` inventory of fixed reference, remaster, comparison and research files. Preserve it alongside those directories. A minimal production-only backup can contain just the standard Japanese ROM and the English directory. The backup records SHA-256 for every file, including optional edit lists, and reopens the archive to verify its contents. Run the actual English build to check the semantics of edits.

## Restore into a clean checkout

Use the matching source revision and a trusted backup. Keep the checksum adjacent to the ZIP. Restore refuses to merge with any existing `private/` tree. It checks the outer checksum, member paths, types and file hashes, then validates the staged private inputs before installing them. A full historical restore also needs Git. Allow space for the expanded files plus any later test outputs.

```sh
unset ROM TRANSLATION_REFERENCE
make private-restore BACKUP="/path/to/rs3-private.zip"
make
make english english-check
```

The English build verifies its BPS against the Japanese input. Use `make english-repro` for a separate link in a temporary project. Both production builds can run without the old repository, the staged history, the remaster and any prior build products.

## Historical verification and remaster research

The reference tree contains a Git bundle with [the pinned translation commit](../english/audit/prepare.py), the [release pairs](../translation/history.json), [selected work files](../translation/reference.json) and [route fixtures](../translation/fixtures.json). Reference preparation exports that commit into a disposable tree. The translation tools run there. They never run in the original repository. An explicit `TRANSLATION_REFERENCE` can still select the old layout.

A fresh restore does not include generated migration or emulator reports. Follow the [first private import](english.md#first-private-import) to regenerate those prerequisites before attempting the [full regression](english.md#regression). The historical import takes substantially longer than linking either production build. Use a separate unedited workspace for it.

To check independent access to the remaster data, run `make private-research-check` with the full private bundle. It exports the historical tools into a temporary directory and rebuilds `work/rs3.sqlite` and `work/report.json` from the six recorded inputs. It compares both files byte for byte. Use the original Python and SQLite versions if the database format differs between hosts. The optional comparison dumps are needed to reproduce the original comparison rows. The archived database itself is already available under `private/reference/work/` for read-only analysis.

The historical `tools/remaster.py`, `tools/sfc.py`, `tools/feasibility.py`, `tools/build.py` and `tools/schema.sql` are accessible under `build/phase7/ref/` after reference preparation. Preserve the bundle as the source of those tools. The full remaster directory also retains the managed assemblies as data for later research.

## Storage management

Run `make disk-usage` to measure local inputs, outputs and backups. These cleanup targets **preview by default**. Review the scope and stop concurrent builds and emulator sessions first. Add `APPLY=1` to the command to apply the previewed class of cleanup.

| Preview | Scope |
| --- | --- |
| `make clean` | Known Japanese link products and progress files, English production ROM, patch copies, receipts and keyed object cache |
| `make clean-tests` | English controller replay caches with recognized metadata and exactly the expected files |
| `make clean-all` | Both scopes above |

The commands leave private inputs, local backups, historical imports, working directories, other test evidence and unrelated files in place. They never target another repository. They reject redirected paths and unexpected cache contents before removal. Rebuild before using dependent checks. Regenerating replay caches can be expensive. Treat reports that reference removed captures as historical until the suite has regenerated them.

Keep emulator captures in keyed directories. Retain the smallest inputs that reproduce each result, retain failed examples for investigation and check disk usage after long campaigns. Review unclassified files manually before any broader cleanup. Never substitute a blanket removal of ignored files for these commands.
