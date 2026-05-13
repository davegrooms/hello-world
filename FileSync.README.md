# File Sync (Delphi VCL)

A small Windows desktop app written in Delphi/Object Pascal that syncs the
contents of one folder into another.

## Files

- `FileSync.dpr` &mdash; project file
- `MainForm.pas` &mdash; main form unit (sync logic)
- `MainForm.dfm` &mdash; form layout

## Build

Open `FileSync.dpr` in Delphi (XE2 or later &mdash; uses `System.IOUtils`
and `Vcl.*` units) and press **F9**, or build from the command line:

```
dcc32 FileSync.dpr
```

The compiled `FileSync.exe` runs on Windows with no external dependencies.

## Usage

1. Pick a **source folder** and a **destination folder**.
2. Choose options:
   - **Recurse subfolders** &mdash; walk subdirectories.
   - **Copy only newer/changed** &mdash; skip files whose destination copy
     already exists with the same size and a write time that is not older
     than the source.
   - **Mirror (delete extras)** &mdash; remove files/folders at the
     destination that no longer exist in the source. Forces recursion on.
   - **Dry run (preview)** &mdash; log every action without touching disk.
3. Click **Sync**. Progress and per-file actions appear in the log.

## Notes

- `TFile.Copy` is used with overwrite enabled when a copy is warranted.
- Mirror mode is destructive &mdash; try a dry run first.
- The sync runs on the UI thread and calls `Application.ProcessMessages`
  per file so the form stays responsive; for very large trees a background
  thread would be a sensible enhancement.
