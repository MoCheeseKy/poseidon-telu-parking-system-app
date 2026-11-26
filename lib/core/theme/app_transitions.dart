import 'package:flutter/material.dart';

/// Smooth, cohesive page & micro-interaction transitions inspired by
/// Gojek / GoFood's fluid motion language (slide + fade + subtle parallax).
class AppPageRoute<T> extends PageRouteBuilder<T> {
  final WidgetBuilder builder;

  AppPageRoute({
    required this.builder,
    super.settings,
  }) : super(
         transitionDuration: const Duration(milliseconds: 300),
         reverseTransitionDuration: const Duration(milliseconds: 240),
         pageBuilder: (context, animation, secondaryAnimation) =>
             builder(context),
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           final incomingCurve = CurvedAnimation(
             parent: animation,
             curve: Curves.easeOutCubic,
             reverseCurve: Curves.easeInCubic,
           );
           final outgoingCurve = CurvedAnimation(
             parent: secondaryAnimation,
             curve: Curves.easeOutCubic,
             reverseCurve: Curves.easeInCubic,
           );

           final enterSlide = Tween<Offset>(
             begin: const Offset(0.08, 0.0),
             end: Offset.zero,
           ).animate(incomingCurve);

           final exitParallax = Tween<Offset>(
             begin: Offset.zero,
             end: const Offset(-0.04, 0.0),
           ).animate(outgoingCurve);

           return SlideTransition(
             position: exitParallax,
             child: FadeTransition(
               opacity: incomingCurve,
               child: SlideTransition(
                 position: enterSlide,
                 child: child,
               ),
             ),
           );
         },
       );
}

/// Seamless tab stack that keeps all tab states alive (preserving FlutterMap)
/// while guaranteeing ZERO page overlap or ghosting during tab transitions.
class SeamlessTabStack extends StatefulWidget {
  final int currentIndex;
  final List<Widget> children;
  final List<Color> backgroundColors;

  const SeamlessTabStack({
    super.key,
    required this.currentIndex,
    required this.children,
    required this.backgroundColors,
  });

  @override
  State<SeamlessTabStack> createState() => _SeamlessTabStackState();
}

class _SeamlessTabStackState extends State<SeamlessTabStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: 1.0,
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _fade = Tween<double>(begin: 0.65, end: 1.0).animate(curved);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.018),
      end: Offset.zero,
    ).animate(curved);
  }

  @override
  void didUpdateWidget(covariant SeamlessTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (int i = 0; i < widget.children.length; i++)
          Offstage(
            offstage: i != widget.currentIndex,
            child: TickerMode(
              enabled: i == widget.currentIndex,
              child: ColoredBox(
                color: i < widget.backgroundColors.length
                    ? widget.backgroundColors[i]
                    : Colors.white,
                child: i == widget.currentIndex
                    ? FadeTransition(
                        opacity: _fade,
                        child: SlideTransition(
                          position: _slide,
                          child: widget.children[i],
                        ),
                      )
                    : widget.children[i],
              ),
            ),
          ),
      ],
    );
  }
}

/// Subtle tactile scale feedback when pressing cards or primary buttons.
class TactileScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const TactileScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
  });

  @override
  State<TactileScale> createState() => _TactileScaleState();
}

class _TactileScaleState extends State<TactileScale> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap != null ? (_) => _setPressed(true) : null,
      onTapUp: widget.onTap != null ? (_) => _setPressed(false) : null,
      onTapCancel: widget.onTap != null ? () => _setPressed(false) : null,
      onTap: widget.onTap,
      behavior: HitTestBehavior.translucent,
      child: AnimatedScale(
        scale: _isPressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Subtle fade + upward slide entrance for modal sheets and cards.
class SmoothEntrance extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final double offsetY;

  const SmoothEntrance({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 240),
    this.delay = Duration.zero,
    this.offsetY = 12.0,
  });

  @override
  State<SmoothEntrance> createState() => _SmoothEntranceState();
}

class _SmoothEntranceState extends State<SmoothEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(curved);

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _slide.value,
            child: child,
          ),
        );
      },
    );
  }
}
