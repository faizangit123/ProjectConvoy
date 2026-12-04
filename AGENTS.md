# Project Convoy

- Use Godot 4.7.2 and Blender 4.3.2 as the validated baseline. Work in the existing checkout on Codex Cloud. Each cloud task already has an isolated environment.
- Keep the portrait offline campaign runnable. Preserve the v0.2 save format and use isolated user data for automation. Run `tools/validate_cloud.sh` after campaign changes.
- Follow [GAME_DESIGN.md](GAME_DESIGN.md) and [ART_BIBLE.md](ART_BIBLE.md). Treat the concept boards as visual references. Record provenance before adding third-party media and check its commercial license.
- Start with Mason and one expedition when developing a new asset or gameplay pipeline. Update the asset tracker, test report, progress, and changelog when a milestone changes.
- Keep caches, local saves, build outputs and signing credentials out of Git. The existing procedural scripts replace assets when run. Use a staging copy when experimenting with regeneration.
