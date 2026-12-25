import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:spendflow/core/constants/app_constants.dart';

/// Mount the router immediately so the dashboard can load behind the artwork.
class LaunchSplash extends StatefulWidget {
  const LaunchSplash({required this.child, this.firstFrame, super.key});

  final Widget child;
  final Future<void>? firstFrame;

  @override
  State<LaunchSplash> createState() => _LaunchSplashState();
}

class _LaunchSplashState extends State<LaunchSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1650),
    );
    _opacity = _controller
        .drive(CurveTween(curve: const Interval(.87, 1, curve: Curves.easeOut)))
        .drive(Tween(begin: 1.0, end: 0.0));
    // Native Android covers the Flutter view until the first rasterized frame.
    final firstFrame = widget.firstFrame;
    if (firstFrame == null) {
      _start();
    } else {
      firstFrame.then((_) => _start());
    }
  }

  void _start() {
    if (!mounted) return;
    _controller.forward().whenComplete(() {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(excluding: _visible, child: widget.child),
        if (_visible)
          AbsorbPointer(
            child: FadeTransition(
              opacity: _opacity,
              child: const _MorningRiver(),
            ),
          ),
      ],
    );
  }
}

class _MorningRiver extends StatelessWidget {
  const _MorningRiver();

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0x00000000),
        systemNavigationBarColor: const Color(0x00000000),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Semantics(
          label: AppConstants.appName,
          excludeSemantics: true,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [.43, 1],
                colors: [Color(0xFFF9FCFB), Color(0xFFDCF8EF)],
              ),
            ),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final size = bounds.biggest;
                final icon = (size.width * .35)
                    .clamp(0.0, size.height * .19)
                    .clamp(0.0, 136.0);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Image.asset(
                        'assets/images/river_landscape.png',
                        width: size.width,
                        height: (size.width * 10 / 13).clamp(
                          0.0,
                          size.height * .39,
                        ),
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                    Positioned(
                      top: size.height * .44 - icon * .825,
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(icon * .26),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x4400635B),
                                  offset: Offset(0, 10),
                                  blurRadius: 24,
                                  spreadRadius: -7,
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(
                              'assets/icons/morning_river.png',
                              width: icon,
                              height: icon,
                            ),
                          ),
                          SizedBox(height: icon * .17),
                          RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontFamily: 'NotoSansThai',
                                fontSize: icon * .34,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -icon * .014,
                                color: const Color(0xFF0F2835),
                              ),
                              children: const [
                                TextSpan(text: 'Spend'),
                                TextSpan(
                                  text: 'Flow',
                                  style: TextStyle(color: Color(0xFF00766A)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
