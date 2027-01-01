# Changelog

All notable changes to this project are documented here.

## [Unreleased]

### Added

- "Previous version" button in the window and `--cli revert`: swaps a part with its latest earlier version.

### Fixed

- A number typed with a decimal comma is read whole ("25,4" was applied as 25 and a scale of "0,5" as 1). A field that is not a number changes nothing and says so.
- The button that fixes a drag applies it in the units of the file, not in the unit chosen for the typed fields.
- The rotation and scale fields are cleared after applying and on changing part, and what is still typed in them is shown next to the button.
- The result message of a change stays on screen, and the selected part stays selected after transforming or replacing it.
- A text STL with several solids keeps all of them when it is transformed.
- A part with "__" in its name is restored under its own name and folder.
- A pushed or handed-over URDF states the scale of millimetre meshes.
- The push window shows what would be left out or arrive at the origin, and a partly placed robot or machine is refused unless forced.
- A second hand-over to the URDF editor renames the earlier work folder instead of deleting it.
- The URDF editor is started with its own `.venv`, and one that stops at once is reported as not opened.

## [0.2.6] - Screenshots, safety note and shared checks

### Added

- Screenshots in the README, in the eight languages, and `tools/capture_screenshots.py`, which takes them from the real window placed off the desktop.

- READMEs: the safety note says which real machines motion commands have moved (a 3D printer and a pick and place machine, not a CNC or a laser).

### Changed

- The README files in the eight languages state the current number of automated tests, 377.
- The lock of the shared tools records the current text of `tools/status_lights.py` and `tools/universal_readme_check.py`.
- The name and e-mail of the author are now in the file headers.

## [0.2.5] - Current shared tools and README, no scheduled workflows

- **The shared project tool is refreshed:** `doctor` counts a CHANGELOG note written right under the version heading, and the ecosystem release check reports a clear problem when `repositories` is not a list.
- **The README is regenerated from its source:** the iOS app is listed as SwiftUI in the related repositories, in the eight languages.

- **The shared tool lock no longer names the removed workflow:** `tools/shared_tools.lock.json` drops `dashboard-dispatch.yml`, which is not part of the repository any more.

- **No workflow runs on a timer any more:** the scheduled triggers (and the notice sent to the central dashboard, where there was one) are removed, so GitHub Actions only works on the software of this repository when it changes or when a person starts it.

## [0.2.4] - Hardening and fixes

- **A token is no longer sent on to another address by a redirect:** requests that carry a credential followed a `3xx` answer and took the `Authorization` header with them, even to another host. A redirect is now an error: give the final address in the configuration.

- **A number too large for a float is refused instead of failing with an overflow:** every check of a finite number now goes through one helper, and a test keeps `math.isfinite` from being called anywhere else in the package.

## [0.2.3] - Password eye, mesh credit with pushed models and assembled view tests

- **The password field of the push form has an eye:** it shows what was typed and hides it again (hidden by default, label in the eight languages). A test covers it and a new check (tools/check_password_eye.py, run by its own workflow) fails when a hidden field without an eye is added.

- **The assembled view is tested against a stand-in for the kinematics of the SUITE checkout:** robots of the two families and pick-and-place machines placed part by part in the unit of their meshes, a checkout that is missing or fails to import, the search path restored afterwards, the quaternion of any rotation and the bounds of rotated parts.

- **A pushed model carries the credit of its meshes:** the `ATTRIBUTION.txt` of the model folder (or `--attribution`) is sent in the `attribution` field, so a server that requires it accepts the push; with neither nothing changes. Tests added.

## [0.2.2] - Units in translations and a shared catalog contract

- **What the editor sends to the model catalog is checked against a shared contract:** `tests/catalog_submit.json`, the same bytes as in HYDRA-UMC-EDITOR-URDF, with its origin in HYDRA-UMC-SDK (`conformance/fixtures/v1/catalog-submit.json`). Tests only.
- **A translation can be written in millimeters or meters:** `transform` takes `--unit file|mm|m` and the transform panel has the same choice (eight languages). `mm` and `m` are converted to the unit the model declares in its metadata and are refused when it declares none; the default, `file`, adds the numbers as before. The panel no longer says millimeters when the file may be in meters.
- **The SDK pin and the shared tools are up to date:** the SDK dependency names the newest release tag, and the shared tools are the canonical copies again.
- **A simulation bench for the STL operations:** `tests/test_simulation_bench.py` runs the real operations of the editor (move, rotate, scale, add, remove, restore, empty the trash, the light copy, the mesh check, the comparison and the GLB of the viewer) on boxes and spheres of random size drawn from a fixed seed, whose volume is known in closed form, and then injures the parts (a hole, faces turned inside out, a number that is not a number, a repeated face, a wrong unit, a file cut short) and requires the checks to see each injury. The workflow "Simulation bench" runs it on every change and `docs/SIMULATION.md` describes it. The manifest now declares the evidence level `simulator`.
- **The coverage of the tests is measured on every change:** the workflow "Coverage floor" runs the whole suite under line and branch coverage and fails when it falls under 85 %.

## [0.2.1] - **Tests of the parts, the bounds and the status of the Qt bridge:** 7 new tests (a fresh bridge, a root with no models, the parts of a model and their framing, the center of the selected part and the origin for none or an unknown one, the assembled-view switch notifying once and keeping the selection); no behaviour changes.
- **Tests of the STL operations, the trash and the comparison overlay of the Qt bridge:** 13 new tests (an operation with no part selected, a transform that moves the part, a replacement that fails and one that works, remove and restore through the trash, the trash emptied only when confirmed, the extras that stay off with empty settings, the overlay laid over and cleared, the URDF editor button that does nothing while it is off); no behaviour changes.
- **Tests of the language and the selection slots of the Qt bridge:** 7 new tests (the eight languages and the version, the language saved once and the texts that follow it, an unknown text key, the ecosystem root taken only from a directory or the URL of the folder dialog, the library that clears the category and the model, a repeated selection that does not notify); they record what would be saved instead of touching the real settings; no behaviour changes.
- **README: the platform statement:** a note says that where the README speaks of the CM5 it means the pilot bench that runs today, and that the target platform of HYDRA-UMC, an NVIDIA Jetson Orin NX 16 GB, is a design that has not been built or tested.
- The two model libraries can be one folder: with HYDRAUMCLIBRARYDIR set to an existing folder, both libraries (studio and suite) are that folder, STUDIO and the desktop app read the same one, and sync-libraries says there is... (and 2 more changes)

- **The two model libraries can be one folder:** with `HYDRA_UMC_LIBRARY_DIR` set to an existing folder, both libraries (`studio` and `suite`) are that folder, STUDIO and the desktop app read the same one, and `sync-libraries` says there is nothing to bring in line. Unset, or naming something that is not a folder, each library keeps its own folder as before. 3 tests.

- **The build test of the repository compiles only on CI or when allowed:** for the stacks that compile (`rust`, `go`, `android`, `flutter`, `firmware-c`), `tools/build_test.py` prints `BUILD_TEST=SKIPPED` with exit status 2 on a plain PC, never a pass; `ALLOW_LOCAL_BUILD=1` allows it and a CI runner always may. The `python` and `node` stacks are not locked.

- **The push to the catalog needs an admin login and the person's confirmation:** the role the server reports at login must be `admin` (any other role, or none, blocks the push with the reason, before anything is sent), and the push needs an explicit confirmation: `--yes` on the command line (otherwise the summary is shown and `yes` is typed; a script with no terminal is refused) or the new confirmation box of the push window, which keeps the Push button off until it is ticked. The token of the login is the only identity sent. One new window text in all eight languages, 10 new tests.

## [0.2.0] - A light copy travels with a push, a model opens in the URDF editor, the trash can be compared in the 3D view, the libraries can be checked for drift and a golden URDF set is shared, all off by default

- **A light copy travels with a push (off by default):** `push_lite` (`stl` or `glb`) and `lite_ratio` in the saved settings, or `--cli push --lite stl|glb [--lite-ratio R]`, add `<mesh>.lite.stl` or `<mesh>.lite.glb` next to every full mesh; the URDF keeps pointing at the full one. The GLB (`glb.py`) shares vertices and uses no compression library.
- **Open a model in the URDF editor (off by default):** `open_in_urdf_editor` in the saved settings shows the button; `--cli open-in-urdf-editor ... [--launch]` does the same. The model is written as a URDF with its parts at the home pose and its meshes copied into a work folder (`urdf_handoff_dir`), the model folder is not touched, and HYDRA-UMC-EDITOR-URDF is started on the file with `--open` (it must be a git checkout next to the others, or `urdf_editor_path`).
- **Compare with the trash in the 3D view (off by default):** `diff_overlay` in the saved settings adds a Compare button to the trash window; the version kept there is laid over the current part, semi-transparent.
- **`--cli sync-libraries --check`** exits with 1 when the target library has drifted from the master, for a script or CI.
- **The golden URDF set:** the rotation a placement is written with is checked against the same files as HYDRA-UMC-EDITOR-URDF and HYDRA-UMC-PHYSICS-REPLICA (`tests/golden/`, `tests/test_golden_urdf.py`).
- Six new window texts in all eight languages.

## [0.1.9] - A lighter copy of a part, the before and after of a part, one model library for both apps and the unit of a model from its metadata

- **A lighter copy of a part (`--cli lite`):** vertices are merged cell by cell on a grid that is searched so that about the wanted share of the triangles is left (`--ratio`, or `lite_ratio` in the saved settings, 0.2 by default); the copy goes to `.lite/<part>` in the model folder, which is hidden and so not listed as a part, and the original is never touched. The copy keeps the outline and the size of the part but is not promised to be a closed mesh, so it is for looking at, not for printing. The push to the catalog is unchanged: it still sends the full parts.
- **The before and after of a part (`--cli diff`):** a part is compared with the version `.trash/` kept before its last change (or the entry named with `--entry`): triangles, size, centre shift and volume, and with `--svg` a picture with both versions laid over each other from the top, the front and the side. Nothing is written to the model folder.
- **One model library for both apps (`--cli sync-libraries`):** the two library folders are compared by content and one is brought in line with the other (`--master`, `--target`). By default it only prints the plan; with `--apply` the missing and different files are copied, a replaced file is first kept in `.sync-backup/` of the target, and nothing is ever deleted (files only in the target are reported and left alone).
- **The unit of a model comes from its `metadata.json`:** `"unit": "mm"` or `"m"` decides whether the meshes of a model are in millimeters, both when the home pose is placed and when a robot is sent to the catalogue. A small part in millimeters (a screw, a nozzle of less than 5 mm) is no longer taken for meters. Only when the model declares no unit is the size of the mesh used to guess it, as before.
- 15 new tests (237 in all).

## [0.1.8] - A robot or machine is pushed to the catalog assembled, with a Force box in the push window, and the universal README

- **A robot or machine is pushed to the catalog assembled:** when the model is uploaded to the server catalog, each part's joint now carries its home-pose position and rotation from the kinematics of the `HYDRA-UMC-SUITE` checkout (the placement the assembled view already shows, in meters and radians) instead of the identity, so the model no longer arrives as a pile at the origin. If that placement is not known (no `HYDRA-UMC-SUITE` next to the checkout, or a model it has no kinematics for) the push is still refused, and `--allow-stacked-push` / the Force box still send it; parts without a known placement are named in the warning. 4 new tests (222 in all).
- **A "Force" box in the push window:** the push window has a box (off by default, with its text in all eight languages) that sends a robot or machine model to the catalog although its parts would arrive stacked at the origin, the same as `--allow-stacked-push` on the command line.
- **A robot or machine is no longer pushed to the catalog by default:** its parts are stored in their own link frames, so the pushed model arrived as a pile at the origin with no joints. The push is now refused with a clear message for those categories (independent pieces such as heated beds are unaffected); `push --allow-stacked-push` (or `allow_stacked=True` in code) sends it anyway, and the existing warnings about skipped parts and mesh problems are unchanged.
- **The assembled view only runs the kinematics code of a real git checkout:** the editor imports Python from the `HYDRA-UMC-SUITE` folder next to the saved ecosystem root, so it now does so only if that folder has a `.git` entry, and the folder is on `sys.path` only while the import runs instead of for the rest of the process.
- **README in the universal layout:** the README and its seven translations follow the layout that the four families share (22 sections in a fixed order), with an architecture picture and a repository-structure picture drawn from `docs/architecture.json` and `docs/structure.json`; the CI validator checks both pictures and the file tree.

- **The layout of the README is checked in the CI:** the validator runs `tools/universal_readme_check.py` and lists, as a warning, what differs from the universal layout of the README.

## [0.1.7] - A mesh check before a push and restore from `.trash/` and empty it

- **A mesh check before a push.** `mesh_check.py` reads each part and reports triangles without area, coordinates that are not numbers, a mesh that is not closed (edges that belong to one triangle or to more than two), faces that point inwards, stored normals that disagree with the winding of most faces and a size that looks like the wrong unit; `push_warnings()` lists the findings per part before anything is uploaded. Vectorised with numpy; tested on a cube in both orientations, with a missing face, with damaged triangles and in the wrong unit.
- **Restore from `.trash/` and empty it.** A new window dialog lists what is in the selected model's `.trash/` (newest first), restores an entry under its original name (a free `_copyN` name when that one is taken, so nothing is overwritten) and empties the trash after an explicit confirmation. Emptying never deletes for good: the files move to `.trash-emptied/<stamp>/`. Texts in the eight languages.
- **Bounding boxes are measured once.** `model_bounds()` and `assembled_bounds()` parsed every STL of a model again at each selection (seconds with the larger models). The box of a part is kept by path, modification time and size (at most 512 parts), so a part that is edited, replaced or transformed is read again and an unreadable one is tried again when its file changes.
- **An error inside a window slot no longer vanishes or crashes the window.** Every slot of the bridge is guarded: the traceback goes to a rotating log in the home folder (`.hydra_umc_editor_stl.log`, 256 KiB, two backups) and the status bar says what happened and where the log is, in the eight languages.
- The maturity is `scaffolding` in the manifest and the eight READMEs, as `docs/MATURITY_CRITERIA.md` already says: of its four exit criteria only the mesh validation is verified by tests today (units and dimensional limits, recorded provenance and a version check in the build test are not), so the project does not claim `functional` yet.
- Building no longer changes the version; raising it is the explicit `bump` command (`python tools/hydra_project_tool.py bump`). The build scripts only report the version they built, and CI fails if a build script runs a bump.
- The build and run scripts use the Python of the `.venv` directly instead of an activate script, and create the venv with the `py` launcher when there is one; CI fails if a script activates a venv.
- The banner follows the animated style of the ecosystem banners, with the name, the kind and the technologies of the project.
- Added `tools/hydra_project_tool.py`: the same `validate`, `test`, `version`, `status` and `bump` commands in every repository. The checks run with `HYDRA_UMC_CI=1` and fail if the version changes; only `bump` changes it.

## [0.1.6] - Damaged files and odd server answers no longer crash the editor

- **Saved files:** a settings file, a `part_colors.json` or a model `metadata.json` that is not valid UTF-8 made the editor raise instead of starting with an empty value; all three are now treated like any other damaged file.
- **Truncated STL files:** a binary STL cut short (its header promises more triangles than the file holds) was read without complaint as a smaller mesh, so transforming it saved a shorter part, and adding or replacing a part with it was accepted. Such files are now refused, and the original is left untouched.
- **Server push:** a login or push answer that is not a JSON object (a proxy or captive-portal page, `null`, a list), an error body that is not an object, or a token or slug that is not text, ended in an unhandled exception; each is now a readable push error.
- 108 new tests (194 in all, 82 % line coverage, up from 61 %): the `--cli` commands, part-name confinement and links that point outside the model, finite-value checks of transforms, backups in the trash, SUITE placements and their quaternions, STL geometry placement, and a local server answering badly.

## [0.1.5]

- Build version synchronized with `hydra-umc.project.json` and the repository-native version source.
- The licence is written as GPL-3.0-or-later in every header and in the package metadata.

## [0.1.4] - Backups are not parts, part names stay inside the model, honest push

- **Backup copies are no longer parts:** every transform, replace or remove leaves a copy in the model's `.trash/` folder, and the part list included those copies, so the viewer drew old versions on top of the real part and a push uploaded them. Hidden folders are skipped when a model is loaded.
- **Part names stay inside the model:** transform, replace, remove and add refuse absolute names, `..` segments and links that lead outside the model folder, and `add` only accepts `.stl` names; a category or model name that climbs out of the library is not a model.
- **Non-finite values are refused:** a NaN or infinite translation, rotation or scale (or a result that would overflow) is rejected before the part is touched.
- **Safer writes:** the STL, `part_colors.json` and the settings file are written to a temporary file and replaced atomically; a corrupt or truncated STL and file-system errors are reported as messages instead of leaving the operation half done.
- **Copying a part from a sub-folder** (`parts/foo.stl`) now creates `parts/foo_copy.stl` instead of a file in the model root.
- **Push is honest about what it does:** parts that are not `.stl` are reported, an upload above the server's 50 MB limit is refused before it is sent, and robots or machines (whose parts are stored in their own link frame) trigger a warning because they arrive without joints. The password can come from `HYDRA_UMC_PASSWORD` or a prompt instead of `--password`, and `--host https://...` is accepted.
- **Docs:** README (all languages), CLI reference and manifest describe the push limits and the transform order, and the push messages exist in all 8 languages (86 tests).

## [0.1.3] - Portuguese interface; the pure-logic tests no longer need Qt

- **Portuguese interface:** `pt` joins the other seven languages in `i18n.py` (83 keys with the same placeholders as English) and the language menu offers `Português`. A README_por.md joins the other seven.
- **Translation tests:** `tests/test_i18n.py` checks that every language has exactly the English keys and the same `{placeholders}`, that the language menu lists every table, and that an unknown language or key falls back safely.
- **Qt-free test run:** `test_stl_geometry.py` and `test_qt_gui.py` skip themselves when PySide6 (the optional `gui` extra) is not installed, so `pip install .[dev]` runs the whole pure-logic suite (catalog discovery, STL operations, part colors, catalog push) on a machine with no Qt. 74 tests in all.

## [0.1.2] - The move gizmo only exists where its axes are the part's own

- The move gizmo is hidden and cannot start a drag while the assembled view is on,
  including when the move tool was already selected before switching views. In the
  assembled view a part sits in world coordinates while the transform is applied in
  the part's own coordinates, so the gizmo only works in the raw view where both agree.

## [0.1.1] - Basic Qt style

- The app now uses Qt Quick's Basic style. The native Windows style ignores
  custom control backgrounds and logged a warning for each one.

## [0.1.0] - Machines and robots open correctly assembled; right-drag pans

- **Assembled view fixed.** Rendering the real viewer showed machines upside
  down and robot links displaced: Quick 3D did not apply the placement's
  quaternion the way the source kinematics define it (and for a symmetric
  rotation such as the UR arms, conjugating it changed nothing). The
  placement is now baked into each part's vertices with a plain matrix
  product (`StlGeometry.placement`), and the model keeps an identity
  transform. Checked against renders of the CNC, PnP, UR5e and AR4.
- **Right mouse button pans.** Holding the right button and dragging moves
  the view through the 3D space; the left button still orbits, the wheel
  zooms. The pan resets when another model is loaded.

## [0.0.9] - Delete a part straight from the left-hand list

- Every row of the parts list now has a trash button. It selects the row's
  part and opens the same confirmation as the toolbar's delete; the STL is
  moved to `.trash/`, never erased permanently.

## [0.0.8] - Robots, CNC, PnP and laser now open already assembled

Those models' STL parts are each stored in their own local link frame, so
they used to open as a pile. `assembly.py` now asks the sibling
HYDRA-UMC-SUITE checkout's own kinematics (`render/kinematics.py`,
`render/pnp_rig.py` - read, never copied) where every link sits at the
machine's home pose and shows the parts there (display only; nothing is
written to any STL). A new "Assembled view" toolbar button switches back
to the raw parts, which is where Move/Pin editing happens. Also fixed the
camera/gizmo size floors, which assumed millimeter-scale parts and hid
meter-scale ones (a 0.5 m robot). With no SUITE checkout next to this
one, or an unknown model, it simply keeps showing the raw parts.

## [0.0.7] - Icon toolbar that really floats

Feedback on 0.0.6: the toolbar sat fixed in a corner and used text
buttons. It is now a compact, semi-transparent panel you drag anywhere
inside the 3D view by its grip handle (kept within the view's bounds),
and every button is an icon (bundled SVGs in `qml/icons/`) with the
translated name as a hover tooltip, so all 7 languages still read
correctly.

## [0.0.6] - Floating viewer toolbar, move gizmo, and one-at-a-time variant view

Live report from the project owner: heated beds, vacuum tables and racks
showed one giant plate with every other variant piled underneath it, and
robots looked badly assembled. Those three categories hold independent,
mutually exclusive size variants (never one assembly), while a robot/CNC/
PnP/laser model's STL parts are each stored in their own local frame -
this tool has no joint data, so assembling them is a manual job.

- Heated beds, vacuum tables and racks (`is_independent_parts_category()`)
  now show only the selected variant in the 3D view instead of every one
  overlapping at the same origin.
- New floating toolbar inside the 3D view: Select, Move, Edit
  (rotate/scale), Color, Add, Delete, Pin, Copy, Paste, Cut.
- Move shows a real draggable 3-axis gizmo on the selected part (screen-
  space axis drag, live preview only); Pin writes the accumulated move plus
  the Edit rotate/scale permanently through the existing
  `transform_part()` (original kept in `.trash/`), so a badly assembled
  robot can be fixed once by hand and stays fixed.
- Copy snapshots the part's bytes; Paste adds it under a non-colliding
  name (`<name>_copy.stl`, `_copy2`, ...), also into a different model;
  Cut is copy + move to `.trash/`.
- Honest caveat: the gizmo's appearance and drag feel could only be
  checked headlessly (loads with no QML errors), not visually - its size
  and calibration may need tuning on a real display.

## [0.0.5] - Real bug: the 3D viewer showed nothing at all

Live report from the project owner: the 3D view stayed completely
blank, even with a model's parts loaded (the parts list itself worked
fine). Root cause: the orbit camera's own `parent.parent`/
`parent.parent.parent` chains in `qml/Main.qml` were one hop short of
the `Item` that actually owns `camPitch`/`camYaw`/`camZoom` (the camera
lives inside `View3D` -> `Node`, one level deeper than the sibling
`MouseArea` those same property names were copied from) - both the
camera's own position and rotation silently evaluated against
`undefined`, producing a `NaN` transform the renderer had nothing valid
to draw. Fixed by giving that `Item` a real `id` and referencing it
directly everywhere instead of a fragile parent-chain hop count.

## [0.0.4] - Push an edited/added model to a running server's catalog

Until now this tool only ever edited STUDIO's/SUITE's own bundled model
libraries directly on local disk - there was no way to hand a model over
to a running HYDRA-UMC-SERVER's own live model-submission catalog (the
same real `POST /api/models/submit` HYDRA-UMC-EDITOR-URDF already uses
for URDF robots). That endpoint's contract is URDF-shaped, but the parts
this tool edits are plain, un-jointed STL meshes - closed the gap by
wrapping a model's own editable parts in the smallest real URDF that
contract already accepts (one root link, one child link per part joined
by a `fixed` joint at the identity origin, since each part's actual
position is already baked into its own STL vertices).

- `catalog_push.py` (new) - `build_assembly_urdf()` + `ServerClient`
  (login, then push, mirroring EDITOR-URDF's own client).
- New "Push to server..." dialog (host/port/admin login/category/
  overwrite) and `--cli push` subcommand, both routed through the same
  real `catalog_push.py`.
- Runs on a background `QThread` (this app has no asyncio event loop),
  same discipline EDITOR-URDF's own upload panel already documents.

## [0.0.3] - A real 3D viewer with pick-to-select, per-part color, replace and delete

The right column used to be a stack of boxed forms (transform/replace/
remove/add) with no 3D view at all - the project owner's own explicit
request was a real, big 3D viewer with a tool panel, not more forms.

- `stl_geometry.py` (new) - a real `QQuick3DGeometry` that loads an
  actual part's own triangles straight from its STL file (via
  numpy-stl), exposed to QML as `StlGeometry { source: "..." }`. 5 new
  tests.
- Main.qml's right column is now a real Qt Quick 3D `View3D` - every
  editable part of the selected model rendered as its own `Model`,
  mouse-drag orbit + wheel zoom, camera auto-framed on the model's own
  real combined bounding box (`stl_ops.py`'s new `model_bounds()`, 4 new
  tests) so a 400mm robot base and a 5mm screw both frame correctly.
  Click a part in the 3D view (real picking via `View3D.pick()`) to
  select it - same selection the parts list already drove, now two-way.
- `part_colors.py` (new) - a real per-model `part_colors.json` sidecar
  (7 new tests) - a binary STL carries no reliable color of its own, and
  writing one into the mesh bytes wouldn't render anywhere real (this
  ecosystem's own Three.js viewers don't interpret that convention
  either), so this is an honest, real EDITOR-STL-only color annotation
  today. Selected part gets a `ColorDialog` in the new slim tool panel;
  the selected part's own material is drawn lighter in the 3D view so
  it's visible which one is picked.
- The old boxed transform/replace/add forms moved into that same slim
  tool panel instead of being dropped - still real, still functional,
  just no longer the dominant layout.
- Propagating a part's own saved color into HYDRA-UMC-STUDIO/HYDRA-UMC-
  SUITE's own live 3D viewers is real, separate, cross-repo future work
  this does not attempt - see `part_colors.py`'s own header comment.

## [0.0.2] - A real About dialog

Added a real About dialog (same visual pattern HYDRA-UMC-UPDATER's own
Main.qml already established for this ecosystem's PC tools), opened via
a new header button - shows the app's own real version
(`EditorBridge.appVersion`), author/email/license, and a link to this
repo's own GitHub page. Full 7-language translations. A dedicated,
larger 3D viewer with per-part selection/color/replace/delete (the
project owner's own explicit next request) is real, substantial future
work, not attempted here.

## [0.0.1] - First real, working scaffold

- `model_catalog.py` - real, read-only discovery of both of the
  ecosystem's own model libraries (HYDRA-UMC-STUDIO's own
  `public/models/`, HYDRA-UMC-SUITE's own `assets/meshes/`), listing
  every real category/model/part folder and file actually present on
  disk, plus each model's own `metadata.json`/`catalog.json` when one
  exists.
- `stl_ops.py` - real STL mutation via `numpy-stl` (the same library
  HYDRA-UMC-SUITE's own `render/mesh.py` already depends on): transform
  (translate/rotate/scale real vertex data), replace, remove and add a
  part. Nothing is ever permanently deleted - `remove_part()`/
  `replace_part()` move the real original file into that model's own
  `.trash/` subfolder first.
- `main.py` - a stdlib+numpy-stl-only `--cli` (`categories`, `models`,
  `parts`, `transform`, `replace`, `remove`, `add`), no Qt import at all
  on that path.
- `qt_gui.py`/`qml/Main.qml` - the default windowed launch, sharing
  HYDRA-UMC-UPDATER's own real visual component set (`GameButton`/
  `GameCombo`/`SectionPanel`, dark cyan/blue/amber/red theme) rather than
  a separately designed UI, per the project owner's own request.
- Real test coverage (`tests/`) for `model_catalog.py`/`stl_ops.py`
  against real, generated STL fixtures - no GUI/hardware needed.
