import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/appColors.dart';
import '../../core/theme/appTheme.dart';
import '../../controllers/homeController.dart';
import '../../widgets/common/errorState.dart';
import '../../widgets/common/loadingIndicator.dart';
import '../../views/user/platformCard.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<HomeController>();

    return Scaffold(
      body: SafeArea(
        child: c.isLoading
            ? const LoadingIndicator()
            : c.error != null
                ? ErrorState(message: c.error!, onRetry: c.retry)
                : _Content(c: c),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.c});

  final HomeController c;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      'All your social\nplatforms, one place',
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        height: 1.15,
                      ),
                    ),
                  ),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: AppColors.onPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Stat cards
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Platforms',
                      value: c.activePlatforms,
                      icon: Icons.apps_rounded,
                      background: AppColors.surface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Channels live',
                      value: c.totalChannels,
                      icon: Icons.bolt_rounded,
                      background: AppColors.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                'Platforms',
                style: textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
            ]),
          ),
        ),

        // Platform grid
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 160,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final p = c.platforms[i];
                return PlatformCard(
                  platform: p,
                  channelCount: c.channelCount(p.type),
                  onTap: () {
                    // TODO: navigate to ChannelsScreen filtered by p.type
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${p.name} channels coming next')),
                    );
                  },
                );
              },
              childCount: c.platforms.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.background,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.textPrimary),
              const SizedBox(width: 8),
              Text(label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary)),
            ],
          ),
          const Spacer(),
          Text(
            '$value',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
          ),
        ],
      ),
    );
  }
}