# Candidates: LibKa0s v1.150.0 -> v1.151.1

Read from the library's `CHANGELOG.md` blocks v1.151.0 and v1.151.1 and the `Since` markers of the two moved majors.

## Delivered by the copy alone

- Every `dialogControl = "EditBox"` settings row is a save box. This addon has no such row.
- A page's Defaults and *Reset all settings* forget the unsaved text of the rows they reset.

## Candidates

None. `W.SaveBox` and `O.SaveBox` are for a text box a host makes itself, and `row.saveBox = false` is for a draft
editor. This addon has neither: `grep -rnE 'dialogControl|"EditBox"' core modules settings` finds only a name in
`core/SkinSetup.lua`'s list of skin helpers. The *New* box on the Profiles page belongs to AceConfigDialog.

The modules this addon does not use did not change in this range, so nothing is offered again.
