import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/currency_formatter.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/core/widgets/app_card.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/bloc/targets_bloc.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/widgets/amount_quick_add.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/widgets/category_chips.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/widgets/priority_switch.dart';

/// New or Edit Savings Target form matching Figma `Transaction Report.png`.
class NewTargetPage extends StatefulWidget {
  const NewTargetPage({
    super.key,
    required this.onClose,
    required this.onCreated,
    this.existingTarget,
    this.onUpdated,
    this.onBellTap,
    this.onAvatarTap,
  });

  final VoidCallback onClose;
  final ValueChanged<String> onCreated;
  final SavingsTarget? existingTarget;
  final VoidCallback? onUpdated;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  @override
  State<NewTargetPage> createState() => _NewTargetPageState();
}

class _NewTargetPageState extends State<NewTargetPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController(text: '4,500');

  TargetCategory _category = TargetCategory.emergency;
  DateTime? _targetDate = DateTime(2026, 9, 30);
  bool _isPriority = true;
  int? _lastQuickAdd = 5000;

  bool get _isEditing => widget.existingTarget != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTarget;
    if (existing != null) {
      _name.text = existing.name;
      _amount.text = Money.number(existing.targetAmount);
      _category = existing.category;
      _targetDate = existing.targetDate;
      _isPriority = existing.isPriority;
      _lastQuickAdd = null;
    }
  }

  static const _fullMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  int _parseAmount() {
    final cleaned = _amount.text.replaceAll(',', '').trim();
    if (cleaned.isEmpty) return 0;
    final parsed = double.tryParse(cleaned);
    return parsed == null ? 0 : parsed.round();
  }

  void _quickAdd(int increment) {
    final updated = _parseAmount() + increment;
    setState(() {
      _lastQuickAdd = increment;
      _amount.text = Money.number(updated);
    });
  }

  Future<void> _pickDate() async {
    final initial = _targetDate ?? DateTime.now().add(const Duration(days: 90));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _targetDate = picked);
    }
  }

  void _submitTarget() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final params = TargetDraftParams(
      name: _name.text.trim(),
      targetAmount: _parseAmount(),
      category: _category,
      targetDate: _targetDate,
      isPriority: _isPriority,
    );
    final existing = widget.existingTarget;
    if (existing != null) {
      context.read<TargetsBloc>().add(
            TargetUpdatedRequested(targetId: existing.id, params: params),
          );
    } else {
      context.read<TargetsBloc>().add(TargetCreatedRequested(params));
    }
  }

  void _saveDraft() {
    final nameError =
        Validators.required(_name.text, 'Enter a target name to save draft');
    if (nameError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(nameError)),
      );
      return;
    }
    context.read<TargetsBloc>().add(
          TargetDraftSavedRequested(
            TargetDraftParams(
              name: _name.text.trim(),
              targetAmount: _parseAmount(),
              category: _category,
              targetDate: _targetDate,
              isPriority: _isPriority,
            ),
          ),
        );
  }

  void _openDraftsSheet(List<SavingsTarget> drafts) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Saved Drafts (${drafts.length})', style: AppText.h3),
              const SizedBox(height: AppDimens.s12),
              if (drafts.isEmpty)
                const Text('No saved drafts yet.', style: AppText.paragraphSmall)
              else
                for (final draft in drafts)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(draft.name, style: AppText.paragraphMediumBold),
                    subtitle: Text(Money.ugx(draft.targetAmount)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      setState(() {
                        _name.text = draft.name;
                        _amount.text = Money.number(draft.targetAmount);
                        _category = draft.category;
                        _targetDate = draft.targetDate;
                        _isPriority = draft.isPriority;
                      });
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Open Horizon';
    return '${_fullMonths[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<TargetsBloc, TargetsState>(
        listenWhen: (prev, curr) =>
            prev.submitStatus != curr.submitStatus ||
            prev.lastAction != curr.lastAction,
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent == false) return;
          final bloc = context.read<TargetsBloc>();

          if (state.submitStatus == ViewStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Something went wrong')),
            );
            bloc.add(const TargetSubmissionCleared());
          } else if (state.submitStatus == ViewStatus.success) {
            if (state.lastAction == TargetSubmissionAction.created &&
                state.lastSubmittedTarget != null) {
              final createdName = state.lastSubmittedTarget!.name;
              bloc.add(const TargetSubmissionCleared());
              widget.onCreated(createdName);
            } else if (state.lastAction == TargetSubmissionAction.updated) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message ?? 'Target updated')),
              );
              bloc.add(const TargetSubmissionCleared());
              (widget.onUpdated ?? widget.onClose)();
            } else if (state.lastAction == TargetSubmissionAction.draftSaved) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message ?? 'Draft saved')),
              );
              bloc.add(const TargetSubmissionCleared());
            }
          }
        },
        builder: (context, state) {
          final drafts = state.overview?.drafts ?? const <SavingsTarget>[];
          final unread = state.overview?.unreadNotifications ?? 0;
          final submitting = state.submitStatus == ViewStatus.loading;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.s24,
              AppDimens.s16,
              AppDimens.s24,
              AppDimens.s24,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageHeader(
                    title: 'Savings Targets',
                    showBack: false,
                    showAvatarBell: true,
                    unreadCount: unread,
                    onBellTap: widget.onBellTap,
                    onAvatarTap: widget.onAvatarTap,
                  ),
                  const SizedBox(height: AppDimens.s16),
                  Row(
                    children: [
                      InkResponse(
                        key: const Key('new_target_close'),
                        radius: 20,
                        onTap: widget.onClose,
                        child: const Icon(
                          Icons.close_rounded,
                          size: 24,
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(width: AppDimens.s12),
                      Expanded(
                        child: Text(
                          _isEditing ? 'Edit Target' : 'New Target',
                          style: AppText.h3,
                        ),
                      ),
                      if (!_isEditing)
                        Material(
                          color: const Color(0xFFF0F1F5),
                          borderRadius: BorderRadius.circular(18),
                          child: InkWell(
                            key: const Key('new_target_drafts_button'),
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _openDraftsSheet(drafts),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimens.s12,
                                vertical: 6,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.bookmark_border_rounded,
                                    size: 15,
                                    color: AppColors.textHeading,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Drafts (${drafts.length})',
                                    style: AppText.paragraphSmallBold
                                        .copyWith(color: AppColors.textHeading),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.s16),
                  AppCard(
                    padding: const EdgeInsets.all(AppDimens.cardPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Target Name',
                                style: AppText.paragraphSmallBold,
                              ),
                            ),
                            Text(
                              'Required',
                              style: AppText.paragraphSmall
                                  .copyWith(color: AppColors.textMuted),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimens.s8),
                        TextFormField(
                          key: const Key('target_name_field'),
                          controller: _name,
                          textInputAction: TextInputAction.next,
                          style: AppText.input,
                          validator: (v) =>
                              Validators.required(v, 'Enter a target name'),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFFF3F4F6),
                            hintText: 'e.g. Rainy Day Fund, School Fees',
                            prefixIcon: const Icon(
                              Icons.edit_note_rounded,
                              color: AppColors.textSecondary,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppDimens.s16),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Target Amount',
                                style: AppText.paragraphSmallBold,
                              ),
                            ),
                            Text(
                              'UGX',
                              style: AppText.paragraphSmallBold
                                  .copyWith(color: AppColors.primaryDeep),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimens.s8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimens.s16,
                            vertical: AppDimens.s8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Text(
                                'UGX',
                                style: AppText.h1.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryDeep,
                                ),
                              ),
                              const SizedBox(width: AppDimens.s12),
                              Expanded(
                                child: TextFormField(
                                  key: const Key('target_amount_field'),
                                  controller: _amount,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'[\d,\.]'),
                                    ),
                                  ],
                                  validator: (_) => _parseAmount() <= 0
                                      ? 'Enter an amount greater than UGX 0'
                                      : null,
                                  style: AppText.h1.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textHeading,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    errorBorder: InputBorder.none,
                                    focusedErrorBorder: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                    hintText: '0',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppDimens.s12),
                        Center(
                          child: AmountQuickAdd(
                            highlightedAmount: _lastQuickAdd,
                            onAdd: _quickAdd,
                          ),
                        ),
                        const SizedBox(height: AppDimens.s16),
                        const Text('Category', style: AppText.paragraphSmallBold),
                        const SizedBox(height: AppDimens.s8),
                        CategoryChips(
                          selected: _category,
                          onChanged: (c) => setState(() => _category = c),
                        ),
                        const SizedBox(height: AppDimens.s16),
                        Container(
                          padding: const EdgeInsets.all(AppDimens.s12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 20,
                                  color: AppColors.primaryDeep,
                                ),
                              ),
                              const SizedBox(width: AppDimens.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Target Date',
                                      style: AppText.paragraphSmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      _formatDate(_targetDate),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppText.paragraphMediumBold,
                                    ),
                                  ],
                                ),
                              ),
                              Material(
                                color: AppColors.surface,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  key: const Key('target_date_picker_button'),
                                  customBorder: const CircleBorder(),
                                  onTap: _pickDate,
                                  child: const SizedBox(
                                    width: 38,
                                    height: 38,
                                    child: Icon(
                                      Icons.edit_calendar_outlined,
                                      size: 18,
                                      color: AppColors.textHeading,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppDimens.s16),
                        PrioritySwitch(
                          value: _isPriority,
                          onChanged: (v) => setState(() => _isPriority = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimens.s20),
                  AppButton(
                    label: _isEditing ? 'Save Changes' : 'Create Savings Target',
                    icon: _isEditing
                        ? Icons.check_circle_outline_rounded
                        : Icons.add_circle_outline_rounded,
                    isLoading: submitting,
                    onPressed: _submitTarget,
                  ),
                  if (!_isEditing) ...[
                    const SizedBox(height: AppDimens.s16),
                    Center(
                      child: AppTextLink(
                        'Save as Draft & Finish Later',
                        onPressed: submitting ? null : _saveDraft,
                        style: AppText.paragraphMedium
                            .copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
