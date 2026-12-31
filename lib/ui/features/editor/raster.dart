import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../data/services/pdf_service.dart';

class PageRaster extends StatefulWidget {
  const PageRaster({
    super.key,
    required this.source,
    required this.index,
    required this.pixels,
  });
  final RasterSource source;
  final int index, pixels;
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
    try {
      image = await widget.source.render(widget.index, widget.pixels);
    } catch (e) {
      debugPrint('页面渲染失败 $e');
    }
    if (!mounted || token != _generation) {
      image?.dispose();
      return;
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
            tooltip: '渲染失败，点击重试',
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
