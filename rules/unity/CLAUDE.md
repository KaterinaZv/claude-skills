# Unity project rules

Copy into the root `CLAUDE.md` of a Unity project (append to the general rules) and fill in the project section.

## Project

- Unity version: <!-- see ProjectSettings/ProjectVersion.txt -->
- Render pipeline: <!-- Built-in / URP / HDRP -->
- Target platforms: <!-- PC / Android / iOS / consoles -->
- Asset loading: <!-- Addressables / AssetBundles / custom loader / Resources -->
- Key packages: <!-- Input System, Cinemachine, UniTask, DOTween, ... -->
- Main scenes / entry point: <!-- -->

## Rules

- Never create, delete, or edit `.meta` files manually. Move/rename assets together with their `.meta`; prefer doing it in the Unity Editor.
- Don't hand-edit `.unity`, `.prefab`, `.asset`, `.mat` YAML. Describe the change and let me do it in the Editor, unless it's a trivial value change I approve.
- Never touch `Library/`, `Temp/`, `Obj/`, `Logs/`, `UserSettings/`, or generated `*.csproj`/`*.sln`.
- Runtime code must not reference `UnityEditor` outside `#if UNITY_EDITOR` or an Editor assembly.
- Use `[SerializeField] private` for Inspector fields; add `[FormerlySerializedAs]` when renaming serialized fields.
- No `?.` / `??` on `UnityEngine.Object` — use implicit bool / `== null`.
- No allocations in `Update`/hot paths (LINQ, string building, `new` collections, `GetComponent` without cache).
- Subscribe in `OnEnable`, unsubscribe in `OnDisable`.
- Use the project's asset-loading system; don't introduce `Resources.Load` or a new loader.
- New scripts go in the matching feature folder and namespace, inside the correct assembly definition.

## Verification

- You can't run the Editor: after changes, list what I should check in Unity (Console errors, Inspector fields, scene/prefab behaviour).
- If the project has tests, mention which Test Runner tests (EditMode/PlayMode) cover the change.
