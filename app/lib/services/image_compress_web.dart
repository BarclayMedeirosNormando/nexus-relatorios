import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:web/web.dart' as web;

const int _maxSide = 1600;
const double _quality = 0.8;
const int _keepJpegUnder = 1200 * 1024; // JPEG ate ~1,2 MB passa sem mexer.

bool _isJpeg(Uint8List b) =>
    b.length > 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF;

Future<Uint8List> compressPhotoBytes(Uint8List bytes) async {
  if (bytes.isEmpty) return bytes;
  if (_isJpeg(bytes) && bytes.length <= _keepJpegUnder) return bytes;

  String? url;
  try {
    final blob = web.Blob([bytes.toJS].toJS);
    url = web.URL.createObjectURL(blob);

    final img = web.HTMLImageElement();
    final loaded = Completer<void>();
    img.onload = ((web.Event _) {
      if (!loaded.isCompleted) loaded.complete();
    }).toJS;
    img.onerror = ((web.Event _) {
      if (!loaded.isCompleted) loaded.completeError('decode');
    }).toJS;
    img.src = url;
    await loaded.future.timeout(const Duration(seconds: 20));

    final w = img.naturalWidth;
    final h = img.naturalHeight;
    if (w <= 0 || h <= 0) return bytes;

    final longest = w > h ? w : h;
    final scale = longest > _maxSide ? _maxSide / longest : 1.0;
    final tw = (w * scale).round();
    final th = (h * scale).round();

    final canvas = web.HTMLCanvasElement()
      ..width = tw
      ..height = th;
    final ctx = canvas.getContext('2d') as web.CanvasRenderingContext2D;
    ctx.fillStyle = '#ffffff'.toJS;
    ctx.fillRect(0, 0, tw, th);
    ctx.drawImage(img, 0, 0, tw, th);

    final done = Completer<web.Blob?>();
    canvas.toBlob(
      ((web.Blob? b) {
        if (!done.isCompleted) done.complete(b);
      }).toJS,
      'image/jpeg',
      _quality.toJS,
    );
    final out = await done.future.timeout(const Duration(seconds: 20));
    if (out == null) return bytes;

    final buffer = await out.arrayBuffer().toDart;
    final result = buffer.toDart.asUint8List();
    if (result.isEmpty) return bytes;
    // So troca se for JPEG valido e (menor ou o original nao era JPEG).
    if (_isJpeg(result) && (!_isJpeg(bytes) || result.length < bytes.length)) {
      return result;
    }
    return bytes;
  } catch (e) {
    debugPrint('Conversao de foto falhou, enviando original: $e');
    return bytes;
  } finally {
    if (url != null) web.URL.revokeObjectURL(url);
  }
}
