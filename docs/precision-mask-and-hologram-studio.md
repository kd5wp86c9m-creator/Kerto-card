# KERTO Studio — Precision Selection, Alpha Masks & Hologram Layers

## Product requirement

The editor must let a user select an exact region of the card artwork and apply transparency, cut-outs, overlays, or a holographic treatment only inside that region. The selection is spatially precise and non-destructive: pixels outside the selected mask must remain unchanged.

This is a first-class capability of the existing KERTO graphic studio. It must be integrated without replacing or regressing the current studio.

## Core interaction

1. Open a card design and enter **Selection & Effects**.
2. Choose a selection tool:
   - Freehand brush selection (paint a mask with finger or Apple Pencil)
   - Polygon/lasso selection (tap points or draw a closed contour)
   - Rectangle and ellipse
   - Color-range / magic-wand selection with adjustable tolerance and contiguous mode
   - Object/subject selection as an assisted option, never as the only method
3. Refine the selection:
   - Add to selection / subtract from selection
   - Expand / contract edge
   - Feather / soften edge
   - Invert selection
   - Show mask overlay, monochrome mask, or transparent checkerboard preview
   - Undo/redo each mask operation
4. Apply an operation to the selected area only:
   - Set alpha/transparency (0–100%)
   - Erase to transparent
   - Restore original pixels
   - Place an image, texture, foil or effect inside the selection
   - Create a separate effect layer from the selection
5. Save the mask with the project so it remains editable after closing and reopening.

## Hologram and security-effect layers

Holograms must be independent editable layers with their own geometry and mask, not flattened into the base artwork.

Layer properties:
- Position, scale, rotation, perspective/warp and clipping mask
- Opacity and blend mode
- Hologram material preset (rainbow diffraction, micro-line, guilloche, metallic foil, reflective stripe, custom PNG texture)
- Highlight direction / angle and intensity for on-screen preview
- Optional animated preview for tilt/angle changes
- Lock, hide, duplicate, reorder and rename
- Clip to the selected region or to a saved mask
- Export a transparent PNG overlay as well as a flattened proof

A user can, for example, draw around a small security patch on the card, set only that patch's base artwork alpha to 0%, then position a holographic PNG or material layer in exactly the same region. The rest of the card remains untouched.

## Precision and document model

- Use a document coordinate system independent of screen zoom and device scale.
- Store selections as vector paths where possible and raster alpha masks at document resolution for pixel-accurate operations.
- Store masks non-destructively and reference them from layers.
- Keep original imported assets immutable; edits are represented as layers, masks and operations.
- Support zoom, pan, rotation, snapping, alignment guides and pixel-level edge refinement.
- Maintain a deterministic export pipeline so the preview and exported PNG/PDF use the same mask geometry.
- Preserve full alpha transparency in PNG export; do not substitute a white background.
- PDF export must preserve transparency where supported by the selected PDF renderer and clearly warn if a print workflow requires flattening.

## Suggested project data model

Each layer should have a stable ID, type, transform, visibility, lock state, opacity, blend mode, optional source asset, and optional mask reference. A mask stores its coordinate space, dimensions, source operation history, and alpha data or vector contours. Effects reference masks rather than destructively modifying the source image.

Example conceptual layer types:
- artwork
- image
- text
- vector_shape
- alpha_mask
- hologram_material
- hologram_texture
- foil_overlay
- security_pattern

The project file must retain editable source assets and mask data; exports are derived outputs.

## Quality and acceptance criteria

- Selecting a small region and changing its alpha does not alter any pixel outside the mask.
- The user can refine an edge and see the result at high zoom.
- The user can undo, redo, invert, save, reopen and continue editing a mask.
- A hologram layer can be clipped to a selection and moved independently without changing the base artwork.
- Transparent PNG export retains the intended alpha channel and exact document dimensions.
- Layer order and mask references survive project save/reopen.
- Touch and Apple Pencil interactions remain responsive while zoomed in.
- Existing card templates, studio tools and exports continue to work.

## Implementation sequence

1. Define the shared document/layer/mask model and coordinate transforms.
2. Build the native iOS selection canvas with zoom/pan and freehand/polygon tools.
3. Implement non-destructive alpha masks, refinement, undo/redo and project persistence.
4. Add PNG alpha export and automated tests proving pixels outside a mask are unchanged.
5. Add hologram material/texture layers clipped to masks, with transform and blend controls.
6. Integrate the native editor with the existing web studio through a versioned project format; preserve backward compatibility.
7. Add print proofs and device-specific output profiles only after validating real printer behavior.

## Important distinction: visual hologram vs physical security foil

A software hologram layer creates a convincing visual preview and printable artwork. It cannot by itself create a genuine optical security hologram. A physical holographic foil/overlay, laminate, or specialist printing process is a separate production step. The UI must label digital previews honestly and must not imply that a normal printed image is a tamper-proof security feature.
