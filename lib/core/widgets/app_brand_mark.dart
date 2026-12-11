import 'package:material_ui/material_ui.dart';

class AppBrandMark extends StatelessWidget {
  const AppBrandMark({this.size = 44, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: 'CAPIZ CONNECT logo',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.primary, colors.tertiary, const Color(0xFF063B59)],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.55),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.24),
              blurRadius: size * 0.28,
              offset: Offset(0, size * 0.10),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(size * 0.11),
          child: Image.asset(
            'assets/branding/capiz-connect-mark-transparent-512.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
