import java.nio.file.*;
import java.io.*;
import java.util.*;
import java.util.function.Supplier;
import org.audiveris.omr.step.RunClass;
import org.audiveris.omr.sheet.*;
import org.audiveris.omr.sig.inter.*;
import org.audiveris.omr.glyph.Shape;
import org.audiveris.omr.ui.symbol.PrimusSymbols;
import static org.audiveris.omr.util.HorizontalSide.*;

/** Audiveris 5.11 RunClass. The input is one normalized image per book. */
public class DuoExtract extends RunClass {
    public DuoExtract(Book book, SortedSet<Integer> ids) { super(book, ids); }
    static String read(Supplier<?> f) {
        try { return Objects.toString(f.get(), ""); }
        catch (RuntimeException e) { return ""; }
    }
    public static void main(String[] args) {
        for (var s : List.of(Shape.NOTEHEAD_BLACK, Shape.NOTEHEAD_VOID, Shape.WHOLE_NOTE))
            System.out.println(s + " " + Arrays.toString(new PrimusSymbols().getCode(s)));
    }
    // AppContainer has no Shell "Personal" folder. Use the JDK filesystem
    // manager rooted in the private user.home for the batch process only.
    public static class IsolatedBatch {
        public static void main(String[] args) throws Exception {
            var toolkit = java.awt.Toolkit.getDefaultToolkit();
            var setter = java.awt.Toolkit.class.getDeclaredMethod(
                "setDesktopProperty", String.class, Object.class);
            setter.setAccessible(true);
            setter.invoke(toolkit, "Shell.shellFolderManager", "sun.awt.shell.ShellFolderManager");
            System.out.println("Private working directory: " +
                javax.swing.filechooser.FileSystemView.getFileSystemView().getDefaultDirectory());
            org.audiveris.omr.Main.main(args);
        }
    }
    public void process() {
        for (SheetStub stub : book.getStubs()) {
            Path out = Path.of(book.getInputPath().toString() + ".tsv");
            try (var w = Files.newBufferedWriter(out)) {
                w.write(stub.getMusicFamily().name() + "\t" + stub.getNumber() + "\n");
                w.write("id\tsystem\tstaff\tmeasure\tvoice\tchord\tx\ty\tw\th\tstep\toctave\talter\tshape\tgrade\tline\tspacing\tstem\trhythm\tglyph\tclef\tfifths\taccidental\toctaveShift\tclefId\tkeyId\ttieFrom\n");
                int staffBase = 0;
                int count = 0;
                for (var sys : stub.getSheet().getSystems()) {
                    final int base = staffBase;
                    var ties = new HashMap<Integer, String>();
                    for (var mark : sys.getSig().inters(SlurInter.class)) {
                        var slur = (SlurInter) mark;
                        if (!slur.isTie() || slur.getHead(RIGHT) == null) continue;
                        var start = slur.getHead(LEFT);
                        if (start == null && slur.getExtension(LEFT) != null)
                            start = slur.getExtension(LEFT).getHead(LEFT);
                        ties.merge(slur.getHead(RIGHT).getId(),
                            start == null ? "unknown" : "" + start.getId(), (a,b) -> "unknown");
                    }
                    for (var inter : sys.getSig().inters(HeadInter.class)) {
                        var h = (HeadInter) inter;
                        count++;
                        var r = h.getBounds();
                        var st = h.getStaff();
                        var ch = h.getChord();
                        var m = ch == null ? null : ch.getMeasure();
                        w.write(String.join("\t", "" + h.getId(), "" + sys.getId(),
                            read(() -> st == null ? null : base + sys.getStaves().indexOf(st) + 1),
                            read(() -> m.getStack().getPageId()), read(() -> ch.getVoice().getId()),
                            read(() -> ch.getId()), "" + r.x, "" + r.y, "" + r.width, "" + r.height,
                            read(h::getStep), read(h::getOctave),
                            read(() -> {
                                if (m == null || st == null) return null;
                                var key = m.getKey(st);
                                if (key == null) key = m.getKeyBefore(st);
                                return h.getAlteration(key == null ? null : key.getFifths());
                            }), read(h::getShape), read(h::getBestGrade),
                            read(() -> st.pitchPositionOf(h.getCenter())),
                            read(() -> st.getSpecificInterline()), read(() -> ch.getStem() != null ? 1 : 0),
                            read(() -> {
                                var stack = m.getStack();
                                if (stack.getExpectedDuration() == null || stack.getActualDuration() == null) return null;
                                return stack.getExpectedDuration().equals(stack.getActualDuration()) ? 1 : 0;
                            }), read(() -> h.getGlyph().getId()),
                            read(() -> m.getClefBefore(h.getCenter(), st).getShape()),
                            read(() -> {
                                var key = m.getKey(st);
                                if (key == null) key = m.getKeyBefore(st);
                                return key.getFifths();
                            }),
                            read(() -> h.getAccidental().getShape()),
                            read(() -> {
                                var shifts = new TreeSet<Integer>();
                                for (var mark : sys.getSig().inters(OctaveShiftInter.class)) {
                                    var shift = (OctaveShiftInter) mark;
                                    if (shift.getStaff() == st && shift.getBounds().getMinX() <= h.getCenter().x
                                        && shift.getBounds().getMaxX() >= h.getCenter().x)
                                        shifts.add(shift.getShift());
                                }
                                return shifts.size() == 1 ? shifts.first() : shifts.isEmpty() ? "" : "conflict";
                            }),
                            read(() -> m.getClefBefore(h.getCenter(), st).getId()),
                            read(() -> {
                                var key = m.getKey(st);
                                if (key == null) key = m.getKeyBefore(st);
                                return key.getId();
                            }), ties.getOrDefault(h.getId(), "")) + "\n");
                    }
                    staffBase += sys.getStaves().size();
                }
                w.write("END\t" + count + "\n");
            } catch (IOException e) { throw new UncheckedIOException(e); }
        }
    }
}
