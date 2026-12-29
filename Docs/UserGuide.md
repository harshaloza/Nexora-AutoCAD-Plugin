# Nexora Plugin user guide

[Setup and toolbar overview](../README.md)

## WireCut geometry preview

1. For loose segments first click **E** to run PEDIT. Use Join or Close as needed and finish the command. Keep the two profiles separate. Click **W** to open the preview settings.
2. Choose a mode and enter the vertical separation of the profile planes in mm. Use XY geometry drawn in mm. The preview uses the entered separation instead of entity elevations.
3. Choose **Select and simulate** and pick a curve near the desired start. For joined N or K paths, pick anywhere. W starts at the stored lead start and follows the vertices as drawn. Other open curves use the nearest endpoint.
4. In the local browser viewer, pause, scrub, switch views, rotate by dragging and zoom with the wheel. Playback time is illustrative.

| Mode | Geometry |
| --- | --- |
| Straight | One joined profile, identical XY on both planes. |
| Fixed taper | One closed bottom profile and an angle from vertical. The top expands unless inward is checked. Sampled offsets use mitered corners and may self-intersect. |
| Complex | Pick bottom first and then top. Use two open or two closed profiles. The preview starts paused so you can inspect the direction arrows. |

### Cut side in W

Choose **On profile** for zero offset. Otherwise enter a positive total XY offset per side in mm. No wire radius or spark gap is added automatically. Dashed lines show the original outlines. This setting is separate from the inward taper setting.

| Choice | Counterclockwise travel | Clockwise travel |
| --- | --- | --- |
| Cavity (inside) | Left | Right |
| Punch (outside) | Right | Left |

Cavity and Punch require simple closed profiles. Reversing travel preserves the selected inside or outside. Manual **Left** and **Right** work on open curves too and are relative to travel, so reversing travel changes the physical side. Arrows indicate travel in the XY top view. Both planes receive the same nominal XY offset. This sampled, mitered preview may self-intersect and is not a machine compensation calculation.

### Manual synchronization in Complex mode

1. Enable **Manual sync points** before selecting the profiles. Use object snaps for precise picks.
2. Click a point on bottom, then the corresponding point on top. Picks project to the respective curve. On closed loops the first pair defines the common start. Open curves use automatic endpoints, so pick only interior pairs.
3. Repeat for all important transitions. Type **U** at the bottom prompt to undo a pair. Press Enter at that prompt to finish. Do not repeat the start.
4. Check numbered links, direction arrows and starts before pressing Play. Crossed path order or repeated points block the preview. Run W again to re-pick. Within each interval, the two profiles follow equal fractions of their respective section lengths. Manual pairs replace automatic corner detection.

W checks the two selected colours before manual pairing. If one is yellow and one magenta, yellow goes to the top plane and magenta to the bottom regardless of click order. Other combinations follow pick order. Use Front view to check the planes. **Swap top / bottom** exchanges the two profiles and their sync points without reversing travel. **Restore planes** undoes that swap.

For joined leads, W keeps each outline's own direction, even if one is clockwise and the other anticlockwise. **Reverse travel** keeps the lead first and reverses the outlines together. Automatic synchronization matches the end of each lead, then corresponding corners when counts match. With manual synchronization, include the two entry points as a pair to lock their timing.

Other closed curves use matching winding. Ordinary open curves use endpoint directions. Automatic corner detection pairs turns over 5 degrees in order when counts match. Matching direction alone does not prove correct feature pairing. Regenerate older previews with W.

The preview writes an offline HTML file with sampled XY coordinates to the AutoCAD temporary folder. Its location is printed on the command line. Open that file in a current browser if it does not launch automatically. Delete it when no longer needed.

This is a visual geometry check only. It does not operate AutoCut, calculate compensated machine paths, check guide travel or clearances, generate NC files or send data to a machine. Use the actual machine software to verify the job.

## Profile arrows

A keeps the detected profile color on the label and leader. Both use ByLayer linetype and lineweight.

Click **A** and pick a curve where the arrow should point. Click beside the profile to position the bend in the leader. The horizontal label extends left or right automatically. For a different size, enter **H** at the placement prompt, specify the height and then place the label. The default is 3.5 drawing units.

Yellow (2) gives **TOP**, magenta (6) gives **BOTTOM**, and red (1) gives **STRAIGHT CUTTING**. Direct colours, ByLayer and exact matching RGB colours are supported. Other colours are left unlabelled. Use individual curves in a top view. The leader and text are separate objects on the current layer and do not track later changes to the profile. Undo reverses the placement.

## Taper annotation

T keeps the note colors and cyan border. All text and the border use ByLayer linetype and lineweight.

Click **T** and choose a note type. **Full Taper Note** uses the taper angle (0 to below 90 degrees), top height in mm and text height. It omits thickness. **Thickness Only** places a single white thickness label in a cyan box. Enter thickness in mm and text height in drawing units. The starting values are 7 degrees, 65 mm top height, 25 mm thickness and 3.5 text height. Check these for each job. Click **Place**, then pick the center of the note. Cancel or Esc before placement creates nothing.

Check **Include red straight cutting** only when needed. It starts unchecked each time. The full note creates four or five centered text objects and a cyan rectangular polyline on the current layer. The title is 30% taller. Yellow identifies the top profile, magenta the bottom profile and red straight cutting. Border size is calculated at placement using the current text style. Later manual text edits do not resize it. Undo removes the complete placement. The note records your inputs and does not measure or change cutting geometry.

## Separate joined curves

Select one or more polylines and click the red **X**. Alternatively, click X, select objects and press Enter. X runs AutoCAD's native EXPLODE command. A regular 2D boundary becomes separate lines and arcs, including any straight gap segments added by B. It does not restore previous layer assignments or deleted source objects. Use Undo to reverse the last operation. Select only the objects you want to explode, since this command also works on blocks and other compound objects.

## Pick a boundary

Click the purple **B**, then click inside an outline made from connected LINE and ARC entities. B selects the new closed polyline on the current layer. Its color, linetype and lineweight are automatically set to ByLayer, even when the drawing has explicit property overrides. The command line reports how many straight gap segments were added. After verifying the closed polyline, B removes only the lines and arcs used for that boundary. Other geometry stays in place. Locked source or current layers prevent replacement. Use Undo immediately to restore the originals.

B follows endpoints in the current space, skipping off and globally frozen layers. It chooses the smallest enclosing loop it finds. The default gap limit is 0.05 drawing units (0.05 mm for millimetre drawings). Inspect the result near closely spaced ends. Use simple horizontal outlines. Intersections without endpoints, branching networks, block contents, existing polylines and splines are outside this tool's scope.

## V - PDF 1:1

On the **Model** tab, click **V**, pick two opposite corners around the area to print, then choose a PDF filename. To run it separately, load `Commands/NXPDF.lsp` with APPLOAD and enter `NXPDF`.

One drawing unit prints as **1 mm**. Use a top view for flat parts and leave space around the edges for lineweights. V centers the selected window on portrait A4 (210 x 297 mm). Running object snaps are temporarily disabled while you pick the corners. You can zoom between picks. If the window exceeds the printable area, V stops without scaling it down. The drawing's page setup is restored after plotting.

Requires full AutoCAD 2007 or later with **DWG To PDF.pc3**. Print the PDF at **Actual size / 100%**. Disable Fit and check a known length on the print before using it as a template.

## C - Profile Check

Run **C** after cleaning up curves and before N, G, W or D. Select the profiles and click **C**, or click **C** first, select them and press Enter. Press Enter without selecting anything to check every visible curve in the current space. Borders and centre lines then appear as open ends, so selecting only the profiles gives a clearer result.

The command line shows the totals. C then zooms to the first problem and marks it with a cyan box. Red crosses mark the others. Press Enter for **Next**, or choose **Previous**, **Select** or **eXit**. Select ends the check with the curves at that problem selected. For a duplicate, only the extra copy is selected.

| Problem | Meaning | Usual fix |
| --- | --- | --- |
| Gap | Two loose ends more than 0.00001 and up to 0.5 drawing units apart. The size is shown. | B for line and arc gaps up to 0.05, or PEDIT Join in E |
| Open end | Nothing joins this end within 0.5 | Draw the missing edge or delete the stray curve |
| Branch | Three or more ends meet at one point | Delete the extra curve |
| Duplicate | A curve lies on another of the same length, within 0.001 | Choose Select, then press Delete |
| Tiny segment | A curve or polyline segment is shorter than 0.01. One entry is shown for each polyline. | Redraw or remove it |

Paths made by N, G and K stay open on purpose. C recognizes them and lists them as accepted lead paths. When the selection contains both yellow and magenta curves, C checks magenta separately, so top and bottom profiles can share edges without a warning.

C never edits geometry. The marks are temporary and disappear at the next redraw. The view stays at the last problem, so use Zoom Previous to go back. C skips layers that are off or frozen and does not look inside blocks. It does not find crossing curves, partly overlapping lines or an end that touches the middle of another curve. The last case appears as an open end.

## Convert to arcs

Save a copy first. S and P keep each source curve’s layer and color and set the new arcs’ linetype and lineweight to ByLayer. They remove each original after its replacement arcs pass checks. They scan model space, layouts and ordinary named blocks. Changing a block affects all its instances. Locked layers, external references, anonymous blocks and dynamic blocks are skipped. Check the command line for results.

If S finds no splines in an imported DXF, check Properties. P handles 2D polylines with at least 100 parameter intervals. Both buttons approximate geometry using a sampled fit with a default tolerance of 0.01 drawing units. Inspect the curves before saving.

## Export a DXF

In v2, AutoCAD 2004–2006 export 2004 DXF. Later targets use 2007 DXF. D checks the DXF version header before replacing an existing export.

1. Select the curves and annotations you want and click **D**. If you click D first, select them and press Enter. Include both the leader and label for A, and all text rows and the border for T. A selection window around the entire note works well.
2. Choose a folder, replace the suggested name with your filename and click **Save**. Cancel exits without exporting.
3. Check the command line for the saved path. Use a different name from the open drawing.

D exports lines, arcs, circles, ellipses, splines, helices and ordinary polylines. D also exports selected text, multiline text, leaders, dimensions and tolerance annotations. Block references and meshes are excluded. D leaves the source geometry unchanged. To export converted arcs, convert first and then select the new arcs.

## E - Edit Polyline

Click **E** and use native PEDIT. Press Enter to finish. E sets the edited polylines' linetype and lineweight to ByLayer and preserves the color assigned by PEDIT. When joining different colors, the resulting polyline has one color. Select the profile whose color you want to keep as the starting polyline. Use **L** if you also want color set to ByLayer. Typing PEDIT directly bypasses this automation.

## F - ByLayer Defaults

Click **F** once in the active drawing. No selection is needed. New objects use ByLayer color, linetype and lineweight unless a command explicitly assigns its own properties. Enter dimension text height and arrow size at the command line. Press Enter for 5 mm text and 10 mm arrows. F uses centered horizontal Standard text at scale 1, a 5 mm text gap, zero extension offset and 5 mm extension beyond the dimension line. Linear dimensions show up to two decimal places with trailing zeros hidden. F sets green text, dimension lines, extension lines and closed filled arrows as current dimension overrides. Choose Yes to also update unlocked dimensions in model space and paper layouts, or press Enter to keep existing objects unchanged. Blocks and ordinary text are unchanged. Dimension scale and fixed-height text styles can affect displayed sizes. Save the drawing to keep these defaults. Use **L** to update selected existing curves.

## L - Set ByLayer

Select curves and click **L**, or click **L** first, select curves and press Enter. Each curve inherits color, linetype and lineweight from its existing layer. The command skips locked layers and ignores text, blocks and meshes. It preserves polyline width and 3D thickness. One Undo restores the batch.

Explicit cutting colors will be replaced. If you use colors to identify top, bottom or straight cuts, check the layer colors before applying L.

## R - Resize

Select circles, squares and rectangles, then click **R**. Alternatively, click R first and select the objects. Include all four lines for each separate four-line outline. The dialog shows the number of eligible profiles. Enter the target circle diameter, square side length or rectangle width and height in mm. Leave a dimension blank to keep its current value on each object. Width follows the edge closest to horizontal, with positive slope used at exactly 45 degrees. Squares use the square side field. Click **OK** to apply or **Cancel** to leave the drawing untouched.

R keeps each center, rotation, color and layer. It accepts circles, closed four-vertex lightweight square and rectangular polylines and isolated sets of four connected straight lines in the XY plane. It skips locked objects, open cutouts, skewed outlines, curved outlines and joined leads. Only the selected outlines change. Nearby holes and cutouts stay in place. Undo restores the batch.

## G - Auto Lead

Select the start hole circle, then a different full circle or a line or arc in a connected outline. G previews the shortest horizontal or vertical lead from the hole center to that edge. If neither axis intersects the edge, no geometry changes. For a full circle, G joins the lead to four circular arcs. Both circles must be in the same XY plane. G follows the connected outline automatically. Pick Clockwise or Anticlockwise, then choose whether to extend the final segment by 0.5 mm. Press Enter twice for clockwise travel without overlap.

G accepts any input color and leaves the hole unchanged. It replaces the outline with one red (ACI 1) open polyline on the selected edge's layer with ByLayer linetype and lineweight. For imported DXFs, endpoints within 0.00001 drawing units can join. Use millimetre drawings. If a line overruns an arc endpoint by up to 0.01 mm, G can trim the line to the endpoint when it lies on the line. If the lead crosses another edge of the same outline before entry, choose a nearer edge. Undo restores the source curves. Run G separately for each hole. Use N for a custom lead direction.

## N - Lead In

### Auto Profile

Click **N**, select the hole circle, then select the target line or arc. You can also preselect one circle before clicking **N**. Choose travel direction and optional 0.5 mm overlap. N runs horizontally or vertically from the hole center to the selected edge and joins its outline. If several intersections are possible, the one nearest your click wins. You can select the far side even when the lead crosses a nearer edge. Check the cyan lead before accepting. A crossing does not split the nearer edge. If neither axis reaches the interior of the edge, use Manual. It keeps the hole intact and uses the selected edge's original color and layer with ByLayer linetype and lineweight. For the shortest horizontal or vertical lead and red output use G.

### Manual direction

1. Click **N** with no preselection and choose **Manual** at the first prompt. Pick the start point using Center snap for a hole.
2. Pick a second point to set the direction. The ray extends beyond this point.
3. Select the first LINE or ARC. The cyan preview ends where the ray hits the edge.
4. Select the remaining LINE and ARC segments of one closed profile in any order and press Enter. Including the first edge again is fine.
5. Press Enter for Clockwise or choose Anticlockwise.
6. Choose **Yes** for a 0.5 mm end overlap or press Enter for **No**. Use millimetre drawings. N extends the final line or arc itself by 0.5 mm past the entry without adding a vertex. An arc keeps its radius. If the next corner is closer than 0.5 mm, the extension continues past it on the same line or arc.

N splits the entry edge and joins the lead and outline into one open polyline. The path returns to the entry without retracing the lead. It uses the first edge's color and layer with ByLayer linetype and lineweight. One Undo restores the original segments. Run N separately for each profile.

Use connected edges in the same XY plane. For a joined polyline, use X first. A missed ray, endpoint hit, gap, branch or locked edge leaves the profile unchanged.

## K - Circle and Tab

All K profiles use ByLayer linetype and lineweight on the original circle layer. Normal produces yellow profiles. Square and Round produce red profiles.

Choose **Clockwise** or **Anticlockwise** for Normal, Square or Round. Both previews show green travel arrows. The cyan line marks the lead from the center. Neither preview color adds geometry. Changing direction keeps the same entry angle and reverses only the outline. Clockwise is the default. K remembers the last accepted direction in this drawing session.

### Normal

Select circles, open **K** and choose **Normal**. Set the entry angle with the slider or type a value from 0 to 360 degrees and press Tab. The default is 45 degrees. Check the full circle and entry detail, then click **Create Profile**. If no circles were preselected, select them and press Enter. K remembers the last mode and angle in this drawing session.

Normal keeps the original radius. Tab width and length are disabled in this mode. Each yellow polyline runs from the center to the chosen angle, follows four quarter arcs in the selected direction and stops at the entry point without retracing the lead. Undo restores the batch.

E still runs native PEDIT. Exporting the yellow polyline includes the radial segment.

### Red tab with live preview

Select one or more circles and click the red tab icon marked K. Choose Square (flat) or Round (semicircle). Drag the sliders for a live preview or type a value and press Tab. The left view uses the first selected circle or a sample if none is selected. The right view magnifies the tip. Cyan marks the lead in the preview only. The width and length sliders cover 0.01 to 10 mm. Type larger values directly. Enter the tab width, length beyond the rim and angle in degrees. Use millimetre drawings. The initial values are 0.5 mm wide, 0.5 mm long and 45 degrees. Click **Create Profile** to apply. K remembers the last accepted values in this drawing session.

Angles increase counterclockwise from world +X. Each circle becomes a red polyline starting at the center, going to the outer midpoint of the tip and following the outline in the selected direction back to that midpoint. The path stays open to avoid retracing the radius. Locked layers, tilted circles and circles no wider than the tab are skipped. Cancel leaves geometry unchanged. One Undo restores the batch.

The default tip is flat. Round creates an outward semicircle with radius equal to half the width. Length includes the rounded end and must be at least half the width. For example, 2 mm width and 1.5 mm length give a 1 mm tip radius and 1.5 mm total extension. Both shapes retain the single joined path from the center.

## Q - Center Square

Click **Q** and pick the center. In the two Dynamic Input fields beside the cursor, type the full length, press **Tab**, type the full width and press **Enter**. For example, **10 Tab 20 Enter** creates a 10 x 20 rectangle. Choose **Square** after picking the center to enter one side length.

The native sizing rectangle starts at the picked point. Q centers the finished outline on that point and restores the Dynamic Input settings. For a centered live outline and temporary guide instead, choose **Preview** before picking the center. Enter the length and width separately, or press Enter at the width prompt for a square. This mode is also used on versions without Dynamic Input.

Sizes are in drawing units. Q creates four separate lines without dimension labels. To try it separately, load `Commands/NXSQUARE.lsp` with APPLOAD and enter `NXSQUARE`.
