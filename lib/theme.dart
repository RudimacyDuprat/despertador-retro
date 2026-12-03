import 'package:flutter/material.dart';

/// Cores e fontes do visual retrô 8-bit (as mesmas do design).
class Retro {
  static const bg = Color(0xFF120F2E);
  static const screen = Color(0xFF050414);
  static const panel = Color(0xFF1A1640);
  static const panelHi = Color(0xFF221D52);
  static const line = Color(0xFF3A3480);
  static const text = Color(0xFFE8E6FF);
  static const muted = Color(0xFFA9A5D9);
  static const dim = Color(0xFF6E69A8);
  static const green = Color(0xFF39FF88);
  static const greenDark = Color(0xFF0B5D33);
  static const yellow = Color(0xFFFFD23F);
  static const orange = Color(0xFFFF9F1C);
  static const pink = Color(0xFFFF4F8B);
  static const blue = Color(0xFF4FC3FF);
  static const brick = Color(0xFFA3361F);

  /// Fonte pixelada (títulos, números).
  static TextStyle pixel(double size, [Color color = text]) =>
      TextStyle(fontFamily: 'PressStart', fontSize: size, color: color, height: 1.4);

  /// Fonte de terminal antigo (textos).
  static TextStyle body(double size, [Color color = text]) =>
      TextStyle(fontFamily: 'VT323', fontSize: size, color: color, height: 1.1);

  static ThemeData theme() => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        fontFamily: 'VT323',
        colorScheme: const ColorScheme.dark(
          primary: green,
          onPrimary: screen,
          secondary: pink,
          surface: panel,
          onSurface: text,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: panelHi,
          contentTextStyle: body(22),
        ),
      );
}

/// Caixa com borda grossa e sombra "dura", como nos jogos antigos.
class PixelBox extends StatelessWidget {
  const PixelBox({
    super.key,
    required this.child,
    this.border = Retro.line,
    this.color = Retro.panel,
    this.borderWidth = 3,
    this.shadow = false,
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final Color border;
  final Color color;
  final double borderWidth;
  final bool shadow;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: border, width: borderWidth),
        boxShadow: shadow
            ? const [BoxShadow(color: Colors.black, offset: Offset(6, 6))]
            : null,
      ),
      child: child,
    );
  }
}

/// Botão pixelado que "afunda" quando é apertado.
class PixelButton extends StatefulWidget {
  const PixelButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color = Retro.green,
    this.textColor = Retro.screen,
    this.height = 54,
    this.fontSize = 11,
    this.dashed = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Color color;
  final Color textColor;
  final double height;
  final double fontSize;
  final bool dashed;

  @override
  State<PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<PixelButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final outline = widget.dashed;
    final offset = _down ? 4.0 : 0.0;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 60),
          height: widget.height,
          transform: Matrix4.translationValues(offset, offset, 0),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: outline ? Colors.transparent : widget.color,
            border: Border.all(
                color: outline ? widget.color : Colors.black, width: 3),
            boxShadow: outline || _down
                ? null
                : const [BoxShadow(color: Colors.black, offset: Offset(4, 4))],
          ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: Retro.pixel(
                widget.fontSize, outline ? widget.color : widget.textColor),
          ),
        ),
      ),
    );
  }
}

/// Botão redondo de controle (A / B).
class RoundButton extends StatefulWidget {
  const RoundButton({
    super.key,
    required this.label,
    required this.semantic,
    required this.color,
    required this.size,
    required this.onTap,
  });

  final String label;
  final String semantic;
  final Color color;
  final double size;
  final VoidCallback onTap;

  @override
  State<RoundButton> createState() => _RoundButtonState();
}

class _RoundButtonState extends State<RoundButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final offset = _down ? 5.0 : 0.0;
    return Semantics(
      button: true,
      label: widget.semantic,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 50),
          width: widget.size,
          height: widget.size,
          transform: Matrix4.translationValues(offset, offset, 0),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 4),
            boxShadow: _down
                ? null
                : const [BoxShadow(color: Colors.black, offset: Offset(5, 5))],
          ),
          child: Text(widget.label,
              style: Retro.pixel(widget.size * 0.25, Retro.screen)),
        ),
      ),
    );
  }
}
