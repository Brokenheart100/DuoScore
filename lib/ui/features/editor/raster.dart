import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../data/services/app_log.dart';
import '../../../data/services/pdf_service.dart';
import '../../../i18n/translations.g.dart';

class PageRaster extends StatefulWidget {
  const PageRaster({
    super.key,
    required this.source,
    required this.index,
    required this.pixels,
    this.log,
  });
  final RasterSource source;
  final int index, pixels;
  final AppLog? log;
  @override
  State<PageRaster> createState() => _PageRasterState();
}

class _PageRasterState extends State<PageRaster> {
  int _generation = 0;
  ui.Image? _image;
  bool failed = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(PageRaster old) {
    super.didUpdateWidget(old);
    if (old.source != widget.source || old.index != widget.index) {
      _image?.dispose();
      _image = null;
      load();
    } else if (old.pixels != widget.pixels) {
      load();
    }
  }

  Future<void> load() async {
    final token = ++_generation;
    failed = false;
    ui.Image? image;
    Object? failure;
    StackTrace? stack;
    try {
      image = await widget.source.render(widget.index, widget.pixels);
    } catch (e, st) {
      failure = e;
      stack = st;
    }
    if (!mounted || token != _generation) {
      image?.dispose();
      return;
    }
    if (image == null) {
      widget.log?.warning(
        'render.failed',
        '页面渲染失败',
        data: {
          'page': widget.index + 1,
          'pixels': widget.pixels,
          'source': widget.source.runtimeType.toString(),
          if (failure == null) 'reason': 'empty',
        },
        error: failure,
        stackTrace: stack,
      );
    }
    setState(() {
      failed = image == null;
      _image?.dispose();
      _image = image;
    });
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => failed
      ? Center(
          child: IconButton(
            tooltip: context.t.reader.renderFailed,
            icon: const Icon(Icons.refresh),
            onPressed: () {
              load();
              setState(() {});
            },
          ),
        )
      : _image == null
      ? const Center(
          child: SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        )
      : RawImage(
          image: _image,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.medium,
        );
}
