import java.nio.file.*;
import java.io.*;
import java.util.*;
import java.util.function.Supplier;
import org.audiveris.omr.step.RunClass;
import org.audiveris.omr.sheet.*;
import org.audiveris.omr.sig.inter.*;
import org.audiveris.omr.glyph.Shape;
import org.audiveris.omr.ui.symbol.PrimusSymbols;

/** Audiveris 5.11 RunClass. The input is one normalized image per book. */
public class Extract extends RunClass {
    public Extract(Book book, SortedSet<Integer> ids) { super(book, ids); }
    static String read(Supplier<?> f) {
        try { return Objects.toString(f.get(), ""); }
        catch (RuntimeException e) { return ""; }
    }
    public static void main(String[] args) {
        for (var s : List.of(Shape.NOTEHEAD_BLACK, Shape.NOTEHEAD_VOID, Shape.WHOLE_NOTE))
            System.out.println(s + " " + Arrays.toString(new PrimusSymbols().getCode(s)));
    }
    public void process() {
        for (SheetStub stub : book.getStubs()) {
            Path out = Path.of(book.getInputPath().toString() + ".tsv");
            try (var w = Files.newBufferedWriter(out)) {
                w.write(stub.getMusicFamily().name() + "\t" + stub.getNumber() + "\n");
                w.write("id\tsystem\tstaff\tmeasure\tvoice\tchord\tx\ty\tw\th\tstep\toctave\talter\tshape\tgrade\tline\tspacing\tstem\trhythm\tglyph\n");
                int staffBase = 0;
                for (var sys : stub.getSheet().getSystems()) {
                    final int base = staffBase;
                    for (var inter : sys.getSig().inters(HeadInter.class)) {
                        var h = (HeadInter) inter;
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
                            }), read(() -> h.getGlyph().getId())) + "\n");
                    }
                    staffBase += sys.getStaves().size();
                }
            } catch (IOException e) { throw new UncheckedIOException(e); }
        }
    }
}
