import 'package:flutter/material.dart';

import '../models/game_state.dart';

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

  // Skin 1: 13x14 Classic Vanguard Starfighter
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

  // Skin 2: 13x14 Crimson Viper (twin rapid interceptor)
  static const List<String> crimsonViper = [
    '......Y......',
    '.....RYR.....',
    '.....RRR.....',
    '....RRYRR....',
    '....RYYYR....',
    '...DRYYRD....',
    '..DDRRRRRDD..',
    '.DRRRWWWRRRD.',
    'YDRRWWWWWRRDY',
    'YDR.RRRRR.RDY',
    'YD..R.R.R..DY',
    'Y...D.R.D...Y',
    '.....D.D.....',
    '.....O.O.....',
  ];

  static const Map<String, Color> crimsonViperPalette = {
    'R': Color(0xFFFF2A6D),
    'D': Color(0xFF881337),
    'Y': Color(0xFFFFBE0B),
    'W': Color(0xFFFFF1F2),
    'O': Color(0xFF64748B),
  };

  // Skin 3: 13x14 Neon Phantom (spread plasma twin-prong)
  static const List<String> neonPhantom = [
    '...C.....C...',
    '...P.....P...',
    '..PP..C..PP..',
    '..PP.CCC.PP..',
    '.PPP.PCP.PPP.',
    '.PPPPCCCPPPP.',
    'CPPPPMMMPPPPC',
    'CPPPPMMMPPPPC',
    'CPP.PPPPP.PPC',
    '.PP.PPPPP.PP.',
    '.P..P.P.P..P.',
    '....P.P.P....',
    '....O...O....',
    '.............',
  ];

  static const Map<String, Color> neonPhantomPalette = {
    'P': Color(0xFF9333EA),
    'M': Color(0xFFC77DFF),
    'C': Color(0xFF00F5D4),
    'O': Color(0xFF475569),
  };

  // Skin 4: 13x14 Gold Maharaja (heavy 2x rail cruiser)
  static const List<String> goldMaharaja = [
    '......G......',
    '....G.G.G....',
    '....GGGGG....',
    '...GGEGEGG...',
    '...GGEEEGG...',
    '..GGGGGGGGG..',
    '.BGGGWGGWGGB.',
    'BBGGGGGGGGGBB',
    'EBBGGAGAGGBBE',
    'EBBGGGGGGGBBE',
    'EB.GGAGAG.BBE',
    'E..G.GGG.G..E',
    '.....G.G.....',
    '.....O.O.....',
  ];

  static const Map<String, Color> goldMaharajaPalette = {
    'G': Color(0xFFFFBE0B),
    'A': Color(0xFFB45309),
    'E': Color(0xFF39FF14),
    'B': Color(0xFF7E22CE),
    'W': Color(0xFFFFFBEB),
    'O': Color(0xFF64748B),
  };

  // Skin 5: 13x14 Cyber Hornet (homing seeker wasp)
  static const List<String> cyberHornet = [
    '......E......',
    '.....EEE.....',
    '....EKKKE....',
    '...EKECEKE...',
    '..EECCCCCEE..',
    '.EEEKCCCKKEE.',
    'GEEKKEEEKKEEG',
    'GEE.KKKKK.EEG',
    'GE..EEEEE..EG',
    '....EKKKE....',
    '....EEEEE....',
    '.....E.E.....',
    '.....O.O.....',
    '.............',
  ];

  static const Map<String, Color> cyberHornetPalette = {
    'E': Color(0xFF39FF14),
    'K': Color(0xFF1E293B),
    'C': Color(0xFF00F5D4),
    'G': Color(0xFFFFBE0B),
    'O': Color(0xFF64748B),
  };

  static List<String> rowsForSkin(ShipSkin skin) {
    return switch (skin) {
      ShipSkin.vanguard => playerShip,
      ShipSkin.crimsonViper => crimsonViper,
      ShipSkin.neonPhantom => neonPhantom,
      ShipSkin.goldMaharaja => goldMaharaja,
      ShipSkin.cyberHornet => cyberHornet,
    };
  }

  static Map<String, Color> paletteForSkin(ShipSkin skin) {
    return switch (skin) {
      ShipSkin.vanguard => playerPalette,
      ShipSkin.crimsonViper => crimsonViperPalette,
      ShipSkin.neonPhantom => neonPhantomPalette,
      ShipSkin.goldMaharaja => goldMaharajaPalette,
      ShipSkin.cyberHornet => cyberHornetPalette,
    };
  }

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

  // 11x10 Sniper Drone (emerald precision hunter)
  static const List<String> sniperDrone = [
    '....GGG....',
    '...GDDDG...',
    '..GDDWDDG..',
    '.GDDWWWDDG.',
    'GGGGGGGGGGG',
    'G..GGGGG..G',
    'G...GCG...G',
    '....GCG....',
    '.....C.....',
    '.....C.....',
  ];

  // 9x9 Kamikaze Swarmer (2 spinning flame frames)
  static const List<String> kamikazeA = [
    '....R....',
    '...RYR...',
    '..RYYYR..',
    '.RYWWWRY.',
    'RYYWWWYYR',
    '.RYWWWRY.',
    '..RYYYR..',
    '...RYR...',
    '....R....',
  ];

  static const List<String> kamikazeB = [
    '.R.....R.',
    '..R.Y.R..',
    '..RYYYR..',
    '.RYWWWRY.',
    '..YWWWY..',
    '.RYWWWRY.',
    '..RYYYR..',
    '..R.Y.R..',
    '.R.....R.',
  ];

  // 11x10 Void Jellyfish bio-monster (2 pulsing tentacle frames)
  static const List<String> jellyfishA = [
    '...CCCCC...',
    '.CCPPPPPCC.',
    'CPPPWWWPPPC',
    'CPWPPWPPWPC',
    'CPPPPPPPPPC',
    '.CCCCCCCCC.',
    '.C..C.C..C.',
    'C...C.C...C',
    '.C.C...C.C.',
    '..C.....C..',
  ];

  static const List<String> jellyfishB = [
    '...CCCCC...',
    '.CCPPPPPCC.',
    'CPPPWWWPPPC',
    'CPWPPWPPWPC',
    'CPPPPPPPPPC',
    '.CCCCCCCCC.',
    '..C.C.C.C..',
    '.C..C.C..C.',
    'C..C...C..C',
    '.C.......C.',
  ];

  // 13x9 Plasma Mine Bomber warship
  static const List<String> plasmaBomber = [
    '.BBBBBBBBBBB.',
    'BDDDDDDDDDDDB',
    'BDDDYYYYYDDDB',
    'BDDYYRRRYYDDB',
    'BDDDYYYYYDDDB',
    'BBBBBBBBBBBBB',
    '.BB..BBB..BB.',
    '.RR..RRR..RR.',
    '......Y......',
  ];

  // 13x11 Shielded Sentinel elite ship
  static const List<String> shieldSentinel = [
    '...GGGGGGG...',
    '.GGDDDDDDDGG.',
    'GGDDCCCCCdDGG',
    'GDDCCWWWCCDDG',
    'GDDCCCCCCCdDG',
    'GGDDDDDDDDDGG',
    '.GGGGGGGGGGG.',
    '..G..GGG..G..',
    '.CC..GGG..CC.',
    '..C...G...C..',
    '......C......',
  ];

  // 25x17 One-Eye Ten-Wings God Monster (Frame A — 5 wing pairs = 10 wings)
  static const List<String> seraphGodA = [
    'WW.....................WW',
    '.WWG.................GWW.',
    '..WWGG....GGGGG....GGWW..',
    'WW..WGG..GWWWWWG..GGW..WW',
    '.WWG.WGG.GWWBWWG.GGW.GWW.',
    '..WWGGWGGGWBCBWGGGWGGWW..',
    'WWW..WGG.GWWBWWG.GGW..WWW',
    '.WWWG.WG..GWWWWG..GW.GWWW',
    '..WWGG.G...GGGG...G.GGWW.',
    'WW..WGG...GBBBBG...GGW..WW',
    '.WWG..GG..G.BB.G..GG..GWW',
    '..WWG..G...BBBB...G..GWW.',
    'W...WGG....G..G....GGW..W',
    '.WW..GG............GG..WW',
    '..WW..G............G..WW.',
    '...W..................W..',
    '.........................',
  ];

  // 25x17 One-Eye Ten-Wings God Monster (Frame B — wings flapping)
  static const List<String> seraphGodB = [
    '.WW...................WW.',
    '..WWG...............GWW..',
    'WW.WWGG...GGGGG...GGWW.WW',
    '.WW.WGG..GWWWWWG..GGW.WW.',
    '..WWGWGG.GWWBWWG.GGWGWW..',
    'WWW.GGWGGGWBCBWGGGWGG.WWW',
    '.WW..WGG.GWWBWWG.GGW..WW.',
    '..WWG.WG..GWWWWG..GW.GWW.',
    'WW.WGG.G...GGGG...G.GGW.WW',
    '.WW.WGG...GBBBBG...GGW.WW',
    '..WW..GG..G.BB.G..GG..WW.',
    'W..WG..G...BBBB...G..GW.W',
    '.WW.WGG....G..G....GGW.WW',
    '..WW.GG............GG.WW.',
    '...W..G............G..W..',
    '.........................',
    '.........................',
  ];

  // 21x16 Cosmic Cthulhu Boss with animated writhing tentacles (Frame A)
  static const List<String> cthulhuA = [
    '.......TTTTTTT.......',
    '.....TTGGGGGGGTT.....',
    '....TGGGGGGGGGGGT....',
    '.W..TGGERGGGREGGT..W.',
    'WW.TTGGWRGGGWRGGTT.WW',
    'WWWTTGGGGGGGGGGGTTWWW',
    'WWW.TGGDDDDDDDGGT.WWW',
    '.WW..TGGTTTTTGGT..WW.',
    '..W..TT.T.T.T.TT..W..',
    '....TT.TT.T.TT.TT....',
    '...TT..T..T..T..TT...',
    '..TT..TT..T..TT..TT..',
    '..T...T..TT...T...T..',
    '...T..T..T...T...T...',
    '....T...T....T.......',
    '........T............',
  ];

  // 21x16 Cosmic Cthulhu Boss with animated writhing tentacles (Frame B)
  static const List<String> cthulhuB = [
    '.......TTTTTTT.......',
    '.....TTGGGGGGGTT.....',
    '....TGGGGGGGGGGGT....',
    '..W.TGGERGGGREGGT.W..',
    '.WWTTGGWRGGGWRGGTTWW.',
    'WWWTTGGGGGGGGGGGTTWWW',
    '.WW.TGGDDDDDDDGGT.WW.',
    '..W..TGGTTTTTGGT..W..',
    '....TT..T.T.T..TT....',
    '...TT..T.TTT.T..TT...',
    '..TT..TT..T..TT..TT..',
    '...T..T...T...T..T...',
    '...TT..T..T..T..TT...',
    '..T....T.T.T....T....',
    '.......T...T.........',
    '...........T.........',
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
