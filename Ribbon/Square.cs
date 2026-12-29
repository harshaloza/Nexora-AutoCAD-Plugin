using System;
using Autodesk.AutoCAD.ApplicationServices;
using Autodesk.AutoCAD.DatabaseServices;
using Autodesk.AutoCAD.EditorInput;
using Autodesk.AutoCAD.Geometry;
using Autodesk.AutoCAD.GraphicsInterface;
using Autodesk.AutoCAD.Runtime;

public sealed class NexoraSquare : DrawJig {
    private Point3d center, cursor;
    private Matrix3d ucs;
    private double x, y;

    protected override SamplerStatus Sampler(JigPrompts prompts) {
        JigPromptPointOptions options = new JigPromptPointOptions("\nSpecify length and width: ");
        options.BasePoint = center.TransformBy(ucs);
        options.UseBasePoint = true;
        options.Cursor = CursorType.CrosshairNoRotate;
        options.UserInputControls = UserInputControls.Accept3dCoordinates;
        PromptPointResult point = prompts.AcquirePoint(options);
        if (point.Status != PromptStatus.OK) return SamplerStatus.Cancel;
        Point3d next = point.Value.TransformBy(ucs.Inverse());
        if (next.IsEqualTo(cursor)) return SamplerStatus.NoChange;
        cursor = next;
        x = Math.Abs(cursor.X-center.X);
        y = Math.Abs(cursor.Y-center.Y);
        return SamplerStatus.OK;
    }

    protected override bool WorldDraw(WorldDraw draw) {
        if (x > 0 && y > 0) {
            Vector3d a = new Vector3d(x/2, y/2, 0);
            Vector3d b = new Vector3d(-x/2, y/2, 0);
            Stroke(draw, center+a, center+b, center-a, center-b, center+a);
        }
        return true;
    }

    private void Stroke(WorldDraw draw, params Point3d[] points) {
            Point3dCollection corners = new Point3dCollection();
            foreach (Point3d p in points)
                corners.Add(p.TransformBy(ucs));
            draw.Geometry.Polyline(corners, Vector3d.ZAxis.TransformBy(ucs),
#if ACAD2007
                0);
#else
                IntPtr.Zero);
#endif
    }

    [LispFunction("NXQINPUT")]
    public static ResultBuffer Input(ResultBuffer args) {
        Editor ed = Application.DocumentManager.MdiActiveDocument.Editor;
        NexoraSquare jig = new NexoraSquare();
        Matrix3d original = ed.CurrentUserCoordinateSystem;
        // Older hosts apply Tab-locked components as absolute UCS values while
        // dragging. Put the local origin at the pick for the duration of Drag.
        Point3d pick = (Point3d)args.AsArray()[0].Value;
        jig.ucs = original * Matrix3d.Displacement(pick.GetAsVector());
        try {
            ed.CurrentUserCoordinateSystem = jig.ucs;
            jig.center = jig.cursor = Point3d.Origin;
            if (ed.Drag(jig).Status != PromptStatus.OK) return null;
        } finally {
            ed.CurrentUserCoordinateSystem = original;
        }
        return new ResultBuffer(new TypedValue((int)LispDataType.Double,jig.x),
                                new TypedValue((int)LispDataType.Double,jig.y));
    }
}
