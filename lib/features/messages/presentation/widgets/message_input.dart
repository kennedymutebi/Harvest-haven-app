import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';

/// Rounded message input field + circular send arrow button matching Figma
/// `Message.png` (idle lavender circle) and `Message (1).png` (active green
/// gradient circle).
class MessageInput extends StatefulWidget {
  const MessageInput({
    super.key,
    required this.onSend,
    this.isSending = false,
  });

  final ValueChanged<String> onSend;
  final bool isSending;

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final _controller = TextEditingController();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final next = _controller.text.trim().isNotEmpty;
    if (next != _hasText) {
      setState(() => _hasText = next);
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onTextChanged)
      ..dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.isSending) return;
    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final active = _hasText && !widget.isSending;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.s24,
        AppDimens.s8,
        AppDimens.s24,
        AppDimens.s16,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('chat_message_input'),
              controller: _controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submit(),
              style: AppText.input,
              cursorColor: AppColors.primaryDark,
              decoration: InputDecoration(
                hintText: 'Type something....',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.s16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radius),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radius),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimens.radius),
                  borderSide: const BorderSide(
                    color: AppColors.primaryDark,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppDimens.s12),
          Material(
            color: Colors.transparent,
            child: Ink(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: active ? AppColors.primaryGradient : null,
                color: active ? null : AppColors.inactive,
              ),
              child: InkWell(
                key: const Key('chat_send_button'),
                customBorder: const CircleBorder(),
                onTap: active ? _submit : null,
                child: Center(
                  child: widget.isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onPrimary,
                          ),
                        )
                      : const Icon(
                          Icons.arrow_forward_rounded,
                          size: 22,
                          color: AppColors.onPrimary,
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
