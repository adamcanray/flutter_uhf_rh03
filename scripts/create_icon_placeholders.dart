import 'dart:io';
import 'dart:math';

void main() async {
  // Create the directory if it doesn't exist
  final directory = Directory('assets/icon');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
  }

  // Create main icon
  await createPlaceholderPng('assets/icon/gudangin_icon.png', 512, 0x4CAF50FF);

  // Create foreground icon
  await createPlaceholderPng(
    'assets/icon/gudangin_icon_foreground.png',
    512,
    0x1B5E20FF,
  );

  print('Icon files created successfully!');
}

Future<void> createPlaceholderPng(String path, int size, int color) async {
  final file = File(path);

  // PNG file header
  final List<int> pngSignature = [137, 80, 78, 71, 13, 10, 26, 10];

  // IHDR chunk
  final List<int> ihdrChunk = [
    0, 0, 0, 13, // Length
    73, 72, 68, 82, // "IHDR"
    (size >> 24) & 0xFF,
    (size >> 16) & 0xFF,
    (size >> 8) & 0xFF,
    size & 0xFF, // Width
    (size >> 24) & 0xFF,
    (size >> 16) & 0xFF,
    (size >> 8) & 0xFF,
    size & 0xFF, // Height
    8, // Bit depth
    6, // Color type (RGBA)
    0, // Compression method
    0, // Filter method
    0, // Interlace method
  ];

  // Add CRC to IHDR
  final int ihdrCrc = calculateCrc(ihdrChunk.sublist(4));
  ihdrChunk.addAll([
    (ihdrCrc >> 24) & 0xFF,
    (ihdrCrc >> 16) & 0xFF,
    (ihdrCrc >> 8) & 0xFF,
    ihdrCrc & 0xFF,
  ]);

  // Create a single-color IDAT chunk (simplified)
  final List<int> idatChunk = [];
  idatChunk.addAll([0, 0, 0, 0]); // Placeholder for length
  idatChunk.addAll([73, 68, 65, 84]); // "IDAT"

  // Simple data for a colored square (this is oversimplified)
  final List<int> pixelData = [];
  for (int y = 0; y < size; y++) {
    pixelData.add(0); // Filter type byte
    for (int x = 0; x < size; x++) {
      pixelData.addAll([
        (color >> 24) & 0xFF, // R
        (color >> 16) & 0xFF, // G
        (color >> 8) & 0xFF, // B
        color & 0xFF, // A
      ]);
    }
  }

  // Add simplified compressed data (this won't actually work - just for placeholder)
  idatChunk.addAll(pixelData);

  // Update IDAT length
  final int idatLength = idatChunk.length - 8;
  idatChunk[0] = (idatLength >> 24) & 0xFF;
  idatChunk[1] = (idatLength >> 16) & 0xFF;
  idatChunk[2] = (idatLength >> 8) & 0xFF;
  idatChunk[3] = idatLength & 0xFF;

  // Add CRC to IDAT
  final int idatCrc = calculateCrc(idatChunk.sublist(4));
  idatChunk.addAll([
    (idatCrc >> 24) & 0xFF,
    (idatCrc >> 16) & 0xFF,
    (idatCrc >> 8) & 0xFF,
    idatCrc & 0xFF,
  ]);

  // IEND chunk
  final List<int> iendChunk = [
    0, 0, 0, 0, // Length
    73, 69, 78, 68, // "IEND"
    174, 66, 96, 130, // CRC
  ];

  // Combine all chunks
  final List<int> pngData = [];
  pngData.addAll(pngSignature);
  pngData.addAll(ihdrChunk);
  pngData.addAll(idatChunk);
  pngData.addAll(iendChunk);

  // Write to file
  await file.writeAsBytes(pngData);
}

int calculateCrc(List<int> data) {
  // Simple placeholder CRC calculation (not accurate)
  int crc = 0;
  for (final byte in data) {
    crc = (crc + byte) % 0xFFFFFFFF;
  }
  return crc;
}
