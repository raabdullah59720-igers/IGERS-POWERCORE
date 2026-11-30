TERRAVEX — NON-OVERLAP DRAWING UPGRADE
======================================

Included
--------
TERRAVEX_NONOVERLAP_UPGRADE.lsp

What it does
------------
The tool converts each separately selected design group into a uniquely named
AutoCAD block, then places the groups side-by-side using a clearance value you
choose. It retains the original entity layers inside each block and places the
block references on separate TVX_LAYOUT_REF_* layers.

This prevents independently selected design groups from occupying the same
drawing coordinates after organization.

IMPORTANT LIMITATION
--------------------
The supplied DWG is a binary DWG file. Its design objects may not contain
reliable metadata identifying which objects belong to each source design.
Therefore this upgrade does NOT guess or automatically classify objects.
You must select one complete design group at a time when prompted. Do not
select two overlapping designs together as one group.

HOW TO USE
----------
1. Open TERRAVEX-ANNOTATED-3D-MASSING-REVIEW-R12.dwg in AutoCAD.
2. Immediately use SAVEAS and create a working copy. Keep the original unchanged.
3. Type APPLOAD, browse to TERRAVEX_NONOVERLAP_UPGRADE.lsp, and load it.
4. Type TVXSEPARATE and press Enter.
5. Enter the required clear gap (drawing units; default is 1000).
6. Select the first complete design group and press Enter.
7. Select the next complete design group and press Enter.
8. Repeat until all groups have been processed. Press Enter on an empty
   selection prompt to finish.
9. Inspect the layout in Model Space, then save the working copy.

BEHAVIOUR / SAFETY
------------------
- Each group receives a unique block name: TVX_DESIGN_SET_01, _02, etc.
- Existing block names are not overwritten; a suffix is added if needed.
- Original layers within the selected groups are retained.
- New block references are placed on TVX_LAYOUT_REF_* layers.
- The command does not save the DWG automatically.
- Run on a copy first. Use UNDO immediately if the result is not as expected.
- Works with AutoCAD on Windows with Visual LISP / ActiveX support.
- It is not a DWG repair utility and cannot recover geometry already lost
  before this tool is run.
