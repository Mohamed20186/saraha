import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/network/image_url.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/message.dart';

class MessageTile extends StatelessWidget {
  const MessageTile({
    super.key,
    required this.message,
    required this.onTap,
    required this.onStar,
    required this.onDelete,
  });

  final Message message;
  final VoidCallback onTap;
  final VoidCallback onStar;
  final VoidCallback onDelete;

  static bool _isImage(String path) => !path.toLowerCase().endsWith('.pdf');

  @override
  Widget build(BuildContext context) {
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
      onTap: onTap,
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
                for (final path in images)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      absoluteUrl(path)!,
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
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
                icon: Icon(
                  message.isStarred ? Icons.star : Icons.star_border,
                  color: message.isStarred ? AppColors.amber400 : muted,
                ),
                onPressed: onStar,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.delete_outline, color: muted),
                onPressed: onDelete,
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
