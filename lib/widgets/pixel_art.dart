import 'package:flutter/material.dart';

import '../theme.dart';

/// Desenha pixel art a partir de uma grade de texto.
/// Cada caractere é um pixel; '.' = transparente.
class PixelArt extends StatelessWidget {
  const PixelArt({super.key, required this.rows, required this.palette, required this.size});

  final List<String> rows;
  final Map<String, Color> palette;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _PixelPainter(rows, palette),
      ),
    );
  }
}

class _PixelPainter extends CustomPainter {
  _PixelPainter(this.rows, this.palette);

  final List<String> rows;
  final Map<String, Color> palette;

  @override
  void paint(Canvas canvas, Size size) {
    final cols = rows.map((r) => r.length).reduce((a, b) => a > b ? a : b);
    final px = size.width / cols;
    final paint = Paint()..isAntiAlias = false;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final c = palette[rows[y][x]];
        if (c == null) continue;
        paint.color = c;
        canvas.drawRect(Rect.fromLTWH(x * px, y * px, px + 0.5, px + 0.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PixelPainter old) => old.rows != rows;
}

/// Sininho do "próximo alarme".
class PixelBell extends StatelessWidget {
  const PixelBell({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) => PixelArt(
        size: size,
        palette: const {'y': Retro.yellow},
        rows: const [
          '...y...',
          '.yyyyy.',
          '.yyyyy.',
          '.yyyyy.',
          '.yyyyy.',
          'yyyyyyy',
          '...y...',
        ],
      );
}

/// Sol sorridente da tela "WAKE UP!".
class PixelSun extends StatelessWidget {
  const PixelSun({super.key, this.size = 176});
  final double size;

  @override
  Widget build(BuildContext context) => PixelArt(
        size: size,
        palette: const {'y': Retro.yellow, 'o': Retro.orange, 'k': Retro.bg},
        rows: const [
          '.....y.....',
          '.o.......o.',
          '...yyyyy...',
          '..yyyyyyy..',
          '..yykykyy..',
          'y.ykyyyky.y',
          '..yykkkyy..',
          '..yyyyyyy..',
          '...yyyyy...',
          '.o.......o.',
          '.....y.....',
        ],
      );
}
