# Ceiling placement reproduction

[Issue #125](https://github.com/levinzonr/godot-asset-placer/issues/125)

1. Open [inverted_normals_demo.tscn](inverted_normals_demo.tscn) in the Godot editor. The teal slab has a convex hull and the orange slab has a concave trimesh. Orbit below the slabs so you can see their undersides. The `BelowCeilings` camera shows the target angle.
2. Select the scene root with **Use selection for parent** enabled. In the Asset Placer dock, select **ceiling_marker.tscn**. If it is missing, add `res://demo/assets/` in the **Folders** tab.
3. Use **Surface Collisions** and **Individual Scene** instancing. Enable **Use Assets Origin**, disable **Align Normals** and **Grid Snapping**, and set **Brush Settings → Size** to `1.0` and **Density** to `0.30`.
4. Hover near the center of either underside. The ghost markers appear below the slab. Left-click once, then orbit above the slabs to see where the markers landed. The `AboveSlabs` camera shows this angle.

With the fix, the placed marker origins match the ghost positions on the underside (`Y = -0.75`) of both slabs. Before the fix, brush placement put those markers on the top face (`Y = 0.75`). Set **Size** to `0.0` to verify that single placement also follows the ghost.
