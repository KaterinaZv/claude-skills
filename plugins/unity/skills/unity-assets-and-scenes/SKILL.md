---
name: unity-assets-and-scenes
description: Safely work with Unity's serialized files — scenes, prefabs, .meta files, ScriptableObject assets, project structure, version control. Use when editing .unity/.prefab/.asset/.meta files, moving or renaming assets, resolving merge conflicts in Unity files, or setting up a Unity repo.
---

# Unity assets, scenes & version control

## Golden rules

- **`.meta` files hold GUIDs.** Every asset reference in the project goes through them. Never delete or regenerate a `.meta` while keeping the asset, and always move/rename the asset **together with** its `.meta`.
- Prefer moving/renaming in the Unity Editor. If you must do it from the file system or git, move both files in the same commit.
- Don't edit `.unity`, `.prefab`, `.asset`, `.mat`, `.controller` YAML by hand unless the change is trivial and you understand `fileID`/`guid` references. Explain to the user what you would change and suggest doing it in the Editor instead.
- Don't touch `Library/`, `Temp/`, `Obj/`, `Logs/`, `UserSettings/` — they are generated.

## Project settings for version control

Check (and suggest if missing):

- Edit → Project Settings → Editor: **Asset Serialization = Force Text**, **Version Control = Visible Meta Files**.
- A Unity `.gitignore` (Library, Temp, Obj, Build(s), Logs, UserSettings, MemoryCaptures, `*.csproj`, `*.sln`, `.vs/`, `.idea/`).
- Git LFS for large binaries via `.gitattributes`: `*.psd *.fbx *.blend *.png *.tga *.exr *.wav *.mp4 *.ttf` etc.
- UnityYAMLMerge configured as merge tool for `.unity`/`.prefab`:
  ```
  # .gitattributes
  *.unity merge=unityyamlmerge eol=lf
  *.prefab merge=unityyamlmerge eol=lf
  *.asset merge=unityyamlmerge eol=lf
  ```
  ```
  # .git/config or global
  [merge "unityyamlmerge"]
      name = Unity SmartMerge
      driver = '<UnityEditorPath>/Data/Tools/UnityYAMLMerge' merge -p %O %B %A %A
  ```

## Avoiding conflicts

- Split big scenes into additive sub-scenes (environment, lighting, gameplay, UI) so people work in different files.
- Put reusable things in prefabs and nested prefabs/variants; edit the prefab, not instances in the scene.
- Keep scene files small: no huge inline data — reference ScriptableObjects instead.
- Agree who owns which scene; "lock" via chat or Git LFS locking (`git lfs lock`).

## Merge conflicts in Unity files

1. Try UnityYAMLMerge first.
2. If a scene/prefab still conflicts, usually take one whole side (`git checkout --ours/--theirs <file>`) and re-apply the other side's changes in the Editor. Hand-merging YAML easily produces broken references.
3. `.meta` conflict: GUIDs must match what the rest of the project references — search for the GUID (`git grep <guid>`) to decide.
4. After resolving: open the project, check the Console for missing script/reference errors.

## Folder structure (suggestion, follow the project's if it exists)

```
Assets/
  _Project/            # all own content, sorted to top
    Art/ (Materials, Models, Textures, Animations, VFX)
    Audio/
    Prefabs/
    Scenes/
    Scripts/ (Runtime/, Editor/, Tests/ with asmdefs)
    ScriptableObjects/
    UI/
  Plugins/             # third-party
  ThirdParty/
```

## Diagnosing broken references

- "Missing (Mono Script)" → script's `.meta` GUID changed or class name ≠ file name.
- Pink materials → shader missing or wrong render pipeline.
- Find what references an asset: right-click → Find References In Scene, or `git grep <guid> -- Assets`.
