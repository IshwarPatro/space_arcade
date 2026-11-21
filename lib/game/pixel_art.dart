import 'package:flutter/material.dart';

/// Draws an ASCII-mapped pixel sprite onto [canvas] with crisp, non-antialiased
/// square pixels centered around [center].
void drawPixelSprite(
  Canvas canvas, {
  required List<String> rows,
  required Map<String, Color> palette,
  required double pixelSize,
  Offset center = Offset.zero,
  Color? overrideColor,
}) {
  if (rows.isEmpty) return;
  final rowCount = rows.length;
  final colCount = rows.first.length;
  final startX = center.dx - (colCount * pixelSize) / 2;
  final startY = center.dy - (rowCount * pixelSize) / 2;

  final paint = Paint()..isAntiAlias = false;

  for (var r = 0; r < rowCount; r++) {
    final row = rows[r];
    for (var c = 0; c < row.length; c++) {
      final ch = row[c];
      if (ch == '.' || ch == ' ') continue;
      final color = overrideColor ?? palette[ch];
      if (color == null) continue;
      paint.color = color;
      canvas.drawRect(
        Rect.fromLTWH(
          startX + c * pixelSize,
          startY + r * pixelSize,
          pixelSize + 0.2,
          pixelSize + 0.2,
        ),
        paint,
      );
    }
  }
}

/// Classic retro 8-bit/16-bit pixel matrices for all game entities.
class PixelSprites {
  PixelSprites._();

  // 13x14 Player Starfighter
  static const List<String> playerShip = [
    '......W......',
    '.....WWW.....',
    '.....WCW.....',
    '....WWCWW....',
    '....WCCCW....',
    '...WWCCCWW...',
    '..BWWWWWWWB..',
    '.BBWWWWWWWBB.',
    'RBBWWBWBWWBBR',
    'RBBWWBWBWWBBR',
    'RB.WWWWWWW.BR',
    'R..W.WWW.W..R',
    '.....W.W.....',
    '.....O.O.....',
  ];

  static const Map<String, Color> playerPalette = {
    'W': Color(0xFFF1F5F9),
    'C': Color(0xFF00F5D4),
    'B': Color(0xFF2563EB),
    'R': Color(0xFFFF2A6D),
    'O': Color(0xFF64748B),
  };

  // Animated thruster frames (5x4)
  static const List<String> thrusterA = [
    '.O.O.',
    '.YOY.',
    '..Y..',
    '..O..',
  ];

  static const List<String> thrusterB = [
    'O.Y.O',
    '.OYO.',
    '..O..',
    '.....',
  ];

  static const Map<String, Color> thrusterPalette = {
    'O': Color(0xFFFF6B00),
    'Y': Color(0xFFFFF3B0),
  };

  // 11x8 Scout alien (2 frames)
  static const List<String> scoutFrameA = [
    '..R.....R..',
    '...R...R...',
    '..RRRRRRR..',
    '.RRWRRRWRR.',
    'RRRRRRRRRRR',
    'R.RRRRRRR.R',
    'R.R.....R.R',
    '...RR.RR...',
  ];

  static const List<String> scoutFrameB = [
    '..R.....R..',
    'R..R...R..R',
    'R.RRRRRRR.R',
    'RRRWRRRWRRR',
    '.RRRRRRRRR.',
    '..RRRRRRR..',
    '..R.....R..',
    '.R.......R.',
  ];

  // 11x9 Striker viper
  static const List<String> striker = [
    'P.........P',
    'PP..PPP..PP',
    'PPP.PWP.PPP',
    '.PPPPPPPPP.',
    '..PPPYPPP..',
    '..PPPPPPP..',
    '...PPPPP...',
    '....PPP....',
    '.....P.....',
  ];

  // 13x10 Heavy gunship
  static const List<String> heavy = [
    '..AAAAAAAAA..',
    '.AAADDDDDAAA.',
    'AAADDDYDDDAAA',
    'AAADYYYYYDAAA',
    'AAADDDYDDDAAA',
    'AAAAAAAAAAAAA',
    '.AA.AAAAA.AA.',
    '.AA..AAA..AA.',
    '.RR...A...RR.',
    '.RR.......RR.',
  ];

  // 23x14 Dreadnought Boss
  static const List<String> boss = [
    '....MMMMMMMMMMMMMMM....',
    '..MMDDDDDDDDDDDDDDDMM..',
    '.MMDDDDDDDDDDDDDDDDDMM.',
    'MMDDDDDMMMMMMMMMDDDDDMM',
    'MMDDMMMMCCCCCCCcMMMMDDM',
    'MMDDMMMCCWWWWWCCcMMMDDM',
    'MMMMMMMMCWWWWWCCMMMMMMM',
    'MMMMMMMMCCCCCCCcMMMMMMM',
    '.MMMDDMMMMMMMMMMMDDMMM.',
    '..MM..MMM..M..MMM..MM..',
    '..MM..MM...M...MM..MM..',
    '..RR..RR...R...RR..RR..',
    '..RR..RR.......RR..RR..',
    '...........R...........',
  ];

  // 10x10 Pixel Asteroid
  static const List<String> asteroidA = [
    '...GGGG...',
    '.GGGGGGGG.',
    '.GGDGGGGG.',
    'GGDDGGGGGG',
    'GGGGGGGGDG',
    'GGGGGGDDGG',
    'GGDGGGGGGG',
    '.GGGGGGDG.',
    '.GGGGGGGG.',
    '..GGGGGG..',
  ];

  static const List<String> asteroidB = [
    '..GGGGGG..',
    '.GGGDGGGG.',
    'GGGGGGGGGG',
    'GGDGGGGDDG',
    'GGGGGGGDGG',
    'GGGGDGGGGG',
    'GGDDGGGGGG',
    '.GGGGGGGG.',
    '..GGGGGG..',
    '...GGGG...',
  ];

  // 7x6 Pixel Heart (HUD)
  static const List<String> heart = [
    '.HH.HH.',
    'HHHHHHH',
    'HHHHHHH',
    '.HHHHH.',
    '..HHH..',
    '...H...',
  ];
}
