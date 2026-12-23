import 'dart:math' as math;
import 'package:flutter/material.dart';

class _Echo extends StatefulWidget {
  final String text;
  final bool mine;
  final VoidCallback done;
  const _Echo(this.text, this.mine, this.done);
  @override
  State<_Echo> createState() => _EchoState();
}

class _EchoState extends State<_Echo> with SingleTickerProviderStateMixin {
  late final AnimationController clock;
  _Wave? wave;
  @override
  void initState() {
    super.initState();
    clock = AnimationController(vsync: this, duration: const Duration(milliseconds: 2680));
    clock.forward().whenCompleteOrCancel(() {
      if (mounted && clock.isCompleted) widget.done();
    });
  }

  @override
  void dispose() {
    clock.dispose();
    wave?.label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: CustomPaint(
        painter: wave ??= _Wave(clock, widget.text, widget.mine, Directionality.of(context)),
        size: Size.infinite,
      ),
    ),
  );
}

class _Wave extends CustomPainter {
  final Animation<double> clock;
  final bool mine;
  final TextPainter label;
  _Wave(this.clock, String text, this.mine, TextDirection direction)
    : label = TextPainter(
        text: TextSpan(
          text: text.characters.take(64).toString(),
          style: const TextStyle(fontSize: 17, color: Colors.white, fontWeight: FontWeight.w500),
        ),
        textDirection: direction,
        maxLines: 2,
        ellipsis: '…',
      )..layout(maxWidth: 180),
      super(repaint: clock);
  @override
  bool shouldRepaint(_Wave old) => true;
  @override
  void paint(Canvas c, Size s) {
    final box = Rect.fromCenter(center: Offset.zero, width: label.width + 30, height: label.height + 18);
    final paint = Paint()..color = mine ? const Color(0xff136ff1) : const Color(0xff41495c);
    c.save();
    c.clipRect(Offset.zero & s);
    for (int i = 0; i < 44; i++) {
      final u = (clock.value - i * .009) / .61;
      if (u <= 0 || u >= 1) continue;
      final r = 1 - math.pow(1 - u, 3);
      final theta = 2.399963 * i;
      final opacity = math.min(1.0, math.min(u * 9, (1 - u) * 3));
      c.save();
      c.translate(s.width * (.5 + .56 * math.cos(theta) * r), s.height * (.58 + .63 * math.sin(theta) * r - .10 * r));
      c.rotate(.14 * math.sin(i * 7 + u * 3));
      c.scale((.46 + (i % 6) * .115) * (.7 + .3 * r));
      if (opacity < 1) {
        c.saveLayer(box.inflate(2), Paint()..color = Colors.white.withAlpha((opacity * 255).round()));
      }
      c.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(23)), paint);
      label.paint(c, Offset(-label.width / 2, -label.height / 2));
      if (opacity < 1) c.restore();
      c.restore();
    }
    c.restore();
  }
}

// One active effect per overlay. Replaying replaces an unfinished animation.
final _active = Expando<VoidCallback>();

void playEchoEffect(BuildContext context, String text, bool mine) {
  if (text.trim().isEmpty || MediaQuery.disableAnimationsOf(context)) return;
  final overlay = Overlay.maybeOf(context);
  final route = ModalRoute.of(context);
  if (overlay == null || route?.isCurrent == false) return;
  _active[overlay]?.call();
  late final OverlayEntry entry;
  var removed = false;
  void close() {
    if (removed) return;
    removed = true;
    _active[overlay] = null;
    if (overlay.mounted) entry.remove();
    entry.dispose();
  }

  entry = OverlayEntry(builder: (_) => Positioned.fill(child: _Echo(text, mine, close)));
  overlay.insert(entry);
  _active[overlay] = close;
  // Avoid retaining the message after playback while the conversation stays open.
  final weakClose = WeakReference<VoidCallback>(close);
  route?.popped.then((_) => weakClose.target?.call());
}
