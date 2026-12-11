import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';

class CapizConnectSplashApp extends StatelessWidget {
  const CapizConnectSplashApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CAPIZ CONNECT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const CapizConnectSplashScreen(),
    );
  }
}

class CapizConnectSplashScreen extends StatelessWidget {
  const CapizConnectSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF063B59),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primary,
                colorScheme.tertiary,
                const Color(0xFF063B59),
              ],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _SplashWavePainter()),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 136,
                            height: 136,
                            padding: const EdgeInsets.all(23),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.48),
                                width: 1.4,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x40000000),
                                  blurRadius: 34,
                                  offset: Offset(0, 16),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/branding/capiz-connect-mark-transparent-512.png',
                              semanticLabel: 'CAPIZ CONNECT logo',
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            'CAPIZ CONNECT',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.4,
                                ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Public services, tourism, and community\nin one Capiz guide',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  height: 1.45,
                                ),
                          ),
                          const SizedBox(height: 36),
                          const SizedBox(
                            width: 180,
                            child: LinearProgressIndicator(
                              minHeight: 4,
                              backgroundColor: Color(0x33FFFFFF),
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Preparing your local guide…',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 20,
                  child: Text(
                    'Made for Capiz • Developed by Neyro',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.76),
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var row = 0; row < 5; row++) {
      final baseline = size.height * (0.64 + row * 0.08);
      final path = Path()..moveTo(0, baseline);
      for (var x = 0.0; x < size.width + 80; x += 80) {
        path.quadraticBezierTo(x + 20, baseline - 18, x + 40, baseline);
        path.quadraticBezierTo(x + 60, baseline + 18, x + 80, baseline);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
