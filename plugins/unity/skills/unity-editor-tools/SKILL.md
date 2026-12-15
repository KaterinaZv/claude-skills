---
name: unity-editor-tools
description: Build Unity Editor tooling — custom inspectors, property drawers, EditorWindows, menu items, asset postprocessors, validation and batch tools for artists and designers. Use when the user wants to automate something in the Unity Editor or build a tool for the team.
---

# Unity Editor tools

## Where the code goes

- In an `Editor` folder or an editor-only assembly definition (`Include Platforms: Editor`). Runtime code must never reference `UnityEditor` outside `#if UNITY_EDITOR`.
- Namespace `<Project>.Editor` (watch out: it can shadow `UnityEditor.Editor` — use `UnityEditor.Editor` fully qualified in custom inspectors).

## Pick the right tool

| Need | Use |
|---|---|
| One-off action on selection | `[MenuItem("Tools/<Project>/...")]` static method |
| Better Inspector for a component | `[CustomEditor(typeof(T))]` + `CreateInspectorGUI()` (UI Toolkit) |
| Custom UI for a field type/attribute | `[CustomPropertyDrawer]` |
| Standalone panel | `EditorWindow` with `CreateGUI()` |
| Auto-apply import settings | `AssetPostprocessor` (`OnPreprocessTexture`, `OnPreprocessModel`) |
| Validate before build | `IPreprocessBuildWithReport` |
| Draw handles in Scene view | `OnSceneGUI` / `[DrawGizmo]` |
| Run from CI/command line | static method + `-batchmode -executeMethod` |

Prefer **UI Toolkit** for new tools (Unity 2022+); use IMGUI only to match existing tools.

## Must-haves for anything that modifies assets/scenes

- **Undo:** `Undo.RecordObject(obj, "Name")` before changing, `Undo.RegisterCreatedObjectUndo` for new objects, `Undo.DestroyObjectImmediate` for deletion.
- **Dirty & save:** `EditorUtility.SetDirty(asset)` for assets; `EditorSceneManager.MarkSceneDirty(scene)` for scene objects; with `SerializedObject` use `ApplyModifiedProperties()`.
- **Prefabs:** modify prefab assets via `PrefabUtility.LoadPrefabContents` / `SaveAsPrefabAsset` / `UnloadPrefabContents`; on instances call `PrefabUtility.RecordPrefabInstancePropertyModifications`.
- **Batch edits:** wrap in `AssetDatabase.StartAssetEditing()` / `StopAssetEditing()` (in `try/finally`) and call `AssetDatabase.SaveAssets()` once at the end.
- **Progress:** `EditorUtility.DisplayCancelableProgressBar` + `ClearProgressBar()` in `finally` for long operations.
- **Confirm destructive actions** with `EditorUtility.DisplayDialog`, and offer a dry-run that only logs what would change.

## Inspectors: use SerializedProperty

Edit through `SerializedObject`/`SerializedProperty` (or UI Toolkit `PropertyField` bindings) rather than the target directly — you get Undo, multi-object editing and prefab overrides for free.

## Tools for artists/designers

- Name menu items clearly, group under one root (`Tools/<Project>/`), add tooltips.
- Log results with clickable context: `Debug.Log("Fixed", obj)`.
- Never fail silently — report what was changed, skipped, and why.
- Make the tool idempotent: running it twice shouldn't break anything.

## Finding assets

```csharp
foreach (var guid in AssetDatabase.FindAssets("t:Prefab", new[] { "Assets/_Project/Prefabs" }))
{
    var path = AssetDatabase.GUIDToAssetPath(guid);
    var go = AssetDatabase.LoadAssetAtPath<GameObject>(path);
}
```

Filters: `t:Texture2D`, `t:Material`, `t:ScriptableObject`, `l:<label>`, name text.
