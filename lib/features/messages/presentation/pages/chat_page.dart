import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/empty_view.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/widgets/chat_bubble.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/widgets/message_input.dart';

/// Support chat ("Talk to us") screen matching Figma `Message.png` and
/// `Message (1).png`.
class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    this.onBack,
    this.onBellTap,
    this.onAvatarTap,
  });

  final VoidCallback? onBack;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<MessagesBloc, MessagesState>(
        listenWhen: (prev, curr) =>
            prev.sendStatus != curr.sendStatus ||
            prev.messages.length != curr.messages.length,
        listener: (context, state) {
          if (state.sendStatus == ViewStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message ?? 'Could not send message'),
              ),
            );
          } else if (state.messages.isNotEmpty) {
            _scrollToBottom();
          }
        },
        builder: (context, state) {
          final thread = state.thread;
          final bloc = context.read<MessagesBloc>();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.s24,
                  AppDimens.s16,
                  AppDimens.s24,
                  AppDimens.s8,
                ),
                child: PageHeader(
                  title: 'Talk to us',
                  showBack: widget.onBack != null,
                  onBack: widget.onBack,
                  showAvatarBell: true,
                  unreadCount: thread?.unreadNotifications ?? 0,
                  onBellTap: widget.onBellTap,
                  onAvatarTap: widget.onAvatarTap,
                ),
              ),
              Expanded(child: _buildThreadBody(state, bloc)),
              if (thread != null)
                MessageInput(
                  isSending: state.sendStatus == ViewStatus.loading,
                  onSend: (text) => bloc.add(MessageSent(text)),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildThreadBody(MessagesState state, MessagesBloc bloc) {
    final thread = state.thread;
    if (thread == null) {
      if (state.status == ViewStatus.failure) {
        return ErrorView(
          message: state.message ?? 'Something went wrong',
          onRetry: () => bloc.add(const MessagesRequested()),
        );
      }
      return const LoadingView();
    }

    if (thread.messages.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          bloc.add(const MessagesRequested());
          await bloc.stream.firstWhere((s) => s.status != ViewStatus.loading);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            EmptyView(
              icon: Icons.chat_bubble_outline_rounded,
              message: 'No messages yet. Send us a message below.',
            ),
          ],
        ),
      );
    }

    final items = _buildTimelineItems(thread.messages);
    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(const MessagesRequested());
        await bloc.stream.firstWhere((s) => s.status != ViewStatus.loading);
      },
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppDimens.s24,
          AppDimens.s8,
          AppDimens.s24,
          AppDimens.s16,
        ),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppDimens.s16),
        itemBuilder: (_, index) => items[index],
      ),
    );
  }

  List<Widget> _buildTimelineItems(List<ChatMessage> messages) {
    final widgets = <Widget>[];
    String? lastDate;

    for (var i = 0; i < messages.length; i++) {
      final msg = messages[i];
      final showHeader = lastDate != msg.dateLabel ||
          (i > 0 && !msg.isFromMe && messages[i - 1].isFromMe);
      if (showHeader) {
        widgets.add(
          Center(
            child: Text(
              msg.dateLabel,
              style: AppText.paragraphSmall
                  .copyWith(color: AppColors.textSecondary),
            ),
          ),
        );
        lastDate = msg.dateLabel;
      }
      widgets.add(ChatBubble(message: msg));
    }
    return widgets;
  }
}
