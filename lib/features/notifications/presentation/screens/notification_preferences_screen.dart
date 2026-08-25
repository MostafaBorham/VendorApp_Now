import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import 'package:nowdelivery_vendor_app/features/notifications/di/notifications_providers.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/entities/vendor_notification.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/usecases/notifications_queries.dart';

typedef _ChannelKey = (String type, String category, String channel);

class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  ConsumerState<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends ConsumerState<NotificationPreferencesScreen>
    with TickerProviderStateMixin {
  List<NotificationPreference> _preferences = const [];
  bool _isLoading = true;
  bool _hasError = false;
  bool _isSaving = false;
  Timer? _toggleDebounce;
  final List<NotificationPreferenceUpdate> _pendingToggles = [];
  final Set<_ChannelKey> _failedTiles = <_ChannelKey>{};
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _shakeAnimation =
        TweenSequence<double>([
          TweenSequenceItem<double>(tween: Tween(begin: 0, end: -6), weight: 1),
          TweenSequenceItem<double>(tween: Tween(begin: -6, end: 6), weight: 2),
          TweenSequenceItem<double>(tween: Tween(begin: 6, end: -6), weight: 2),
          TweenSequenceItem<double>(tween: Tween(begin: -6, end: 6), weight: 2),
          TweenSequenceItem<double>(tween: Tween(begin: 6, end: 0), weight: 1),
        ]).animate(
          CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut),
        );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadPreferences();
    });
  }

  @override
  void dispose() {
    _toggleDebounce?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final useCase = ref.read(fetchNotificationPreferencesUseCaseProvider);
      final result = await useCase(const FetchNotificationPreferencesQuery());
      if (mounted) {
        setState(() {
          _preferences = result;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    }
  }

  _ChannelKey _keyFor(
    NotificationPreference pref,
    NotificationPreferenceChannel ch,
  ) => (pref.type, pref.category, ch.channel);

  void _toggleChannel(
    NotificationPreference pref,
    NotificationPreferenceChannel channel,
  ) {
    if (!mounted) return;
    unawaited(HapticFeedback.lightImpact());
    final key = _keyFor(pref, channel);
    final nextEnabled = !channel.enabled;

    setState(() {
      _failedTiles.remove(key);
      _preferences = _preferences
          .map((p) {
            if (p.type != pref.type || p.category != pref.category) return p;
            return p.copyWithChannelsUpdated(channel.channel, nextEnabled);
          })
          .toList(growable: false);
      final toggle = NotificationPreferenceUpdate(
        type: pref.type,
        category: pref.category,
        channel: channel.channel,
        enabled: nextEnabled,
      );
      _pendingToggles.removeWhere(
        (t) => t.type == toggle.type && t.channel == toggle.channel,
      );
      _pendingToggles.add(toggle);
    });

    _toggleDebounce?.cancel();
    _toggleDebounce = Timer(
      const Duration(milliseconds: 300),
      _flushPendingToggles,
    );
  }

  Future<void> _flushPendingToggles() async {
    if (_pendingToggles.isEmpty || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final toggles = List<NotificationPreferenceUpdate>.unmodifiable(
      _pendingToggles,
    );
    _pendingToggles.clear();
    final failedKeys = <_ChannelKey>[];

    final snapshotPrefs = List<NotificationPreference>.from(_preferences);
    setState(() => _isSaving = true);
    try {
      final useCase = ref.read(updateNotificationPreferencesUseCaseProvider);
      final updated = await useCase(
        UpdateNotificationPreferencesCommand(toggles: toggles),
      );
      if (mounted) {
        setState(() {
          _preferences = updated;
          _failedTiles.clear();
        });
      }
    } catch (_) {
      for (final t in toggles) {
        failedKeys.add((t.type, t.category, t.channel));
      }
      if (!mounted) return;
      setState(() {
        _preferences = snapshotPrefs;
        for (final k in failedKeys) {
          _failedTiles.add(k);
        }
      });
      if (mounted) {
        unawaited(_shakeController.forward(from: 0));
        messenger.showSnackBar(
          SnackBar(
            content: CommonText(
              context.translate.notificationsPrefsSaveFailed,
              color: AppColors.white,
              fontSize: 14,
              weight: FontWeight.w500,
            ),
            backgroundColor: AppColors.neutral1000,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CommonAppBarWithBackButton(
        title: context.translate.notificationsPrefsTitle,
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hasError) {
      return AsyncContentMessageState(
        message: context.translate.notificationsPrefsLoadFailed,
        onRetry: _loadPreferences,
      );
    }
    if (_preferences.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CommonText(
                context.translate.notificationsPrefsEmptyTitle,
                fontSize: 18,
                weight: FontWeight.w700,
                color: AppColors.neutral1200,
              ),
              const Gap(8),
              CommonText(
                context.translate.notificationsPrefsEmptyMsg,
                fontSize: 14,
                weight: FontWeight.w400,
                color: AppColors.neutral700,
                alignment: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        for (var i = 0; i < _preferences.length; i++) ...[
          _PreferenceSection(pref: _preferences[i]),
          for (final channel in _preferences[i].channels)
            AnimatedBuilder(
              animation: _shakeController,
              builder: (context, child) {
                final key = _keyFor(_preferences[i], channel);
                final failed = _failedTiles.contains(key);
                if (!failed) return child!;
                return Transform.translate(
                  offset: Offset(_shakeAnimation.value, 0),
                  child: child,
                );
              },
              child: AnimatedBuilder(
                animation: _shakeController,
                builder: (context, child) {
                  final key = _keyFor(_preferences[i], channel);
                  final failed = _failedTiles.contains(key);
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: failed
                          ? AppColors.danger.withValues(alpha: 0.06)
                          : Colors.transparent,
                    ),
                    child: child,
                  );
                },
                child: _ChannelSwitchTile(
                  pref: _preferences[i],
                  channel: channel,
                  onToggle: () => _toggleChannel(_preferences[i], channel),
                  disabled: _isSaving,
                ),
              ),
            ),
          if (i != _preferences.length - 1) ...[
            const Gap(8),
            const Divider(height: 1, color: AppColors.neutral100),
            const Gap(8),
          ],
        ],
      ],
    );
  }
}

class _PreferenceSection extends StatelessWidget {
  const _PreferenceSection({required this.pref});

  final NotificationPreference pref;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            pref.label,
            fontSize: 16,
            weight: FontWeight.w700,
            color: AppColors.neutral1200,
          ),
          const Gap(4),
          CommonText(
            _categoryDescription(context, pref.category),
            fontSize: 13,
            weight: FontWeight.w400,
            color: AppColors.neutral500,
          ),
        ],
      ),
    );
  }

  String _categoryDescription(BuildContext context, String category) {
    return switch (category) {
      'orders' => context.translate.notificationsPrefsDescOrders,
      'wallet' => context.translate.notificationsPrefsDescWallet,
      'account' => context.translate.notificationsPrefsDescAccount,
      'catalog' => context.translate.notificationsPrefsDescCatalog,
      'violations' => context.translate.notificationsPrefsDescViolations,
      'system' => context.translate.notificationsPrefsDescSystem,
      _ => '',
    };
  }
}

class _ChannelSwitchTile extends StatelessWidget {
  const _ChannelSwitchTile({
    required this.pref,
    required this.channel,
    required this.onToggle,
    this.disabled = false,
  });

  final NotificationPreference pref;
  final NotificationPreferenceChannel channel;
  final VoidCallback onToggle;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final label = switch (channel.channel) {
      'push' => context.translate.notificationsChannelPush,
      'email' => context.translate.notificationsChannelEmail,
      'sms' => context.translate.notificationsChannelSms,
      _ => channel.channel,
    };
    final subtitle = switch (channel.channel) {
      'push' => context.translate.notificationsChannelPushDesc,
      'email' => context.translate.notificationsChannelEmailDesc,
      'sms' => context.translate.notificationsChannelSmsDesc,
      _ => '',
    };
    return SwitchListTile.adaptive(
      value: channel.enabled,
      onChanged: disabled ? null : (_) => onToggle(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      title: CommonText(
        label,
        fontSize: 15,
        weight: FontWeight.w600,
        color: AppColors.neutral1000,
      ),
      subtitle: CommonText(
        subtitle,
        fontSize: 13,
        weight: FontWeight.w400,
        color: AppColors.neutral500,
      ),
      activeThumbColor: AppColors.primary500Main,
      activeTrackColor: AppColors.primaryAlpha10,
    );
  }
}
