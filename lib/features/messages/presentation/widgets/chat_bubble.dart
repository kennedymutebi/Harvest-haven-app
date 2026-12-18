import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';

/// Chat message bubble matching Figma `Message.png` and `Message (1).png`.
///
/// - Received (admin/support): left-aligned lavender-grey (`#F2F1F9`), dark
///   text with account IDs (e.g. `AMT001`) highlighted in brand green.
/// - Sent (member): right-aligned metallic green gradient with white text and
///   a compact read/sent receipt checkmark.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

  final ChatMessage message;

  static final _accountIdPattern = RegExp(r'\b[A-Z]{2,4}\d{3,6}\b');

  @override
  Widget build(BuildContext context) {
    final isMe = message.isFromMe;
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.76;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxBubbleWidth),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.s16,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: isMe ? null : AppColors.inactive,
            gradient: isMe ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              isMe
                  ? Text(
                      message.text,
                      style: AppText.paragraphMedium.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  : _buildHighlightedText(message.text),
              if (isMe) ...[
                const SizedBox(height: 4),
                Icon(
                  message.isRead
                      ? Icons.done_all_rounded
                      : Icons.done_rounded,
                  key: Key('chat_receipt_${message.id}'),
                  size: 14,
                  color: message.isRead
                      ? AppColors.onPrimary
                      : AppColors.onPrimary.withValues(alpha: 0.7),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedText(String text) {
    final matches = _accountIdPattern.allMatches(text);
    if (matches.isEmpty) {
      return Text(
        text,
        style: AppText.paragraphMedium.copyWith(color: AppColors.textHeading),
      );
    }

    final spans = <TextSpan>[];
    var lastEnd = 0;
    for (final m in matches) {
      if (m.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, m.start)));
      }
      spans.add(
        TextSpan(
          text: m.group(0),
          style: AppText.paragraphMediumBold
              .copyWith(color: AppColors.primaryDark),
        ),
      );
      lastEnd = m.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    return Text.rich(
      TextSpan(
        style: AppText.paragraphMedium.copyWith(color: AppColors.textHeading),
        children: spans,
      ),
    );
  }
}
