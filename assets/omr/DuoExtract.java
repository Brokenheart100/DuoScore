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
    // Sample each five-line staff in its own coordinates, including small
    // mid-measure clefs that the rhythm/measure builder may have discarded.
    // Eight samples per space fit the vertical profile in one machine word.
    record Symbol(String shape, long[] ink, long area, int count) {}
    record Match(String shape, int x, double score, java.awt.Rectangle box) {}
    static final int UNIT = 8;
    static List<Symbol> templates() throws IOException {
        var result = new ArrayList<Symbol>();
        try (var stream = DuoExtract.class.getResourceAsStream("/res/Bravura.otf")) {
            if (stream == null) return result;
            var font = java.awt.Font.createFont(java.awt.Font.TRUETYPE_FONT, stream);
            for (boolean treble : new boolean[]{true, false}) {
                for (int size : new int[]{21, 23, 25, 26, 28, 30, 32, 34}) {
                    var mask = new java.awt.image.BufferedImage(32, 64, java.awt.image.BufferedImage.TYPE_BYTE_GRAY);
                    var g = mask.createGraphics();
                    g.setFont(font.deriveFont((float) size));
                    g.setRenderingHint(java.awt.RenderingHints.KEY_TEXT_ANTIALIASING,
                        java.awt.RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
                    g.drawString(treble ? "\uE050" : "\uE062", 0, 32 + (treble ? UNIT : -UNIT));
                    g.dispose();
                    var columns = new long[32];
                    long area = 0;
                    int width = 0, count = 0;
                    for (int x = 0; x < 32; x++) {
                        for (int y = 0; y < 64; y++) {
                            if (mask.getRaster().getSample(x, y, 0) < 100) continue;
                            columns[x] |= 1L << y;
                            area |= 1L << y;
                            width = x + 1;
                        }
                    }
                    // Omit the two rows straddling each staff line.
                    for (int y = 16; y <= 48; y += UNIT) area &= ~(3L << (y - 1));
                    for (int x = 0; x < width; x++) {
                        columns[x] &= area;
                        count += Long.bitCount(columns[x]);
                    }
                    if (count > 30) result.add(new Symbol(treble ? "G" : "F",
                        Arrays.copyOf(columns, width), area, count));
                }
            }
        } catch (java.awt.FontFormatException e) {
            throw new IOException(e);
        }
        return result;
    }
    // Learn only full-size, engine-confirmed header signs. Scale around
    // the second/fourth line, masking both the source and target staff lines.
    static List<Symbol> sampleHeader(java.awt.image.Raster pixels, String kind,
            java.awt.Rectangle box, double spacing, double middle) {
        boolean treble = kind.equals("G");
        double origin = treble ? 1 : -1;
        var result = new ArrayList<Symbol>();
        for (double ratio : new double[]{.65, .7, .75, .8, .85, .9, 1}) {
            int width = (int)Math.round(box.width * UNIT * ratio / spacing);
            if (width < 8 || width > 32) continue;
            var ink = new long[width];
            long area = 0;
            int count = 0;
            for (int j = 0; j < 64; j++) {
                double target = (j - 31.5) / UNIT;
                double source = origin + (target - origin) / ratio;
                if (onLine(target) || onLine(source)) continue;
                int y = (int)(middle + spacing * source);
                if (y < box.y || y >= box.y + box.height) continue;
                area |= 1L << j;
                for (int k = 0; k < width; k++) {
                    int x = box.x + (int)((k + .5) * box.width / width);
                    if (pixels.getSample(x, y, 0) < 156) {
                        ink[k] |= 1L << j;
                        count++;
                    }
                }
            }
            if (count > 45) result.add(new Symbol(kind, ink, area, count));
        }
        return result;
    }

    static boolean onLine(double y) {
        return Math.abs(y) < 2.13 && Math.abs(y - Math.rint(y)) < .125;
    }

    static void learnHeaders(Sheet sheet, java.awt.image.Raster pixels, List<Symbol> symbols) {
        var seen = new HashSet<String>();
        for (var sys : sheet.getSystems()) {
            for (var inter : sys.getSig().inters(ClefInter.class)) {
                var staff = inter.getStaff();
                if (staff == null || staff.getLineCount() != 5) continue;
                String kind = inter.getShape() == Shape.G_CLEF ? "G"
                    : inter.getShape() == Shape.F_CLEF ? "F" : null;
                if (kind == null || seen.contains(kind)) continue;
                double s = staff.getSpecificInterline();
                var box = inter.getBounds();
                if (box.x > staff.getAbscissa(LEFT) + 3 * s || !pixels.getBounds().contains(box)
                        || box.width < 1.8 * s || box.width > 3.6 * s
                        || Math.abs(box.height / s - (kind.equals("G") ? 7.2 : 3.5)) > 1) continue;
                double centre = staff.pitchToOrdinate(inter.getCenter().x, 0);
                var learned = sampleHeader(pixels, kind, box, s, centre);
                if (!learned.isEmpty()) {
                    symbols.addAll(learned);
                    seen.add(kind);
                }
            }
        }
    }

    static TreeMap<Integer, Match> scan(Staff staff, java.awt.image.Raster pixels, List<Symbol> symbols) {
        if (staff.getLineCount() != 5) return new TreeMap<>();
        return scan(pixels, symbols, staff.getAbscissa(LEFT), staff.getAbscissa(RIGHT),
            staff.getSpecificInterline(), x -> staff.pitchToOrdinate(x, 0));
    }
    static TreeMap<Integer, Match> scan(java.awt.image.Raster pixels, List<Symbol> symbols,
            int left, int right, double spacing, java.util.function.DoubleUnaryOperator middle) {
        var events = new TreeMap<Integer, Match>();
        left = Math.max(0, left);
        right = Math.min(pixels.getWidth(), right);
        double unit = spacing / UNIT;
        if (unit < 1 || right <= left) return events;
        long[] strip = new long[(int)((right - left) / unit)];
        for (int i = 0; i < strip.length; i++) {
            int x = (int)(left + (i + .5) * unit);
            double mid = middle.applyAsDouble(x);
            for (int j = 0; j < 64; j++) {
                int y = (int)(mid + (j - 31.5) * unit);
                if (y >= 0 && y < pixels.getHeight() && pixels.getSample(x, y, 0) < 156)
                    strip[i] |= 1L << j;
            }
        }
        for (int i = 0; i < strip.length; i++) {
            int x = (int)Math.round(left + i * unit);
            for (var t : symbols) {
                if (i + t.ink.length > strip.length) continue;
                int overlap = 0, actual = 0;
                for (int k = 0; k < t.ink.length; k++) {
                    long observed = strip[i + k] & t.area;
                    overlap += Long.bitCount(observed & t.ink[k]);
                    actual += Long.bitCount(observed);
                }
                double score = 2.0 * overlap / (actual + t.count);
                if (score < .72) continue;
                var prior = events.lastEntry();
                if (prior != null && x - prior.getKey() < 2 * spacing) {
                    if (prior.getValue().score >= score) continue;
                    events.pollLastEntry();
                }
                int top = Long.numberOfTrailingZeros(t.area);
                int bottom = 64 - Long.numberOfLeadingZeros(t.area);
                int y = (int)Math.floor(middle.applyAsDouble(x) + (top - 32) * unit);
                var box = new java.awt.Rectangle(x, y, (int)Math.ceil(t.ink.length * unit),
                    (int)Math.ceil((bottom - top) * unit));
                events.put(x, new Match(t.shape, x, score, box));
            }
        }
        return events;
    }
    // A run of ledger notes warrants a finer local search, never a switch
    // based on pitch alone. Require stronger evidence on this extra pass.
    static void recheckLedgerRuns(SystemInfo system, java.awt.image.Raster pixels,
            List<Symbol> symbols, Map<Staff, TreeMap<Integer, Match>> scans) {
        var ledger = new HashMap<Staff, TreeSet<Integer>>();
        for (var head : system.getSig().inters(HeadInter.class)) {
            var st = head.getStaff();
            if (st == null || st.getLineCount() != 5 || !scans.containsKey(st)) continue;
            if (Math.abs(st.pitchPositionOf(head.getCenter())) >= 5.75)
                ledger.computeIfAbsent(st, k -> new TreeSet<>()).add(head.getCenter().x);
        }
        for (var row : ledger.entrySet()) {
            var st = row.getKey();
            int s = st.getSpecificInterline();
            var found = scans.get(st);
            int checked = -1;
            for (int x : row.getValue()) {
                if (x <= checked || row.getValue().subSet(x, true, x + 10*s, true).size() < 3) continue;
                checked = x + 5*s;
                int start = Math.max(st.getAbscissa(LEFT), x - 12*s);
                int end = Math.min(st.getAbscissa(RIGHT), x + 2*s);
                for (double offset : new double[]{-.08*s, .08*s}) {
                    var local = scan(pixels, symbols, start, end, s,
                        at -> st.pitchToOrdinate(at, 0) + offset);
                    for (var match : local.values()) {
                        if (match.score < .80 || match.x >= x
                                || !found.subMap(match.x-2*s, match.x+2*s).isEmpty()) continue;
                        found.put(match.x, match);
                    }
                }
            }
        }
    }

    public void process() {
        for (SheetStub stub : book.getStubs()) {
            Path out = Path.of(book.getInputPath().toString() + ".tsv");
            try (var w = Files.newBufferedWriter(out)) {
                w.write(stub.getMusicFamily().name() + "\t" + stub.getNumber() + "\n");
                w.write("id\tsystem\tstaff\tmeasure\tvoice\tchord\tx\ty\tw\th\tstep\toctave\talter\tshape\tgrade\tline\tspacing\tstem\trhythm\tglyph\tclef\tfifths\taccidental\toctaveShift\tclefId\tkeyId\ttieFrom\tclefX\tvisualClef\tvisualX\tonset\n");
                var pixels = javax.imageio.ImageIO.read(book.getInputPath().toFile()).getRaster();
                var symbols = templates();
                learnHeaders(stub.getSheet(), pixels, symbols);
                int staffBase = 0;
                int count = 0;
                for (var sys : stub.getSheet().getSystems()) {
                    final int base = staffBase;
                    var scans = new HashMap<Staff, TreeMap<Integer, Match>>();
                    var signs = new HashMap<Staff, TreeMap<Integer, ClefInter>>();
                    for (var staff : sys.getStaves()) {
                        scans.put(staff, scan(staff, pixels, symbols));
                        signs.put(staff, new TreeMap<>());
                    }
                    for (var inter : sys.getSig().inters(ClefInter.class)) {
                        var sign = (ClefInter) inter;
                        var row = signs.get(sign.getStaff());
                        if (row != null) row.merge(sign.getCenter().x, sign,
                            (a,b) -> a.getBestGrade() >= b.getBestGrade() ? a : b);
                    }
                    recheckLedgerRuns(sys, pixels, symbols, scans);
                    // Emit signs independently, including courtesy clefs after the last note.
                    for (var staff : sys.getStaves()) {
                        var boxes = new ArrayList<java.awt.Rectangle>();
                        for (var sign : signs.get(staff).values()) boxes.add(sign.getBounds());
                        for (var match : scans.get(staff).values()) {
                            if (boxes.stream().noneMatch(b -> b.intersects(match.box))) boxes.add(match.box);
                        }
                        for (var box : boxes) {
                            var b = box.intersection(pixels.getBounds());
                            if (!b.isEmpty()) w.write("CLEF\t" + b.x + "\t" + b.y + "\t" + b.width + "\t" + b.height + "\n");
                        }
                    }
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
                        var r = h.getBounds();
                        var st = h.getStaff();
                        var ch = h.getChord();
                        var m = ch == null ? null : ch.getMeasure();
                        var event = signs.containsKey(st) ? signs.get(st).floorEntry(h.getCenter().x) : null;
                        var sign = event == null ? null : event.getValue();
                        var image = scans.containsKey(st) ? scans.get(st).floorEntry(h.getCenter().x) : null;
                        // The curl of a missed small G clef can also be classified as a head.
                        if (image != null && image.getValue().shape.equals("G")
                                && h.getCenter().x - image.getKey() < st.getSpecificInterline()
                                && Math.abs(st.pitchPositionOf(h.getCenter()) - 2) < 1.5) continue;
                        count++;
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
                            read(() -> sign == null ? m.getClefBefore(h.getCenter(), st).getShape() : sign.getShape()),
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
                            read(() -> sign == null ? m.getClefBefore(h.getCenter(), st).getId() : sign.getId()),
                            read(() -> {
                                var key = m.getKey(st);
                                if (key == null) key = m.getKeyBefore(st);
                                return key.getId();
                            }), ties.getOrDefault(h.getId(), ""),
                            read(() -> sign.getBounds().x),
                            image == null ? "" : image.getValue().shape,
                            image == null ? "" : image.getKey().toString(),
                            read(() -> ch.getTimeOffset())) + "\n");
                    }
                    staffBase += sys.getStaves().size();
                }
                w.write("END\t" + count + "\n");
            } catch (IOException e) { throw new UncheckedIOException(e); }
        }
    }
}
