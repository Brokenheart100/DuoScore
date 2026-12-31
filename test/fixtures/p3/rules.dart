import 'package:duoscore/domain/models/music.dart';

typedef Row = Map<String, dynamic>;

class Rule {
  const Rule(
    this.name,
    this.rows,
    this.expected, {
    this.edits = const [],
    this.issues = const {},
  });
  final String name;
  // Each row overrides the default head. Expected columns are pitch, symbol and signed dots.
  final List<Row> rows;
  final String expected;
  final List<MusicEdit> edits;
  final Map<int, String> issues;
  List<Head> heads() => [
    for (final (i, r) in rows.indexed)
      Head({
        'id': '$i',
        'uid': 'n$i',
        'system': 1,
        'staff': 1,
        'voice': 1,
        'measure': '1',
        'x': 10.0 + i * 10,
        'clef': 'G_CLEF',
        'line': 6,
        'fifths': 0,
        ...r,
      }),
  ];
}

const f = {'line': 3};
const sharp = {'line': 3, 'accidental': 'SHARP'};
const bass = {'line': 0, 'clef': 'F_CLEF'};
const g = MusicEdit.naming(1, Naming.custom('G4'));
const rules = [
  Rule('高音谱号中线', [
    {'line': 0},
  ], 'B4:7:0'),
  Rule('高音谱号下加线', [{}], 'C4:1:0'),
  Rule('低音谱号中线', [bass], 'D3:2:-1'),
  Rule('低音谱号上加线', [
    {'clef': 'F_CLEF', 'line': -6},
  ], 'C4:1:0'),
  Rule('行中换谱号', [{}, bass, {}], 'C4:1:0 D3:2:-1 C4:1:0'),
  Rule(
    '同形新谱号终止修正',
    [
      {'clefId': 'a'},
      {'clefId': 'a'},
      {'clefId': 'b'},
    ],
    'C4:1:0 E2:3:-2 C4:1:0',
    edits: [MusicEdit.clef('n1', 'F')],
  ),
  Rule(
    '双谱表隔离与下一个谱号',
    [
      {},
      f,
      {'staff': 2},
      bass,
      {},
    ],
    'C4:1:0 A2:6:-2 C4:1:0 D3:2:-1 C4:1:0',
    edits: [MusicEdit.clef('n1', 'F')],
  ),
  Rule('调号升 F', [
    {'line': 3, 'fifths': 1},
  ], 'F#4:♯4:0'),
  Rule('降 B 与还原调号', [
    {'line': 0, 'fifths': -1},
    {'line': 0},
  ], 'Bb4:♭7:0 B4:7:0'),
  Rule('临时升号小节内沿用', [sharp, f], 'F#4:♯4:0 F#4:♯4:0'),
  Rule('降号与还原', [
    {'accidental': 'FLAT'},
    {'accidental': 'NATURAL'},
    {},
  ], 'Cb4:♭1:0 C4:1:0 C4:1:0'),
  Rule('临时变音小节边界', [
    sharp,
    {'measure': '2', 'line': 3},
  ], 'F#4:♯4:0 F4:4:0'),
  Rule('变音按八度隔离', [
    sharp,
    {'line': -4},
  ], 'F#4:♯4:0 F5:4:1'),
  Rule('还原抵消调号', [
    {'line': 3, 'fifths': 1, 'accidental': 'NATURAL'},
    {'line': 3, 'fifths': 1},
  ], 'F4:4:0 F4:4:0'),
  Rule(
    '调号手工修正及结束',
    [
      f,
      f,
      {'line': 3, 'fifths': -1},
    ],
    'F#4:♯4:0 F#4:♯4:0 F4:4:0',
    edits: [MusicEdit.key('n0', 1)],
  ),
  Rule('跨小节延音与下一起音', [
    sharp,
    {'measure': '2', 'tieFrom': '0', 'line': 3},
    {'measure': '2', 'line': 3},
  ], 'F#4:♯4:0 F#4:♯4:0 F4:4:0'),
  Rule(
    '延音起点缺失',
    [
      {'tieFrom': 'unknown'},
    ],
    'C4:1:0',
    issues: {0: 'tie'},
  ),
  Rule(
    '延音继承修正结果',
    [
      {},
      {'tieFrom': '0'},
    ],
    'D5:2:1 D5:2:1',
    edits: [MusicEdit.pitch('n0', 'D5')],
  ),
  Rule('八度线上移', [
    {'octaveShift': '1'},
  ], 'C5:1:1'),
  Rule('十五度线下移', [
    {'octaveShift': '-2'},
  ], 'C2:1:-2'),
  Rule('八度和变音已解析', [
    {
      'step': 'F',
      'octave': 5,
      'line': 3,
      'alter': 1,
      'accidental': 'SHARP',
      'fifths': 1,
      'octaveShift': '1',
      'shiftResolved': true,
    },
  ], 'F#5:♯4:1'),
  Rule('变音未解析', [
    {
      'step': 'F',
      'octave': 4,
      'line': 3,
      'alter': 0,
      'alterResolved': false,
      'fifths': 1,
    },
  ], 'F#4:♯4:0'),
  Rule(
    '移位冲突',
    [
      {'octaveShift': 'conflict'},
    ],
    '-',
    issues: {0: 'shift unknownPitch'},
  ),
  Rule('多声部同一时刻', [
    {'voice': 2, 'line': 0},
    {'voice': 1, 'x': 10},
  ], 'B4:7:0 C4:1:0'),
  Rule(
    '跨声部临时变音',
    [
      sharp,
      {'line': 3, 'voice': 2},
    ],
    'F#4:♯4:0 F#4:♯4:0',
    issues: {1: 'ambiguousVoice'},
  ),
  Rule('跨谱表用实际谱号', [
    {'chord': 7},
    {'chord': 7, 'staff': 2, 'clef': 'F_CLEF', 'line': 0},
  ], 'C4:1:0 D3:2:-1'),
  Rule(
    '跨谱表延音歧义',
    [
      {},
      {'tieFrom': '0', 'staff': 2, 'voice': 2},
    ],
    'C4:1:0 C4:1:0',
    issues: {1: 'ambiguousStaff ambiguousVoice'},
  ),
  Rule(
    '未知声部',
    [
      {'voice': null},
    ],
    'C4:1:0',
    issues: {0: 'unknownVoice'},
  ),
  Rule(
    '谱号证据冲突',
    [
      {'step': 'E', 'octave': 2, 'clef': 'F_CLEF', 'pdfClef': 'G', 'alter': 0},
      {},
    ],
    'C4:1:0 C4:1:0',
    issues: {0: 'clefConflict'},
  ),
  Rule(
    '符头与音高不符',
    [
      {'step': 'D', 'octave': 4, 'alter': 0},
    ],
    'D4:2:0',
    issues: {0: 'geometry'},
  ),
  Rule(
    '无谱表和谱号',
    [
      {'staff': null, 'clef': null},
    ],
    '-',
    issues: {0: 'unknownStaff unknownClef unknownPitch'},
  ),
  Rule(
    '歧义变音传播至还原',
    [
      {'accidental': 'conflict'},
      {},
      {'accidental': 'NATURAL'},
    ],
    '- - C4:1:0',
    issues: {0: 'accidental unknownPitch', 1: 'accidental unknownPitch'},
  ),
  Rule(
    '线间位置不可靠',
    [
      {'line': 5.49},
    ],
    '-',
    issues: {0: 'offGrid unknownPitch'},
  ),
  Rule('固定调等音拼写', [
    {'accidental': 'SHARP'},
    {'line': 5, 'accidental': 'FLAT'},
  ], 'C#4:♯1:0 Db4:♭2:0'),
  Rule('固定调上下两重八度点', [
    {'line': -8},
    {'line': 20},
  ], 'C6:1:2 C2:1:-2'),
  Rule(
    '自定义 G4 参考点',
    [
      {},
      {'line': 2},
      f,
    ],
    'C4:4:-1 G4:1:0 F4:♭7:-1',
    edits: [g],
  ),
  Rule(
    '自定义降调',
    [
      {'line': 0, 'accidental': 'FLAT'},
    ],
    'Bb4:1:1',
    edits: [MusicEdit.naming(1, Naming.custom('Bb3'))],
  ),
  Rule(
    '首调已确认',
    [
      {'line': 3, 'fifths': 1},
    ],
    'F#4:7:-1',
    edits: [MusicEdit.naming(1, Naming.movable('G4'))],
  ),
  Rule(
    '首调未确认',
    [{}],
    'C4:?',
    edits: [MusicEdit.naming(1, Naming.movable())],
    issues: {0: 'tonality'},
  ),
  Rule(
    '首调缺少调号',
    [
      {'fifths': null, 'alter': 0},
    ],
    'C4:?',
    edits: [MusicEdit.naming(1, Naming.movable())],
    issues: {0: 'tonality'},
  ),
  Rule(
    '首调转调后需确认',
    [
      {'line': 2, 'fifths': 1},
      {},
    ],
    'G4:1:0 C4:?',
    edits: [MusicEdit.naming(1, Naming.movable('G4'))],
    issues: {1: 'tonality'},
  ),
  Rule('固定调不跟随调号', [
    {'line': 2, 'fifths': 1},
    {'line': 2, 'fifths': 2},
  ], 'G4:5:0 G4:5:0'),
  Rule(
    '区间结束不包含右端',
    [
      {},
      {'measure': '2'},
      {'measure': '3'},
    ],
    'C4:1:0 C4:4:-1 C4:1:0',
    edits: [MusicEdit.naming(2, Naming.custom('G4'), end: 3)],
  ),
  Rule(
    '新设置取代旧设置',
    [
      {},
      {'measure': '2'},
      {'measure': '3'},
    ],
    'C4:4:-1 C4:1:0 C4:1:0',
    edits: [g, MusicEdit.naming(2, Naming.fixed())],
  ),
  Rule(
    '重升提示',
    [
      {'accidental': 'DOUBLE_SHARP'},
    ],
    'C##4:♯♯1:0',
    issues: {0: 'complexAlter'},
  ),
  Rule(
    '重降提示',
    [
      {'accidental': 'DOUBLE_FLAT'},
    ],
    'Cbb4:♭♭1:0',
    issues: {0: 'complexAlter'},
  ),
  Rule(
    '谱号证据缺失不截断修正',
    [
      {},
      {'clef': null},
      {},
      bass,
    ],
    'E2:3:-2 E2:3:-2 E2:3:-2 D3:2:-1',
    edits: [MusicEdit.clef('n0', 'F')],
  ),
  Rule(
    '旧 PDF 字形不覆盖新引擎事件',
    [
      {'pdfClef': 'G', 'pdfClefX': 1},
      {'clef': 'F', 'pdfClef': 'G', 'pdfClefX': 1},
    ],
    'C4:1:0 E2:3:-2',
    issues: {1: 'clefConflict'},
  ),
  Rule('作用域不跨谱表串变音', [
    sharp,
    {'line': 3, 'staff': 2},
  ], 'F#4:♯4:0 F4:4:0'),
  Rule('调号变化前的临时变音失效', [
    sharp,
    {'line': 3, 'fifths': -1},
  ], 'F#4:♯4:0 F4:4:0'),
  Rule(
    '自定义升调与双八度',
    [
      {'line': -11, 'accidental': 'SHARP'},
    ],
    'F#6:1:2',
    edits: [MusicEdit.naming(1, Naming.custom('F#4'))],
  ),
  Rule(
    '多声部延音不污染新声部',
    [
      sharp,
      {'line': 3, 'voice': 2, 'tieFrom': '0', 'measure': '2'},
      {'line': 3, 'voice': 2, 'measure': '2'},
    ],
    'F#4:♯4:0 F#4:♯4:0 F4:4:0',
    issues: {1: 'ambiguousVoice'},
  ),
];
