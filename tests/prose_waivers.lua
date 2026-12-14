-- tests/prose_waivers.lua — what the kit's US-English gate MUST NOT correct here.
--
-- Read by `tests/_kit/test_prose.lua` (localization-§5). Per FILE and per WORD, never per file
-- alone: a whole-file waiver hides every OTHER British spelling in a file this repository edits
-- often. The one file below is waived for `minimis` and for nothing else, so a `colour` that
-- lands in it still reddens. This addon's own prose spells the word `minimize`.

return {
    waived = {
        -- A LIBRARY'S CATALOG NAME. LibKa0s ships the debug console's minimize mark (DebugLogWindow
        -- minor 6, v1.133.0) as `libs/LibKa0s/media/icons/minimise.tga`, cataloged under
        -- `minimise`. CLAUDE.md's `LibKa0s icons:` declaration under the provenance line
        -- (library-stack-§7) names it so the prune keeps that file: the kit's parser and LibKa0s
        -- tools/prune-icons.lua match the name against the catalog, so `minimize` there is an
        -- unknown name and the prune refuses it.
        ["CLAUDE.md"] = { minimis = true },
    },
}
