import 'dart:typed_data';

import 'image_compress_stub.dart'
    if (dart.library.js_interop) 'image_compress_web.dart' as impl;

/// Converte a foto para JPEG (maximo ~1600 px, qualidade ~80%) antes do envio.
///
/// - Web (PWA): usa o decodificador do proprio navegador, que entende HEIC/HEIF
///   (fotos de iPhone) quando o aparelho suporta. Fotos JPEG ja pequenas passam
///   sem alteracao.
/// - Outras plataformas, ou se a conversao falhar: devolve os bytes originais.
Future<Uint8List> compressPhotoBytes(Uint8List bytes) =>
    impl.compressPhotoBytes(bytes);
