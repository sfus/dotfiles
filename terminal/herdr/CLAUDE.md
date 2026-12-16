# herdr config

`create_symlink.sh` links `config.toml` to `~/.config/herdr/config.toml`.

## How the file is built

It is `herdr --default-config` output (currently herdr 0.7.4) used verbatim as the
base, with our own values written on top of it as active lines. Two consequences:

- Every option herdr supports is documented right here, and each one's stock default
  is visible on the commented line above ours.
- `diff <(herdr --default-config) config.toml` is the complete list of what we changed.

## Editing rules

- Put each of our values **directly under** the commented default line it overrides.
  Never place it somewhere else; the link to the default it replaces is what makes
  the file readable.
- Leave options delegated to herdr's default commented out. Do not delete them.
- **Do not write comments explaining how or why a value deviates from the default.**
  The value sits right under its default, so the deviation is already visible line by
  line, and the diff above enumerates all of it.
- **Do write a comment for entries the default config has no equivalent for.**
  A `[[keys.command]]` shell or plugin binding, or a custom sidebar row fed by
  externally pushed metadata, gives no clue about what it does from its command
  string alone.
- Keep `[ui]` scalar keys **before** any table header such as `[ui.sidebar.spaces]`.
  Once a header is active, every key that follows belongs to that table.
- After editing, confirm the file still parses as TOML:
  `python3 -c "import tomllib;tomllib.load(open('config.toml','rb'))"`

## Plugins

Our own herdr plugins live under `plugins/`, one directory per plugin with its
`herdr-plugin.toml`. `create_symlink.sh` registers each with `herdr plugin link`
(re-linking is harmless; it overwrites the same registry entry).

- `workspace-history`: on `workspace.focused`, puts the workspace id at the top of
  `~/.local/state/herdr-workspace-history/<session>`, which
  `script/herdr-workspace-picker` sorts by.

herdr copies the manifest into `~/.config/herdr/plugins.json` at link time and reads
only that copy when it runs a hook. After editing `herdr-plugin.toml`, run
`herdr plugin link` again; no herdr restart is needed. Scripts the manifest points at
take effect on their next run.

Plugins from GitHub are installed by hand, pinned to a release;
`create_symlink.sh` does not install them. `config.toml` binds keys to these:

- `herdr plugin install rmarganti/herdr-pluck --ref v0.3.2`: copies or opens what
  is on screen by a hint. Downloads a prebuilt binary.
- `herdr plugin install youguanxinqing/herdr-flash --ref v0.4.1`: searches the
  visible text and yanks a selection. It has no prebuilt binary, so installing and
  updating it need `cargo` on PATH.

## On a herdr upgrade

Diff the new `herdr --default-config` output against this file and fold in the
options that were added upstream. The version this file was built from is recorded
in the header comment.
