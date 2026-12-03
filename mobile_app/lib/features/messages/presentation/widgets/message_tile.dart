import 'package:flutter/material.dart';

import '../../../../core/animations/fade_slide_in.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/network/image_url.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/message.dart';

/// One inbox card. Enters with a staggered fade/slide ([index]) and plays a
/// collapse + slide-out animation when the delete is confirmed.
class MessageTile extends StatefulWidget {
  const MessageTile({
    super.key,
    required this.message,
    required this.onTap,
    required this.onStar,
    required this.confirmDelete,
    required this.onDeleted,
    this.index = 0,
  });

  final Message message;
  final VoidCallback onTap;
  final VoidCallback onStar;

  /// Asks the user (dialog). The exit animation only runs when it returns true.
  final Future<bool> Function() confirmDelete;

  /// Called after the exit animation, to really delete.
  final VoidCallback onDeleted;
  final int index;

  @override
  State<MessageTile> createState() => _MessageTileState();
}

class _MessageTileState extends State<MessageTile> {
  bool _fading = false; // step 1: slide out + fade
  bool _collapsed = false; // step 2: shrink height to 0

  Message get message => widget.message;

  static bool _isImage(String path) => !path.toLowerCase().endsWith('.pdf');

  Future<void> _delete() async {
    if (!await widget.confirmDelete() || !mounted) return;
    setState(() => _fading = true);
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    setState(() => _collapsed = true);
    await Future<void>.delayed(const Duration(milliseconds: 280));
    widget.onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    final card = _card(context);
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: Alignment.topCenter,
      child: _collapsed
          ? const SizedBox(width: double.infinity)
          : AnimatedSlide(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeIn,
              offset: _fading ? const Offset(0.4, 0) : Offset.zero,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 220),
                opacity: _fading ? 0 : 1,
                child: FadeSlideIn(
                  delay: FadeSlideIn.stagger(widget.index),
                  child: card,
                ),
              ),
            ),
    );
  }

  Widget _card(BuildContext context) {
    final theme = Theme.of(context);
    final unread = !message.isRead;
    final images = message.attachments.where(_isImage).toList();
    final pdfs = message.attachments.length - images.length;

    final muted = theme.brightness == Brightness.dark
        ? AppColors.slate400
        : AppColors.slate400;
    return AppCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      borderColor: unread ? AppColors.brand300 : null,
      onTap: widget.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.content.isNotEmpty)
            Text(
              message.content,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.5,
              ),
            ),
          if (images.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // Skip bad attachment paths instead of crashing the whole
                // inbox tile: absoluteUrl returns null for an empty path,
                // and the old `!` here threw for that one message.
                for (final path in images)
                  if (absoluteUrl(path) case final url?)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        url,
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        // Decode at ~3x the 96px box instead of the full-size
                        // upload (up to 5MB); full-size decodes jank scrolling.
                        cacheWidth: 288,
                        cacheHeight: 288,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.broken_image, size: 48),
                      ),
                    ),
              ],
            ),
          ],
          if (pdfs > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Chip(
                avatar: const Icon(Icons.picture_as_pdf, size: 18),
                label: Text('${context.tr('attachment')} PDF x$pdfs'),
              ),
            ),
          Row(
            children: [
              if (unread)
                Container(
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.brand600,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    context.tr('filter_unread'),
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              Text(
                _formatDate(message.createdAt),
                style: TextStyle(fontSize: 12, color: muted),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale:
                        CurvedAnimation(parent: anim, curve: Curves.elasticOut),
                    child: child,
                  ),
                  child: Icon(
                    message.isStarred ? Icons.star : Icons.star_border,
                    key: ValueKey(message.isStarred),
                    color: message.isStarred ? AppColors.amber400 : muted,
                  ),
                ),
                onPressed: widget.onStar,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.delete_outline, color: muted),
                onPressed: _delete,
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}  ${two(d.hour)}:${two(d.minute)}';
  }
}
