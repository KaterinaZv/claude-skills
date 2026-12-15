---
name: unity-csharp
description: Conventions for writing and refactoring Unity C# scripts — MonoBehaviour lifecycle, serialization, components, events, ScriptableObjects, async. Use when creating or editing C# scripts in a Unity project.
---

# Unity C# conventions

First check the project: Unity version (`ProjectSettings/ProjectVersion.txt`), `.editorconfig`, assembly definitions (`*.asmdef`), and existing scripts in the same folder. Follow what's there over this file.

## Naming & layout

- `PascalCase` for types, methods, properties, events, constants; `_camelCase` for private fields; `camelCase` for locals/params.
- One public type per file, file name = type name. Namespace per feature/assembly (`Game.Inventory`), matching the folder.
- Member order: serialized fields → private fields → properties → Unity messages (`Awake`, `OnEnable`, `Start`, `Update`, `OnDisable`, `OnDestroy`) → public methods → private methods.

## Serialization

- Expose to the Inspector with `[SerializeField] private`, not `public` fields. Read-only access via a property.
- Use `[Header]`, `[Tooltip]`, `[Range]`, `[Min]` for designer-facing fields.
- Renaming a serialized field loses data — add `[FormerlySerializedAs("oldName")]`.
- Unity can't serialize: properties, dictionaries, interfaces (without `[SerializeReference]`), static or readonly fields. Use `[SerializeReference]` for polymorphic data.
- Validate in `OnValidate()` (editor-only) and `RequireComponent` for hard dependencies.

## Lifecycle

- `Awake` — cache own components and init internal state. `Start` — things that depend on other objects being initialized.
- Subscribe in `OnEnable`, unsubscribe in `OnDisable` — always in pairs.
- Don't rely on execution order between scripts; if you must, use `[DefaultExecutionOrder]` and document why.
- Physics in `FixedUpdate`, input/visuals in `Update`, camera follow in `LateUpdate`.

## Null checks

- `UnityEngine.Object` overrides `==`: destroyed objects compare equal to `null`. Don't use `?.`, `??` or `is null` on Unity objects — use `if (obj)` / `obj == null`.
- Prefer `TryGetComponent(out T c)` over `GetComponent` + null check.

## References & communication

- Prefer serialized references wired in the Inspector over `Find*`, `GameObject.Find`, or tags at runtime.
- Cache `GetComponent`, `Camera.main` (older versions), and anything looked up in `Update`.
- Decouple with C# events/`Action`, `UnityEvent` (designer-wired), or ScriptableObject event channels — avoid singletons reaching into each other everywhere.
- Use ScriptableObjects for shared config/data, not for runtime state that must reset between play sessions (changes persist in the editor).

## Async

- Coroutines are tied to the GameObject's life; stop them in `OnDisable` if needed.
- For `async/await` use `Awaitable` (Unity 2023.1+) or UniTask if the project has it; pass `destroyCancellationToken` and check it after every await. Never `async void` except for event handlers.
- Unity API is main-thread only.

## Editor-only code

- Wrap with `#if UNITY_EDITOR` or put it in an `Editor` folder / editor-only asmdef, otherwise builds break.

## Don't

- Don't leave empty `Update()`/`Start()` — they still cost a call.
- Don't use `SendMessage`/`BroadcastMessage` or string-based `Invoke`.
- Don't touch `.meta` files by hand or create scripts without letting Unity generate their `.meta`.
