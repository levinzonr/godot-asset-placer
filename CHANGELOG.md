# Godot Asset Placer Changelog

## 1.7.5

### 🐛 Fixed

- Fixed placement shortcuts intermittently becoming unresponsive after using an asset palette shortcut while the 3D viewport was already open ([#130](https://github.com/levinzonr/godot-asset-placer/pull/130)).

---

## 1.7.4

### 🐛 Fixed

- Fixed asset placement on surfaces when **Run on Separate Thread** is enabled for 3D physics.

---

## 1.7.3

### 🐛 Fixed

- Fixed asset placement on ceilings and surfaces with inverted normals ([#128](https://github.com/levinzonr/godot-asset-placer/pull/128)).
- Fixed the **Add to Collection** folder rule overriding **Filter by Name**, so combining these rules now correctly excludes files that do not match the name filters ([#127](https://github.com/levinzonr/godot-asset-placer/pull/127)).
- Fixed a typo in the update button text: “Available” is now spelled correctly. Thanks to Josh Bones for the contribution ([#126](https://github.com/levinzonr/godot-asset-placer/pull/126)).

---

## 1.7.2

### 🐛 Fixed

- Fixed brush placement discarding randomized rotation on the X/Z axes. Placed assets now retain their preview rotation and scale, including randomized tilt when aligning to surface normals.
- Fixed asset placement accepting missed surface rays, preventing accidental placement when the cursor is not over a valid surface while preserving valid hits at the world origin. Thanks to Hell alarm for the contribution ([#123](https://github.com/levinzonr/godot-asset-placer/pull/123), fixes [#122](https://github.com/levinzonr/godot-asset-placer/issues/122)).

---

## 1.7.1

### 🐛 Fixed

- Fixed Asset Placer keyboard shortcuts triggering during 3D free-look navigation, both while holding the right mouse button and when free look is toggled with `Shift+F`. Existing key bindings are preserved. Thanks to [@ErikGS](https://github.com/ErikGS) for the contribution ([#121](https://github.com/levinzonr/godot-asset-placer/pull/121), fixes [#114](https://github.com/levinzonr/godot-asset-placer/issues/114)).

---

## 1.7.0

Version **1.7.0** introduces **MultiMesh instancing** for repeated static geometry, **orthographic placement**, persistent placement options, and faster browsing of large asset libraries.

### ✨ New Features

#### 🌿 MultiMesh Instancing

Choose between **Individual Scene** (the existing default) and **MultiMesh** in Placement Options, or press **V** to switch modes.

- **Batch repeated static geometry** — Place foliage, rocks, and decorative props without creating a separate scene instance for every copy.
- **Use your existing assets** — Supported `MeshInstance3D` nodes are extracted automatically, preserving nested transforms, mesh materials, and surface material overrides. Assets with multiple mesh nodes produce a separate batch for each mesh node.
- **Single placement and brush painting** — Both modes support snapping, randomized rotation and scale, and surface normal alignment across Surface, Plane, and Terrain3D placement.
- 
**⚠️ Limitations:** MultiMesh copies static mesh visuals only, not collision, scripts, animation, or other non-mesh content.


#### 📐 Orthographic Placement

Added support to Place and transform assets in standard **Top, Front, and Side** views, as well as free-look orthographic views

#### 💾 Persistent Placement Options

Placement options are now automatically saved and restored across editor restarts

#### 🖌️ Brush Controls

- **Alt + Mouse Wheel Up/Down** — Increase/decrease brush size.
- **Alt + Shift + Mouse Wheel Up/Down** — Increase/decrease brush density.
- Both shortcuts are configurable in Settings.
- Added a **Max Brush Size** preference to configure the brush size slider's upper limit. The default maximum is now **20**, down from **200**, for finer slider control.

### ⚡ Performance

- Reworked the Asset Library panel to recycle and reuse item views while scrolling instead of rendering the entire library at once, improving browsing performance for large libraries.

### 🛠️ Changes

- Added an **Asset Placer** toggle button to the 3D editor toolbar, with a Settings option to show or hide it.
- **Toggle Asset Placer** is now unassigned by default instead of `Shift+A`. Existing saved bindings are preserved; configure or clear the shortcut in Settings.
- Shortcut buttons now support **right-click to unassign**.

### 🐛 Fixed

- Fixed OBJ asset previews failing because imported mesh resources were treated as scenes. Mesh resources are now wrapped in `MeshInstance3D` for preview and supported by both instancing modes.
- Fixed single-asset placement skipping randomized rotation and scale. Randomization now applies to the initial preview and subsequent previews, with manual transforms applied afterward.
- Fixed an editor crash when frequently updating Settings. 

---

## 1.7.0-beta1

No changes promoting to beta, while testing for the stable release :) 

## 1.7.0-alpha7

### 🐛 Fixed

- Fixed MultiMesh painting creating duplicate batches after reopening the editor instead of continuing to add instances to an existing batch.


---

## 1.7.0-alpha6

### ✨ New Features

- Added a **Max Brush Size** preference in Settings to configure the brush size slider's upper limit. Defaults to **20**.

### 🐛 Fixed

- Fixed an editor crash when Settings are being frequently updated. Internal Plugin Updater now runs only when the update channel changes, rather than on every settings change.

---

## 1.7.0-alpha5

### ✨ New Features

- Added configurable shortcuts to adjust brush size and density:
  - **Alt + Mouse Wheel Up/Down** — Increase/decrease brush size.
  - **Alt + Shift + Mouse Wheel Up/Down** — Increase/decrease brush density.
- Added **V** to switch between Individual Scene and MultiMesh instancing modes.

### Changes

- Reduced the maximum brush size from **200** to **20** for finer control with the brush size slider.

### 🐛 Fixed

- Fixed the icon displayed in the About panel.
- Remove gdUnit4 addon and tests from the exported artifacts

---

## 1.7.0-alpha4

### Asset Library Panel Performance Improvements

Asset Library panel has been re-written with performance in mind. Instead of rendering all assets inside the GridContainer, the Item views are being recycled and re-used during scroll - Very much similar to the Android RecyclerView (in fact, it uses a `RecyclerView`-style API)

### Added
- [GDUnit4](https://github.com/godot-gdunit-labs/gdUnit4) Tests and new CI verifcaiotn step

## 1.7.0-alpha3

### ✨ Changes

- Added an **Asset Placer** toggle button to the 3D editor toolbar, with a Settings option to show or hide it.
- **Toggle Asset Placer** is now unassigned by default instead of `Shift+A`. Existing saved bindings are preserved; configure or clear the shortcut in Settings.
- Shortcut buttons now support **right-click to unassign**.

### 🐛 Fixed

- Fixed OBJ asset previews failing because imported mesh resources were treated as scenes. Mesh resources are now wrapped in `MeshInstance3D` for preview and supported by both instancing modes.
- Fixed bounds calculation errors for scenes containing non-3D nodes, such as `AnimationPlayer`.

---

## 1.7.0-alpha2

Second alpha for the upcoming **1.7.0** line. You can now configure how to instantiate your assets onto your scenes: Individual Scene (default and how it was done before) or MultiMesh

### MultiMesh Instancing

Use **MultiMesh** in the **Instancing Mode** to batch repeated static geometry, such as foliage, rocks, and decorative props, instead of creating a separate scene instance for every placement.

- **Works with your existing Assets** — Extracts supported `MeshInstance3D` nodes from the selected asset, preserving their nested transforms, mesh materials, and surface material overrides. Scenes containing multiple mesh nodes produce a separate batch for each mesh node.
- **Single placement and brush painting** — Uses the same placement transforms as Individual Scene mode, including snapping, randomized rotation/scale, and surface alignment.
- **Automatic batch reuse** — New placements are appended to compatible batches under the resolved Assets Parent or collection group, keeping your scene tree clean
- **Undo/redo support** — Placement strokes can be undone and redone. Switching instancing modes finishes the current stroke and affects future placements only; existing content is not converted.

#### Limitations

- **Static visuals only** — Collision, scripts, animation, and other non-mesh scene content are not copied. Use Individual Scene mode when those behaviors are required.
- **No individual scene nodes** — Each copy is stored as a transform inside a MultiMesh. Standard editor selection and transform tools operate on the whole batch, not individual copies.
- **Unsupported geometry is skipped** — Skinned and blend-shape meshes, top-level subtrees, and mesh subtrees separated by non-`Node3D` parents are skipped with warnings. Hidden and meshless nodes are omitted.

### Removed

- Removed Shift-click place-and-focus. Placement and redo no longer automatically select placed nodes or MultiMesh batches; exit placement mode and select them manually to edit.

> Reasoning: While I initially thought this might be a nice feature, it proved to be less and less important and useful with more helpful features being added to the plugin. With introduction of Instacing option I decided to let it go to reduce the coupling between placement logic and selection behavior and simplify Plugins API.

### 🐛 Fixed
- Fixed non-brush placement skipping randomized rotation and scale. Randomization now applies to both the initial single-asset preview and subsequent generated previews, with manual transforms applied afterward.

---

## 1.7.0-alpha1

Pre-release alpha for the upcoming **1.7.0** line. This release adds **Persistent Placement Options** across editor sessions and **Orthographic Camera Placement Support**.

### ✨ New Features

- **#113** / **#117** — **Orthographic Camera Placement**:
  - Support placing and transforming assets when the 3D editor camera is in orthographic/orthogonal mode (including standard Top, Front, Side views and free-look orthogonal mode).
  - Automatically adapt placement planes to standard orthographic view axes (Top/Bottom -> XZ plane, Front/Rear -> XY plane, Left/Right -> YZ plane).
  - Extended raycasting depth dynamically up to `camera.far` so zoomed-out orthographic cameras do not clip surface and terrain placement queries.
- **#115** (@Sr3qt) — **Persistent Placement Options**:
  - Placement options (grid snapping, random rotation, random scale, normal alignment, asset origin, auto-grouping, use selection for parent, and brush radius/density) are now automatically saved and restored across editor restarts.
  - Options are serialized to `user://asset_placer_options.tres` with debounced auto-saving on modification.
  - Refactored `AssetPlacerOptions` into an `@export_storage` Resource with direct setter signal bindings, eliminating intermediate boilerplate in `AssetPlacerPresenter`.
  - Standardized option property names (`grid_snap_enabled`, `grid_snap_step`, `pick_random_asset`, `use_random_rotation`, `use_random_scale`, `uniform_random_scaling`).

---

## 1.6.0

Version **1.6.0** introduces **Brush Mode** for multi-asset and continuous painting, **automatic placement strategy detection**, an **unassigned assets filter** in collection management, and performance improvements for large libraries.

### ✨ New Features

#### Brush Mode (Multi-Asset Painting)

- **Paint multiple assets at once** — Adjust **Brush Size** and **Brush Density** in the Placement Options to spawn scattered clusters of assets with a single click.
- **Continuous painting** — Click and drag across terrain, collision shapes, and surfaces to paint paths and dense foliage naturally.
- **Real-time brush previews** — Live preview instances display inside the brush radius with dynamic transform variations before placing.
- **Full placement setting support** — Snapping, surface normal alignment, randomized rotations and scales, and parent selection rules seamlessly apply in brush mode.
- **Preserved single-asset placement** — Setting brush size to the minimum (default `1.0`) maintains precise single-asset placement.

#### Placement & Workflow

- **Auto Placement Strategy** — Automatically resolves and applies the appropriate placement strategy (Surface vs Terrain3D) based on the active scene and selected node.

#### Collection Management

- **Unassigned assets filter** — Added an "Unassigned" filter chip in the Collection Management dialog to quickly find and organize assets without collections.
- **Batch collection updates** — Optimized bulk collection assignment to eliminate editor freezes when updating multiple assets in large libraries.

#### Asset Management

- **Resource UID fallback** — Added fallback to `ResourceLoader` when `ResourceId` has not yet resolved `uid`.
- **Updated demo assets** — Demo scenes and asset kits updated with Kenney asset packs (Fantasy Town & Pirate Kit).



## 1.5.4

### 🐛 Fixed

- Fixed a runtime error when loading the plugin due to duplicate lines in asset_library_presenter.gd.

## 1.5.3

### ✨ New Features

- **#110**: Improved asset library search — multi-word queries require all terms to match; prefix a term with `-` to exclude matching assets by @DissonantVoid
  - `tree rock` — matches assets whose name contains both **tree** and **rock**
  - `tree -dead` — matches assets with **tree** but not **dead**
  - `oak -small pine` — matches assets with **oak** and **pine**, excluding names that contain **small**

## 1.5.2

### 🐛 Fixed

- Fixed a crash during Terrain3D placement after switching scenes or reloading the editor.

## 1.5.1

### 🐛 Fixed

- Fixed preview node flickering and teleporting to origin point directly after placement
- Fixed missing placeholder icon warning during export for `asset_pallete_item.tscn`

## 1.5.0

Version **1.5.0** is a feature release focused on faster asset workflows: asset palettes, library sorting, custom thumbnails, and more flexible placement and configuration options.

### ✨ New Features

#### Asset Palettes

- **#92** (**#80**): Asset palettes for quick-access placement — configure numbered slots (**1**–**9**, then **0**) in the Palette tab and select assets from the viewport overlay
- Create multiple palettes and cycle between them with **Tab** / **Shift+Tab** (configurable in Settings)
- **#104** (**#105**): Palette improvements:
  - The same asset can appear in multiple palettes (slot uniqueness is per palette only)
  - Deleting the last palette clears its slots instead of blocking removal
  - Viewport overlay shows which palette is active (for example, **Palette #2**) while placing assets
  - Palette slot buttons show the assigned asset name as a tooltip
- **Asset Palette Item Scale** setting to adjust palette button size in the dock and viewport overlay

#### Asset Library

- **#76**: Asset library data handling rework by @Sr3qt:
  - Centralized load/save and access through **AssetLibraryManager**; **AssetLibrary** is a focused data API (get / add / remove)
  - **AssetLibraryParser** replaces the former data-source type for parsing and serialization
  - Folder, asset, and collection repositories live on **AssetLibrary**; **AssetResource** decides which file extensions are placeable
  - **Automatic sync** when tracked folders change (single path via `folders_changed`), with more consistent behavior for **nested folders**
  - **Folder rules** panel stays expanded when adding new asset folders
- **#65**: Asset sorting options (Name, Date Added, Last Placed) with ascending/descending toggle in the asset library by @Sr3qt
- **#101**: Asset library path option in Settings (picker and reset to default), and persist project settings when the library path or preview material changes by @Sr3qt

#### Thumbnails

- **#103** (**#5**): Custom asset thumbnail rendering pipeline with generation coordination and cache storage for more consistent previews
- Thumbnail regeneration flow in Settings to rebuild generated previews when needed

#### Placement & Workflow

- **#89** (@levinzonr) — **Use selection for parent**: optional checkbox in placement options that resolves the Assets Parent from the current editor selection (new instances are placed as **children** of the selected `Node3D` under the same parent; scene root selection parents under the root). Choosing **Assets Parent** turns this off and uses an explicit node again. Avoids the empty-path `Node not found: ""` error when no manual Assets Parent is chosen.
- **Toggle Asset Placer** keybinding (default: `Shift+A`) to turn placement mode on or off from the 3D viewport without picking an asset from the library

### 🐛 Fixed

- **#96** Fixed asset placement undo history by @Sr3qt
- **#91** Fixed About window overflowing when the dock is resized small by @Sr3qt
- **#100** Fixed editor crash by replacing a problematic lambda with a named function by @Sr3qt
- **#103** Fixed asset palette cycling behavior
- Fixed thumbnail rendering showing editor scene content in the background by isolating the render viewport with its own World3D
- Removed an unused container from the library tab
- Plugin active state is tracked explicitly when hiding the dock, canceling placement, or exiting in-place transform
- In-place transform (`Shift+E`) no longer conflicts with asset placement selection state
- Viewport overlay padding and layout for palette controls

---

## 1.5.0-beta3

Pre-release beta for the upcoming **1.5.0** line.

### ✨ Changes

- **#104** (**#105**): Asset palette improvements:
  - The same asset can appear in multiple palettes (slot uniqueness is per palette only)
  - Deleting the last palette clears its slots instead of blocking removal
  - Viewport overlay shows which palette is active (for example, **Palette #2**) while placing assets
  - Palette slot buttons show the assigned asset name as a tooltip
- Added **Toggle Asset Placer** keybinding (default: `Shift+A`) to turn placement mode on or off from the 3D viewport without picking an asset from the library

### 🐛 Fixed

- Plugin active state is tracked explicitly when hiding the dock, canceling placement, or exiting in-place transform
- In-place transform (`Shift+E`) no longer conflicts with asset placement selection state
- Viewport overlay padding and layout for palette controls

## 1.5.0-beta2

### ✨ New Features

- Added UI scaling settings for Asset Palette items.

### 🐛 Fixed

- Removed an unused container from the library tab.

## 1.5.0-beta1

Pre-release beta for the upcoming **1.5.0** line.

### 🐛 Fixed

- Fixed thumbnail rendering showing editor scene content in the background by isolating the render viewport with its own World3D

---

## 1.5.0-alpha5

Pre-release alpha for the upcoming **1.5.0** line. This release focuses on better thumbnail quality and related UX improvements.

### ✨ New Features

- **#103** (**#5**): Added custom asset thumbnail rendering pipeline with generation coordination and cache storage for more consistent previews
- **#103**: Added thumbnail regeneration flow in Settings to rebuild generated previews when needed
- **#103**: Updated palette cycling defaults to `Tab` / `Shift+Tab` for faster keyboard switching

### 🐛 Fixed

- **#103**: Fixed asset palette cycling behavior

---

## 1.5.0-alpha4

Pre-release alpha for the upcoming **1.5.0** line. This will be last Alpha Release on the way to the Stable one - no new features expected in 1.5.0

### ✨ New Features

- **#92** (**#80**): Introducing Asset palettes! Assete Pallete provides you with ability to configure your most used/favorite asset as 1-9 keybindings. Open new Pallete tab to configure it. When not empty, you will see new UI added to the ViewPort Overlay showcasing your selected assets and then each you can quickly selected them using 0-1 keys. You can configure as much Palletes as you want and cycle them through Bracket Keys ('[' and ']' ) - Or configure your bindings own through Settings Panel
- **#101** Asset library path option in Settings (picker and reset to default), and persist project settings when the library path or preview material changes by @Sr3qt

### 🐛 Fixed

- **#100** Fixed editor crash by replacing a problematic lambda with a named function by @Sr3qt

---

## 1.5.0-alpha3

Pre-release alpha for the upcoming **1.5.0** line. Expect further changes before stable **1.5.0**.

### ✨ New Features

- **#65** Added asset sorting options (Name, Date Added, Last Placed) with ascending/descending toggle in the asset library by @Sr3qt

### 🐛 Fixed

- **#91** Fixed About window overflowing when the dock is resized small by @Sr3qt

---

## 1.5.0-alpha2

Pre-release alpha for the upcoming **1.5.0** line. Expect further changes before stable **1.5.0**.

### 🐛 Fixed

- **#96** Fixed asset placement undo history by @Sr3qt

---

## 1.5.0-alpha1

Pre-release alpha for the upcoming **1.5.0** line. Expect further changes before stable **1.5.0**.

### ✨ New Features

- **#89** (@levinzonr) — **Use selection for parent**: optional checkbox in placement options that resolves the Assets Parent from the current editor selection (new instances are placed as **children** of the selected `Node3D` under the same parent; scene root selection parents under the root). Choosing **Assets Parent** turns this off and uses an explicit node again. Avoids the empty-path `Node not found: ""` error when no manual Assets Parent is chosen.
- **#76** - Asset library data handling rework by @Sr3qt:
  - Centralized load/save and access through **AssetLibraryManager**; **AssetLibrary** is a focused data API (get / add / remove)
  - **AssetLibraryParser** replaces the former data-source type for parsing and serialization
  - Folder, asset, and collection repositories live on **AssetLibrary**; **AssetResource** decides which file extensions are placeable
  - **Automatic sync** when tracked folders change (single path via `folders_changed`), with more consistent behavior for **nested folders**
  - **Folder rules** panel stays expanded when adding new asset folders

---

## 1.4.0

### ✨ New Features

- **#85** - Added floating dock support for Godot 4.6+ - The Asset Placer dock can now float and be positioned freely in the editor by @Sr3qt
- **#84** - Added support for `.scn` files - Legacy Godot scene files are now recognized and can be placed
- **#78** - Plane placement now honors grid snapping settings - When moving the plane vertically in translation mode, it respects the configured grid snap value instead of using arbitrary increments

### 🐛 Fixed

- **#83** - Fixed resource leaks on editor exit:
  - Fixed viewport overlay resource leakage
  - Refactored and removed `PlanePlacer` class to eliminate circular references
  - Removed orphaned Label node creation in `SpinBoxVector3` component
  - Improved cleanup of static singleton references and signal connections

---

## 1.3.1

### Fixed

- #77 Fixed Terrain3D placement to snap correctly by @Sr3qt

---

## 1.3.0

Version **1.3.0** is a feature release focused on improving collection workflows, introducing auto-grouping, and adding folder-level automation rules.

### ✨ New Features

#### Collection Management Dialog

A new streamlined dialog for managing asset collections, accessible from the Collections tab or by right-clicking an asset.

![](./docs/assets/cm_preview.png)

**Features:**

- **Batch Selection** - Select multiple assets using Shift+Click (range) or Ctrl/Cmd+Click (multi-select) to assign or remove collections from multiple assets simultaneously
- **Visual Feedback** - See which collections are fully assigned, partially assigned, or available for each selection
- **Dialog Size Persistence** - The dialog remembers its size across sessions

#### Automatic Collections Grouping

A new option to automatically group placed assets under nodes named after their **primary collection**, keeping your scene tree organized without manual effort.

When enabled in the Asset Placement Options, your scene tree will be organized like this:

```
- Parent (your selected parent node)
	- Trees (auto-created group)
		- Tree(1)
		- Tree(2)
	- Rocks (auto-created group)
		- Rock(1)
		- Rock(2)
```

Assets without a primary collection are placed directly under the parent node.

#### Primary Collections

Each asset can now have an explicitly set **primary collection** that determines grouping behavior.

![](./docs/assets/manage_collections.png)

- **Primary Collection Indicator** - The Collection Management dialog shows a star icon (tinted with the collection's color) to indicate and toggle the primary collection
- **Explicit Assignment** - Primary collection must be explicitly set by the user; it is not automatically assigned
- **Easy Toggle** - Click the star on an already-primary collection to remove primary status
- **Batch Assignment** - When multiple assets are selected, the star button is always visible for easier batch primary assignment

#### Folder Rules

Configurable rules for asset folders that automate actions when syncing.

![](./docs/assets/folder_rules_preview.png)

**Available Rules:**

- **Add to Collection** - Automatically assign synced assets to a specific collection
- **Filter by Name** - Only include assets whose filename contains specified text

Rules are configured per-folder and can be combined. Click the "Rules" button on any folder to expand the rules panel.

---

## 1.2.11

### Changed

- #73 Rename PlacementMode into GapPlacementMode to avoid conflicts with other plugins

### Fixed

- #74 Remove gdlint from export
- #75 Remove old binding settings from project.godot

## 1.2.10

### Added

- #72 Add support for `.blend` files (Blender files) by @Sr3qt

### Fixed

- #71 Fixed light mode text visibility issues by @Sr3qt

![](./docs/assets/manage_collections.png)

## 1.2.9

### Fixed

- #48 Fixed collection IDs not being unique when creating new collections by @Sr3qt

## 1.2.8

### Fixed

- #63 Fixed typo in chip.gd by @VirtueOS

## 1.2.7

### Fixed

- #54 Fixed invalid file paths when adding asset folders by using safer `path_join` by @Sr3qt
- #53 Asset preview display improvements by @Sr3qt:
  - File names now cutoff after 2 lines for better alignment
  - Images are now always aligned properly
  - Missing thumbnails show placeholder texture instead of blank
  - Thumbnails now gracefully scale below 1.0 UI scale
- #57 Make collection circles anti-aliased using SVG textures for improved visual quality by @Sr3qt

### Changed

- #60 Asset loading rework for improved safety and performance by @Sr3qt:
  - Replaced unsafe asset scene access with safer getter methods
  - Fixed CPU usage issue where failed assets would retry loading indefinitely
  - Improved thumbnail generation to load without fully loading the asset scene

## 1.2.6

### Added

- #51 Add another floating point configuration for the grid-step

## 1.2.5

### Fixed

- #50 Wrong Icon resource was being used causing issues with plugin startup by @Sr3qt

## 1.2.4

### Fixed

- Fix an Engine crash happening when using Slider to Change the Thumbnails Scale (#47)

## 1.2.3

### Fixed

The default Parent Node is now properly initialized on plugin startup

## 1.2.2

### Added

- Plugin Updater Stable Chanel Setting. This option allows to select between various update channels (Stable, Beta an Alpha)
- More visibility about the available Plugin Updates. Small Icon will be visible next to the Asset Placer tab indicating the availability of the new version based on selected update channel

### Changed

- Minor UI updates to the Update Dialog
- View Changelog button now points to the Release on GitHub instead of Changelog.Md

## 1.2.1

### Fixed

- Made Asset Collections Scrollable
- Fix Icon in About Window

## 1.2.0

Version **1.2.0** is a major feature release that introduces a comprehensive Settings Panel, In Place Transform Mode, Random Asset Placement, and enhanced Placer options for more flexible asset placement workflows.

### ✨ New Features

#### ⚙️ Settings Panel ⚙️

This release introduces a dedicated Settings Panel for the Asset Placer, allowing you to customize and tweak the plugin to your needs.

**General Settings:**

- Preview Material configuration - You can disable or choose your own Material3D resource to be used as a preview material for Asset Placement
- Plane Material customization - Modify the material of the Plane used in Plane Placement Mode to better suit your scene (Project level settings)
- Transform Step configuration - Configure the amount of rotation/scale applied per Mouse Wheel step when in Preview Transform mode
  - Rotation Step Default: 5 degrees
  - Scale/Translate Step Default: 0.1 Units
- Thumbnail UI Scale option - Scales up/down the size of the items inside Assets Panel (Default: 1.0). This partially addresses issues like #28 and #38
- Asset Library .json file path configuration - Set custom location of the library data source file. This is helpful if you want this file to be version controlled and shared between all developers with access to the project. By default the path will be an internal Godot user folder. This can be changed through Project Settings -> Advanced -> Godot Asset Placer.

**Key Bindings:**
You can now customize the key bindings for various actions within the Asset Placer plugin:

- Rotate (Default: E)
- Scale (Default: R)
- Translate (Default: W)
- Cycle Placement Modes (Default: Q)
- Toggle Snapping (Default: S)
- Toggle X, Y, Z Axis (Default: X, Y, Z keys respectively)
- Transform Apply (Default: Mouse Wheel Up/Down)
- In Place Transform Mode (Default: Shift+E)

Key Bindings support Mouse Button and Modifiers Combinations (Ctrl/CMD, Shift, Alt/Options), providing more flexibility when choosing key bindings and allowing you to avoid conflicts with existing Godot shortcuts.

The conflicting key will be unassigned and highlighted in red in the Settings Panel

#### In Place Transform Mode

**In Place Transform Mode** allows users to apply transformations using Asset Placer flow to existing Nodes that are already present in the scene tree. To enter this mode, select a Node3D in the scene tree and press "Shift+E" (Default Shortcut and configurable in Settings). After that, you can use the same Preview Transform shortcuts to modify the selected Node3D.

#### Random Asset Placement

This release introduces a new checkbox in the Asset Placement Options UI that allows users to enable/disable random placement of assets. When enabled, a new asset will be selected randomly from the current filtered list of assets in the Assets Panel. This will happen after each placement.

> ⚠️ While this feature does work, we consider this feature to be experimental and might require further improvements in the future

#### New Placer Options

Two new placement alignment options have been added to the Asset Placement Options:

- **Align Normals** - When enabled, assets will align with surface normals during placement, providing more natural placement on sloped or vertical surfaces
- **Use Assets Origin** / **Scene Bottom Alignment** - Control whether assets should be placed using their local origin point (Use Assets Origin enabled) or their actual bottom (Use Assets Origin disabled). Using Asset Origin is particularly useful for assets that have a defined base or origin point that should remain "under" the surface, such as Trees

### Collections Improvements

- It is now possible to Edit Collections (Color, Name) from the Collections Tab
- Collections UI has been updated to be more consistent with the rest of the plugin
- ⚠️ **Breaking Change:** Collections are now identified by a unique ID instead of Name. The Migration is part of the plugin update and should run automatically and ideally should not cause any issues. However, if you have any issues with collections after updating please reach out. Your `asset_library.json` (https://github.com/levinzonr/godot-asset-placer/issues/44) will be backed-up automatically just in case.

---

## 1.2.0-beta2

### Fixed

- Collection Picker not showing current status of the Assigned collections

## 1.2.0-beta1

### Added

- Added a Plane Mode Toggle Configuration option
- Asset Library .json file can now be changed. This allows you set custom location of the library data source file which is helpful if you want this file to be version controlled and shared between all developers with the access to the project. By default the path will be an internal Godot user folder. This can be changed through Project Settings -> Advanced -> Godot Asset Placer.

### Fixed

- Remove unneeded logs from the Collection Migration Code, Made sure migration only runs when is needed

## 1.2.0-alpha4

### Fixed

- Fixed an Issue with when Placing Asset on a Plane in Plane Placement Mode breaks the placement flow. This was due the input handling and event being propagated to the Editor

## 1.2.0-alpha3

> ⚠️ Contains Breaking changes for the Collections System. Please read the notes below before updating.

### Collections Improvements

- It is now possible to Edit Collections (Color, Name) from the Collections Tab
- Collections UI has been updated to be more consistent with the rest of the plugin
- ⚠️ Breaking Change: Collections are now identified by a unique ID instead of Name. The Migration is part of the plugin update and should run automatically and ideally should not cause any issues.
  However, if you have any issues with collections after updating please reach out. It is recommended to backup your `asset_library.json` (https://github.com/levinzonr/godot-asset-placer/issues/44) before updating the plugin to this version.

### Random Asset Placement

This release introduces a new check box in the Asset Placement Options UI that allows users to enable/disable random placement of assets.
When enabled, new asset will be selected randomly from the current filtered list of assets in the Assets Panel. This will happen after each placement.

> While this feature does work I do consider this feature to be experimental and might require further improvements in the future

### Additions to the Settings Panel

- Added Option to configure Toggling X, Y and Z Axis (Default: X, Y, Z keys respectively)
- Added Key Binding Conflict Detection: The conflicting key will be unasigned and highlighted in red in the Settings Panel
- Added Option to configure shortcut for Transform Apply (Default: Mouse Wheel Up/Down)
- Added `Thumbnail US Scale` option. This scales up/down the size of the items inside Assets Panel (Default: 1.0). This is partially addessing issues like #28 and #38

## 1.2.0-alpha2

### Added

- **In Place Transform Mode** allows users to apply transformations using Asset Placer flow to the existing Nodes that are already present in the scene tree. To Enter this mode select a Node3D in the scene tree and press the "Shift+E" (Default Shortcut and Configurable in Settings). After that, you can use the same Preview Transform shortcuts to modify the selected Node3D.
- Added Transform Step to the Settings Panel. This allows users to configure the amount of rotation/scale applied per Mouse Wheel step when in Preview Transform mode.
  - Rotation Step Default: 5 degrees
  - Scale/Translate Step Default: 0.1 Units
- Added the ability to modify the material of the Plane used in Plane Placement Mode. This allows users to customize the appearance of the placement plane to better suit their scene and preferences. (Project level settings)

### Changed

- Key Bindings now can also allow for Mouse Button and Modifiers Combinations (Ctrl, Shift, Alt). This provides more flexibility when choosing key bindings and allows to avoid conflicts with existing Godot shortcuts.
- Preview Material is now a Project Level Setting. This allows different projects to have different preview materials without affecting each other.

## 1.2.0-alpha1

### ⚙︎ Settings Panel ⚙︎

This Release introduces a dedicated Settings Panel for the Asset Placer. This allows you to further more customize your experience and tweak the plugin to your needs

#### General Settings

Previously hardcoded settings are now exposed in the Settings Panel:

- Preview Material (#43) - You can disable, or choose your own Material3D resource to be used as a preview material for Asset Placement

#### Key Bindings

You can now customize the key bindings for various actions within the Asset Placer plugin. This includes

- Rotate (Default: E)
- Scale (Default: R)
- Translate (Default: W)
- Cycle Placement Modes (Default: Q)
- Toggle Snapping (Default: S)

All The changes made will be persisted across Godot sessions within EditorSettings, and as such, across all your Projects

## 1.1.8

### Added

Added support of Using Asset Origin for Placement (Addressing issue #42)
With this feature enabled, the asset will be placed with its local origin point aligned to the placement surface,
rather than using Assets Actual bottom. This is particularly useful for assets that have a defined base or origin point that should remain "under" the surface, such as Trees

## 1.1.7

### Added

- Added AlignNormals checkbox to AssetPlacement options (#40). The checkbox is enabled by default and can be changed via Asset Placement Options UI
  - Provides users with control over whether assets should align with surface normals during placement
  - Enhances flexibility for different placement scenarios

### Fixed

- Fixed rotation transforms to use degrees instead of radians (#41) by @Mewlkor
  - Improves user experience by using more intuitive degree values for rotation
  - Ensures consistency with Godot's rotation system

## 1.1.6

### Fixed

- Fixed an Issue when Placed Asset rotation would not correspond to the Preview Node rotation. Was happening when Root Node had non-default rotation transform

### Changed

- Another small update to the "Update Flow". The Update now is split into 2 steps instead of one: Download and Apply. Goal is to make it more consistent

## 1.1.5

### Changed

chore: Tweak export-ignore configuration to exclude top-level LICENSE and dotfiles (#36) by @akien-mga

The LICENSE is already included in `addons/asset_placer/` to ship in user
projects. The top-level one could conflict with user projects, or appear
to define their license terms.

Ensure we don't export dotfiles like `.gitignore` or `.gitattributes`
in archives either, and remove stray `.DS_Store` files.

Remove usage of top-level `icon.svg` as placeholder in the plugin, replace it
by in-plugin icon.png with the same size (128x128).
## 1.1.4

### Fixed

- Moved the icon outside of the root package (#35)

## 1.1.3

### Fixed

- Fixed an Icon not being exported for the ViewPortOverlay

## 1.1.2

### Fixed

- Fixed an Issue when Asset Placer would react to Inputs inside 3D Viewport while plugin is inactive (asset is not selected)

## 1.1.1

### Fixed

- Fixed and Issue when Asset Placer still remains active after dock panel is closed/changed (#31)
- Fixed an Issue with Asset Placer shortcuts interfering with Existing Godot shortcuts #27.
- terrain_3d addon used for demo purposes is now removed from the plugin when exporting as zip
- Decrease min height of dock panel window

### Changed

- Bring back Editor Restart when updating the plugin. Disabling and Enabling the plugin does not fully reload all the resources and may lead to unexpected behaviour

## 1.1.0

Version **1.1.0** is a major feature update that introduces new placement modes, preview transformations, and various improvements and fixes to enhance the asset placement experience in Godot.

### ✨ New Features

1.1.0 Introduce Placement Modes and Preview Transformations that allow for more flexible and intuitive asset placement in 3D scenes.

#### Placement Modes

A new system for controlling how assets are placed in your scene:

- **Surface Collision** – Default placement mode, using collision objects in the scene (same as before).
- **Plane Collision** – Place assets on a configurable infinite plane without needing collision objects.
  - Plane can now detect collisions from both sides.
  - Plane preview material is now **unshaded** for consistent visibility across environments.
- **Terrain3D Placement** – Dedicated support for [Terrain3D plugin](https://github.com/TokisanGames/Terrain3D), ensuring assets align properly with terrain surfaces.

#### Preview Transformations

You can now adjust asset transforms before placement:

- **Rotate (`E`)** – Default rotation axis is Y.
- **Scale (`R`)** – Uniform scaling by default.
- **Translate (`W`)** – Tied to Plane Placement Mode for continuous placement.
- **Axis Selection** – Switch between X, Y, Z with hotkeys.
- Mouse Wheel applies transformations ("positive" / "negative" values).
- A **viewport overlay** displays the current mode and active axis.

#### Random Transformations

Random Transformations are now mutually exclusive with Manual Preview Transformations to avoid conflicts.
This means if you enable manual transformations, random transformations will be disabled automatically and vice versa.

#### Shortcuts & UI Improvements

- `Q` – Cycle through placement modes.
- `W` – Translate Mode now works with Plane Placement Mode.
- `S` – Toggle snapping on/off.
- Viewport overlay updated for better readability on all backgrounds.
- Added **snapping state indicator** in the overlay.
- Added **empty view** for collection picker with navigation shortcut.

---

### 🛠️ Fixes & Improvements

- Assets now properly align with **slopes and vertical surfaces** using surface normals.
- Fixed snapping not working correctly during placement.
- Fixed scale preview resetting after moving an asset.
- Dock panel now has a **minimum height** to prevent UI collapse issues.
- Improved thumbnail generation with additional checks.
- Transformation directions flipped for more intuitive behavior.
- Numerous UI polish updates across overlays, pickers, and collections.

---

### 📂 Format Support

- Added support for **GLTF** assets.
- Added support for **OBJ** assets.

---

### 1.1.0-beta1

With this release I believe new features are more or less stable and no more major changes expected, other than bug fixes

### Changed

- Error toast from ViewPort overlay is now a bit smaller and positioned lower so it is less intrusive
- `W` Translate Mode is now fully relies on Plane Placement Mode. Activating Translate Mode Activates Plane Placement Mode. This provides a way to continiously place assets on a plane with configurable point of origin. Translate Mode now translates that plane instead of asset itself
- Plane in PlanePlacementMode now can detect collisions from both sides
- Update ViewPort Overlay UI to be more readable on different backgrounds
- Made Plane Preview Material Unshaded so it consistent across environments

### 1.1.0-alpha5

### Terrain 3D Placement Mode

Another addition to the Placement Modes is the Terrain 3D Placement Mode. This mode is specifically designed to work with [Terrain3D Plugin](https://github.com/TokisanGames/Terrain3D), allowing for accurate placement of assets on terrain surfaces.

Terrain3D Placement mode requires users to choose Terrain3D Node when activated. After that node is selected, Placement should work as usual

### Added

- Added Shortcut `S` to toggle Snapping On/Off
- Added UI Indicator for Snapping State to the Viewport Overlay

## 1.1.0-alpha4

### Fixed

- Fixed an Issue where Snapping would not work when placing assets (#26)

## 1.1.0-alpha3

## Added

- Q Shortcut to cycle through Placement Modes
- W (Translate shortcut) preview transform now toggles `Plane Placement Mode`. This provides a way to continiously place assets on a plane with configurable point of origin
- Empty View for the Collections Picker that can navigate to the collections tab

## Fixed

- Fixed an Issue where Scale Preview transform would get reset after moving an asset
- #11 Plugins Dock now has a minimum height to avoid UI issues when collapsing it too much

## 1.1.0-alpha2

Alpha2 introduces a new Placement feature: Placement Modes and some bug fixes.

### Normal Alignment - Slopes and Vertical Surfaces

When placing assets on sloped or vertical surfaces, the asset will now align with the surface normal, providing a more natural placement.

### Placement Modes

1.1.0-alpha2 introduces the ability to choose between different placement modes

#### Surface Collision

This is  default placement mode and it is almost indentical to the approach used in previous version. This mode requires your scene to have a Collision Objects present in your scene. The RayCast will then try and hit any collision objects creating a placement point for your collision.

#### Plane Collisions (New)

This mode does not require any collision objects to be present in your scene. Instead it uses a virtual plane that has a configurable point of origin and normal direction. The RayCast will then try and hit this virtual plane creating a placement point for your collision.

> Plane Options Configuration (Normals and Origin) are not perfect as it kind of takes away from the placement flow - Right now, you need to manually change Vector3 in UI. If anyone has a idea about how to improve this please let me know.

### Added

- Added GLTF Assets Support #15

### Fixed

- Added more sanity checks for thumbnail generation
- Preview Transforms: Flipped Negative and Positive transformation directions to be more intuitive
- Add Minimum Height for the Asset Placer Dock Panel #16
-

## 1.1.0-alpha1

First major Alpha release after the stable 1.0.0 version 🚀.

This release introduces a new feature that allows users to transform the preview of the asset before placement, including rotation and scaling options, as well as support for `obj` files and some bug fixes.

### Preview Transformation

1.1.0 introduces the ability to modify the preview of the asset before placement. This includes options for rotation and scaling, allowing users to visualize how the asset will appear in the scene prior to placement, do quick and precise adjustment modifications.

Specific transformation mode can be enabled by pressing button while in placement mode (Asset is selected) and transformations can be applied by Mouse Wheel:

- `Mouse Wheel Up`: "Positive" transformation
- `Mouse Wheel Down`: "Negative" transformation

Following transformations are supported:

- `E` to rotate (Default axis is Y)
- `R` to scale (Uniform Scale by default, All axis at once)
- `W` to translate (Default axis is Z)

This also requires an ability to select active Axis for the transformation. This can be done by pressing following keys:

- `X` to select X axis
- `Y` to select Y axis
- `Z` to select Z axis

#### UI Updates

To support this feature a 3D View Port Overlay has been added to show the current transformation mode and active axis
![addon_viewport_controls.png](docs/addon_viewport_controls.png)

### Added

- Support for `obj` files #9

### Fixed

- Fixed issue when user is able to placed asset that was removed from the library #10
- Fixed issue with assets still being presented in the library after the folder was removed #8

## 1.0.0

First stable release of the Godot Asset Placer plugin 🚀. This version includes all the features and fixes from the beta and alpha releases, providing a robust tool for asset management and placement in Godot.

### Documentation Update

- Updated Asset Placement Instructions in the README

## 1.0.0-beta4

### Added

- Updated .gitattributes to ignore files and folder that are not needed by the plugin to work #2

### Changed

- When doing an In Editor Update, the plugin will try to trigger the file scan so that the Editor is aware of the new files/changes to the existing files

### Fixed

- Fixed issue with Add Folder button not working on Onboarding screen

## 1.0.0-beta3

Added support for the Godot 4.4 and 4.3. Special thanks to @why-try313 for bringing it up, testing compatability and coming up with solutions

## 1.0.0-beta2

### Fixed

- Limit Plugin Edit to Node3D to avoid undefined behaviour

## 1.0.0-beta1

### Added

- Update collections UI to keep it consistent with picker
- Update the plugin without Restart -> Replaced with Re-Enabling the plugin
- Option to delete collections

### Fixed

- Clean up Worker Threads on Exit
- Avoid adding duplicated folders when subfolders are included
- Fixed Grid Snapping

## 1.0.0-alpha06

### Added

- When placing assets it is now required to select a parent node where assets should placed under
  By Default it will automatically select Root Node of the scene (if it is a Node3D)
- SHIFT + Mouse Click: Added to shortcut that allows to modify placed asset. This can be usefull if you want to apply additional transformations using standart editor waay

## Changed

- Moved Updater GH API calls to the background thread to avoid UI blocking

## Fixed

- Avoid adding duplicated folders
- Fixed Preview node being stuck in window when changing assets

## 1.0.0-alpha05

### Added

- Added In Editor way to update the Plugin with the latest GitHub release

## 1.0.0-alpha04

### Added

### Synchronize Process.

During this process the plugin removes deleted assets
from its internal memory and adds new assets that were added to the source folders.
The process is done on the separate thread to avoid UI blocking

This is triggered by following:

- Manual Trigger (Sync Assets Button or Sync Folder button)
- When Godot completes its ReImport process
- On Plugin Startup

### Changed

- Minor UI Updates the AssetsPlacer main window
- Added asset now how more readable name when added to the tree

### Fixed

- Fixed Asset Placement when the Assst also has any CollisionObjects inside

## 1.0.0-alpha03

### Added

- Add Options To Randomly Scale placed assets
- Add more flexible options for Random Asset rotation
- Add UndoRedo Integration for asset placement
- Add Ability to Drag and Drop Folders and Assets into Assets and Folders window

### Changed

- Adjust the Icons for most fo the Icon Buttons
- Update UI for the Collection Picker

### Fixed

- Align behavior of placement to place under currently selected node3d
- Fixed and Issue of Every Mouse click resulting in Asset Placement
- Fixed and Issue of Asset flying towards the camera when in placement mode

## 1.0.0-alpha-02

### Added

- Added options for randomizing asset rotation on placement.
- Added support for grid snapping when placing assets.
- Allow for multiple collections to be selected at once for asset filtering.
- UI adjustments
- Allow asset to have multiple collections assigned to it.

## 1.0.0-alpha01

Initial release of the Godot Asset Placer plugin.

### Added

- One-click asset placement with snapping to ground and other collision shapes.
- Organize assets into collections for quick access and filtering.
- Filter assets by their name and collection.
- Basic UI for asset management and placement.
- Support for adding asset folders and reloading them.
