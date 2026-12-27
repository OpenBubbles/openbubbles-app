import 'package:bluebubbles/database/models.dart';
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UnsentMessageBubble extends StatefulWidget {
  const UnsentMessageBubble({
    super.key,
    required this.message,
    required this.isFromMe,
    required this.child,
  });

  final Message message;
  final bool isFromMe;
  final Widget child;

  @override
  State<UnsentMessageBubble> createState() => _UnsentMessageBubbleState();
}

class _UnsentMessageBubbleState extends State<UnsentMessageBubble> {
  static const ColorFilter _grayscaleFilter = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0,      0,      0,      1, 0,
  ]);

  bool _isRevealed = false;

  String get _senderName =>
      widget.isFromMe ? "You" : (widget.message.handle?.displayName ?? "Unknown");

  bool get _isIosSkin => ss.settings.skin.value == Skins.iOS;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      alignment: widget.isFromMe ? Alignment.centerRight : Alignment.centerLeft,
      child: _isRevealed ? _buildRevealed(context) : _buildCollapsed(context),
    );
  }

  Widget _buildCollapsed(BuildContext context) {
    final outlineColor = context.theme.colorScheme.outline;
    final textColor = context.theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: EdgeInsets.only(
        left: widget.isFromMe ? 0 : 10,
        right: widget.isFromMe ? 10 : 0,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() => _isRevealed = true),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: ns.width(context) * MessageWidgetController.maxBubbleSizeFactor - 30,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: context.theme.colorScheme.properSurface.withOpacity(0.55),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: outlineColor.withOpacity(0.6),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isIosSkin ? CupertinoIcons.arrow_uturn_left_circle : Icons.restore,
                      size: 16,
                      color: outlineColor,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text.rich(
                        TextSpan(
                          style: context.theme.textTheme.bodyMedium!.copyWith(
                            fontFamily: 'monospace',
                            color: textColor,
                          ),
                          children: [
                            TextSpan(
                              text: _senderName,
                              style: const TextStyle(
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(text: ' unsent a message'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Padding(
                  padding: const EdgeInsets.only(left: 24),
                  child: Text(
                    'Tap to reveal',
                    style: context.theme.textTheme.labelSmall!.copyWith(
                      color: outlineColor,
                      fontSize: 11,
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

  Widget _buildRevealed(BuildContext context) {
    final outlineColor = context.theme.colorScheme.outline;

    return Column(
      crossAxisAlignment:
          widget.isFromMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Opacity(
          opacity: 0.65,
          child: ColorFiltered(
            colorFilter: _grayscaleFilter,
            child: widget.child,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 3, left: 15, right: 15),
          child: GestureDetector(
            onTap: () => setState(() => _isRevealed = false),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isIosSkin ? CupertinoIcons.eye_slash : Icons.visibility_off_outlined,
                  size: 12,
                  color: outlineColor,
                ),
                const SizedBox(width: 4),
                Text(
                  'Hide unsent message',
                  style: context.theme.textTheme.labelSmall!.copyWith(
                    color: outlineColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
