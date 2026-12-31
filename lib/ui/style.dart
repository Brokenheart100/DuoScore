import 'package:flutter/material.dart';

const teal = Color(0xff116b60),
    ink = Color(0xff192f32),
    muted = Color(0xff586c71),
    paper = Color(0xfff7f9f8),
    line = Color(0xffdce4e2),
    mint = Color(0xffdef2eb);

class Brand extends StatelessWidget {
  const Brand({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: teal,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.music_note_rounded,
          size: 25,
          color: Colors.white,
        ),
      ),
      if (!compact) ...[
        const SizedBox(width: 10),
        const Text(
          'DuoScore',
          style: TextStyle(
            color: ink,
            fontFamily: 'Segoe UI',
            fontSize: 21,
            fontWeight: FontWeight.w700,
            letterSpacing: -.7,
          ),
        ),
      ],
    ],
  );
}
