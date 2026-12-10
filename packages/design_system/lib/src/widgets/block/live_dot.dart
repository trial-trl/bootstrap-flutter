import 'package:flutter/material.dart';

import '../../focus_ring.dart';

/// The "live" dot of a connection: a solid dot in `success` with a ring of
/// the same tone that grows (1× to 2.5×) and fades (0.6 to 0) in a loop of
/// [period]. With [live] false, a still dot in `ink-muted`.
///
/// The ring stands still and is not painted when the system asks for reduced
/// motion (`MediaQuery.disableAnimations`) or the tickers are off
/// ([TickerMode]); only the ring repaints, behind a [RepaintBoundary], with
/// no rebuild of the tree. [label] is read and shown in the tooltip, or
/// [tooltip] when given.
class DsLiveDot extends StatefulWidget {
  const DsLiveDot({
    super.key,
    required this.live,
    required this.label,
    this.tooltip,
    this.size = 16,
    this.period = const Duration(milliseconds: 1500),
  });

  /// Whether the connection is live: green and pulsing, or grey and still.
  final bool live;

  /// The words of the state ("Ao vivo", "Sem conexão"), read by the screen
  /// reader.
  final String label;

  /// Longer words of the state in the tooltip instead of [label].
  final String? tooltip;

  /// Diameter of the dot; the widget takes 2.5 times it, the room of the
  /// ring.
  final double size;

  /// One cycle of the ring.
  final Duration period;

  /// How much larger than the dot the ring grows.
  static const haloScale = 2.5;

  @override
  State<DsLiveDot> createState() => _DsLiveDotState();
}

class _DsLiveDotState extends State<DsLiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: DsLiveDot.haloScale,
  ).animate(_controller);
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.6,
    end: 0,
  ).animate(_controller);

  bool _animating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(DsLiveDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      _controller.duration = widget.period;
    }
    _sync();
  }

  /// Runs the ring only while live, with motion allowed and the tickers on,
  /// so an endless animation never holds `pumpAndSettle` or a hidden route.
  void _sync() {
    _animating =
        widget.live &&
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (_animating) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = dsTokensOf(context).colors;
    final color = widget.live ? colors.success : colors.inkMuted;
    final dot = DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: SizedBox.square(dimension: widget.size),
    );
    final box = widget.size * DsLiveDot.haloScale;

    return Tooltip(
      message: widget.tooltip ?? widget.label,
      child: Semantics(
        container: true,
        excludeSemantics: true,
        label: widget.label,
        child: SizedBox.square(
          dimension: box,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_animating)
                RepaintBoundary(
                  child: ScaleTransition(
                    key: const Key('ds.liveDot.halo'),
                    scale: _scale,
                    child: FadeTransition(opacity: _opacity, child: dot),
                  ),
                ),
              dot,
            ],
          ),
        ),
      ),
    );
  }
}
