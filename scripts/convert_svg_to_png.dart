import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image/image.dart' as img;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';

void main() async {
  await convertSvgToPng(
    'assets/icon/gudangin_icon.svg',
    'assets/icon/gudangin_icon.png',
    1024,
  );
  await convertSvgToPng(
    'assets/icon/gudangin_icon_foreground.svg',
    'assets/icon/gudangin_icon_foreground.png',
    1024,
  );
  print('Conversion complete!');
}

Future<void> convertSvgToPng(String svgPath, String pngPath, int size) async {
  // This is a placeholder. In a real Flutter app, you would use the flutter_svg package
  // combined with a render method to convert SVG to PNG.
  // For now, we'll create a placeholder PNG file.

  final file = File(pngPath);
  await file.create(recursive: true);

  // Create a simple colored rectangle as a placeholder
  final image = img.Image(width: size, height: size);
  for (var x = 0; x < size; x++) {
    for (var y = 0; y < size; y++) {
      // Green color for the icon
      image.setPixel(x, y, img.ColorRgba8(76, 175, 80, 255));
    }
  }

  // Save the image
  await file.writeAsBytes(img.encodePng(image));
  print('Created placeholder PNG at $pngPath');
}
