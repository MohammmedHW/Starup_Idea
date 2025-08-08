import 'package:flutter/material.dart';

class AppLogo extends StatefulWidget {
  final double iconSize;
  final bool showSubtitle;

  const AppLogo({Key? key, this.iconSize = 20, this.showSubtitle = true})
      : super(key: key);

  @override
  State<AppLogo> createState() => _AppLogoState();
}

class _AppLogoState extends State<AppLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animationScale;
  late final Animation<double> _animationOpacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2), // longer duration for visible effect
    );

    _animationScale = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    _animationOpacity = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.value = 0.0;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color primaryColor = isDark ? Colors.indigo[300]! : Colors.indigo[700]!;
    final Color secondaryColor = isDark ? Colors.indigo[100]! : Colors.indigo[400]!;
    final Color outerGradientStart = isDark ? const Color(0xFF8C9EFF) : const Color(0xFF536DFE);
    final Color outerGradientEnd = isDark ? const Color(0xFF3D5AFE) : const Color(0xFF3D5AFE);

    return Padding(
      padding: const EdgeInsets.all(8),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          // debug print
          // print('opacity: ${_animationOpacity.value}, scale: ${_animationScale.value}');
          return Opacity(
            opacity: _animationOpacity.value,
            child: Transform.scale(
              scale: 0.8 + 0.2 * _animationScale.value,
              child: child,
            ),
          );
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: widget.iconSize + 12,
                  height: widget.iconSize + 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [outerGradientStart, outerGradientEnd],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: outerGradientEnd.withOpacity(0.6),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: widget.iconSize + 8,
                  height: widget.iconSize + 8,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[850] : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.lightbulb_rounded,
                  size: widget.iconSize,
                  color: primaryColor,
                ),
              ],
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'pgagi',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                    letterSpacing: 1.1,
                  ),
                ),
                if (widget.showSubtitle)
                  Text(
                    'Startup idea',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: secondaryColor,
                      letterSpacing: 1,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
