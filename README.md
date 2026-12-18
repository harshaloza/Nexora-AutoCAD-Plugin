# Nexora Plugin

AutoCAD 2007 for Windows. The **Nexora Plugin** toolbar appears at the top of AutoCAD with seven buttons.

## First-time setup or repair

1. Keep all plugin files in one folder. On this PC the folder is **D:\MY PROJECT\Nexora Plugin**.
2. Open AutoCAD 2007 and wait until a drawing is open. Press Esc twice to finish any active command.
3. In File Explorer, double-click **Restore Toolbar.vbs** once.
4. Look for **S**, **P**, **D**, **B**, **X**, **A** and **W** at the top. The toolbar loads automatically on future starts. No APPLOAD or typing is needed.

Repeat setup after moving the folder or changing AutoCAD profiles. Keep the folder available when AutoCAD starts.

## Which button should I use?

| Button | Action | What to select |
| --- | --- | --- |
| Blue S | Replace splines with circular arcs | Nothing. Processes the drawing. |
| Green P | Replace dense 2D polylines with arcs | Nothing. Processes the drawing. |
| Purple B | Replace lines and arcs with a closed polyline | Click inside the loop. |
| Orange D | Save selected curves as an AutoCAD 2007 DXF | Select just the curves to export. |
| Red X | Explode joined curves into separate segments | Select the polylines to separate. |
| Blue A | Add a profile arrow and label | Click a curve and place the leader elbow. |
| W | PEDIT or animated WireCut preview | Pick one profile or a bottom/top pair. |

### WireCut geometry preview

1. Click **W**. For loose segments choose **PEDIT profile**, use native Join or Close as needed, finish PEDIT, then click W again. PEDIT edits your drawing. Keep the two profiles separate.
2. Choose a mode and enter the vertical separation of the profile planes in mm. Use XY geometry drawn in mm. The preview uses the entered separation instead of entity elevations.
3. Choose **Select and simulate** and pick a curve near the desired start. For an open curve this chooses the nearest endpoint.
4. In the local browser viewer, pause, scrub, switch views, rotate by dragging and zoom with the wheel. Playback time is illustrative.

| Mode | Geometry |
| --- | --- |
| Straight | One joined profile, identical XY on both planes. |
| Fixed taper | One closed bottom profile and an angle from vertical. The top expands unless inward is checked. Sampled offsets use mitered corners and may self-intersect. |
| Complex | Pick bottom first and then top. Use two open or two closed profiles. The preview starts paused so you can inspect the direction arrows. |

#### Manual synchronization in Complex mode

1. Enable **Manual sync points** before selecting the profiles. Use object snaps for precise picks.
2. Click a point on bottom, then the corresponding point on top. Picks project to the respective curve. On closed loops the first pair defines the common start. Open curves use automatic endpoints, so pick only interior pairs.
3. Repeat for all important transitions. Type **U** at the bottom prompt to undo a pair. Press Enter at that prompt to finish. Do not repeat the start.
4. Check numbered links, direction arrows and starts before pressing Play. Crossed path order or repeated points block the preview. Run W again to re-pick. Within each interval, the two profiles follow equal fractions of their respective section lengths. Manual pairs replace automatic corner detection.

W checks the two selected colours before manual pairing. If one is yellow and one magenta, yellow goes to the top plane and magenta to the bottom regardless of click order. Other combinations follow pick order. Use Front view to check the planes. **Swap top / bottom** exchanges the two profiles and their sync points without reversing travel. **Restore planes** undoes that swap.

Closed curves use matching winding. Open curves use endpoint directions as a heuristic. **Reverse both** changes travel direction together. For automatic mode, turns over 5 degrees are paired in order when counts match. When counts differ or no interior corners are detected, only start and finish are linked. Matching direction alone does not prove correct feature pairing. Regenerate older previews with W.

The preview writes an offline HTML file with sampled XY coordinates to the AutoCAD temporary folder. Its location is printed on the command line. Open that file in a current browser if it does not launch automatically. Delete it when no longer needed.

This is a visual geometry check only. It does not operate AutoCut, calculate compensated machine paths, check guide travel or clearances, generate NC files or send data to a machine. Use the actual machine software to verify the job.

### Profile arrows

Click **A** and pick a curve where the arrow should point. Click beside the profile to position the bend in the leader. The horizontal label extends left or right automatically. For a different size, enter **H** at the placement prompt, specify the height and then place the label. The default is 3.5 drawing units.

Yellow (2) gives **TOP**, magenta (6) gives **BOTTOM**, and red (1) gives **STRAIGHT CUTTING**. Direct colours, ByLayer and exact matching RGB colours are supported. Other colours are left unlabelled. Use individual curves in a top view. The leader and text are separate objects on the current layer and do not track later changes to the profile. Undo reverses the placement.

### Separate joined curves

Select one or more polylines and click the red **X**. Alternatively, click X, select objects and press Enter. X runs AutoCAD's native EXPLODE command. A regular 2D boundary becomes separate lines and arcs, including any straight gap segments added by B. It does not restore previous layer assignments or deleted source objects. Use Undo to reverse the last operation. Select only the objects you want to explode, since this command also works on blocks and other compound objects.

### Pick a boundary

Click the purple **B**, then click inside an outline made from connected LINE and ARC entities. The new closed polyline appears on the current layer, selected over the original curves. The command line reports how many straight gap segments were added. After verifying the closed polyline, B removes only the lines and arcs used for that boundary. Other geometry stays in place. Locked source or current layers prevent replacement. Use Undo immediately to restore the originals.

B follows endpoints in the current space, skipping off and globally frozen layers. It chooses the smallest enclosing loop it finds. The default gap limit is 0.05 drawing units (0.05 mm for millimetre drawings). Inspect the result near closely spaced ends. Use simple horizontal outlines. Intersections without endpoints, branching networks, block contents, existing polylines and splines are outside this tool's scope.

### Convert to arcs

Save a copy first. S and P remove each original after its replacement arcs pass checks. They scan model space, layouts and ordinary named blocks. Changing a block affects all its instances. Locked layers, external references, anonymous blocks and dynamic blocks are skipped. Check the command line for results.

If S finds no splines in an imported DXF, check Properties. P handles 2D polylines with at least 100 parameter intervals. Both buttons approximate geometry using a sampled fit with a default tolerance of 0.01 drawing units. Inspect the curves before saving.

### Export a DXF

1. Select the desired curves and click **D**. If you click D first, select curves and press Enter.
2. Choose a folder, replace the suggested name with your filename and click **Save**. Cancel exits without exporting.
3. Check the command line for the saved path. Use a different name from the open drawing.

D exports lines, arcs, circles, ellipses, splines, helices and ordinary polylines. Blocks, text and meshes are excluded. D leaves the source geometry unchanged. To export converted arcs, convert first and then select the new arcs.

## If the toolbar is missing

- Right-click an empty toolbar area and look under **CUSTOM** for **Nexora Plugin**. Enable it if hidden.
- Close extra AutoCAD sessions after saving your work. Run **Restore Toolbar.vbs** again with one AutoCAD 2007 drawing open.
- The installer uses the CUSTOM menu group and writes **custom.mnl** beside custom.cui. If you already have a different custom.mnl, preserve it. For manual setup, append the following two lines to that file using your actual plugin path, then restart AutoCAD.

~~~lisp
(load "D:/MY PROJECT/Nexora Plugin/Nexora.lsp")
(nx:toolbar "D:/MY PROJECT/Nexora Plugin")
~~~

To disable automatic loading, close AutoCAD and remove only the Nexora startup lines from custom.mnl. If the file contains only the Nexora Plugin startup marker and launcher, you can rename it to custom.mnl.disabled.
