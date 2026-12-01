import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/network/image_url.dart';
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

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: unread ? theme.colorScheme.primaryContainer : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.content.isNotEmpty)
                Text(
                  message.content,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: unread ? FontWeight.w600 : null,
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
                        borderRadius: BorderRadius.circular(8),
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
                  Text(
                    _formatDate(message.createdAt),
                    style: theme.textTheme.bodySmall,
                  ),
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      message.isStarred ? Icons.star : Icons.star_border,
                      color: message.isStarred ? Colors.amber : null,
                    ),
                    onPressed: onStar,
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onDelete,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}  ${two(d.hour)}:${two(d.minute)}';
  }
}
