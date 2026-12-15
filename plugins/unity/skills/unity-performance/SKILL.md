---
name: unity-performance
description: Find and fix performance problems in Unity — GC allocations, CPU hot paths, draw calls, physics, UI rebuilds, memory. Use when the user reports lag, stutter, low FPS, high memory, or asks to optimize Unity code or scenes.
---

# Unity performance

## Measure first

- Never optimize blind. Ask for (or suggest capturing) a Profiler capture from a **development build on the target device**, not the Editor.
- Identify the bound: CPU main thread, render thread, GPU, or memory/GC. Look at the frame's top markers and `GC.Alloc`.
- Use Profiler markers to isolate suspects: `using (new ProfilerMarker("Inventory.Rebuild").Auto()) { ... }`.
- Tools: Profiler (CPU, GPU, Memory), Frame Debugger (draw calls, batching), Memory Profiler package, Profile Analyzer for before/after.

## GC allocations (stutter)

Goal: zero allocations per frame in steady state. Common sources in `Update`/hot paths:

- String concat/formatting, `ToString()`, string interpolation for UI → update text only when the value changes.
- LINQ, lambdas capturing variables, `foreach` over non-`List` interfaces → plain loops, cached delegates.
- `new List/Array` per frame → reuse buffers; `List.Clear()`.
- `GetComponents`, `Physics.RaycastAll`, `FindObjectsOfType` → `NonAlloc` / list-taking overloads.
- Boxing (value types as `object`, enums as dictionary keys without comparer).
- `Instantiate`/`Destroy` churn → object pooling (`UnityEngine.Pool.ObjectPool<T>`).
- Accessing `mesh.vertices`, `renderer.material` (clones material!) → `sharedMaterial`, `MaterialPropertyBlock`.

## CPU

- Many `Update` methods → one manager iterating a list; disable components that have nothing to do.
- Cache transforms/components; avoid `Camera.main` in loops on older Unity.
- Move heavy data processing to Jobs + Burst; spread work across frames.
- Use `sqrMagnitude` instead of `Vector3.Distance` for comparisons.
- `Animator` on off-screen objects: culling mode `CullUpdateTransforms`/`CullCompletely`.

## Rendering

- Check draw calls/SetPass in Frame Debugger. Use SRP Batcher (URP/HDRP), GPU instancing, static batching for static geometry.
- Reduce overdraw (transparent particles/UI), shadow-casting lights, real-time shadows distance/cascades.
- LODs and occlusion culling for big scenes; texture compression and mipmaps appropriate per platform.
- Shader variants: strip unused keywords; avoid `shader_feature` explosions.

## Physics

- Tune Fixed Timestep; use simple colliders (primitives over mesh colliders); configure the layer collision matrix.
- Don't move static colliders (no Rigidbody) every frame — give them a kinematic Rigidbody.

## UI (uGUI)

- Any change in a Canvas rebuilds the whole Canvas → split static and dynamic UI into separate Canvases.
- Disable `Raycast Target` on non-interactive Graphics. Avoid Layout Groups on frequently changing content.
- Hide with `CanvasGroup.alpha = 0` / disabling the Canvas component instead of toggling GameObjects with many children.

## Memory & loading

- Check textures/audio/mesh import settings (max size, compression, Read/Write disabled).
- Unload what you load (asset bundles / Addressables / the project's loader); watch for leaked references keeping assets alive.
- Load scenes additively/asynchronously to avoid hitches.

## Report

For every proposed change: the evidence (marker, ms, allocs), the fix, and how to verify it (what number should go down). Don't apply micro-optimizations that make code worse without measured benefit.
