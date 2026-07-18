import 'package:flutter/material.dart';

import '../theme/halo_tokens.dart';
import 'halo_widgets.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = 'Loading…'});

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 32,
            width: 32,
            child: CircularProgressIndicator(color: t.primary, strokeWidth: 3),
          ),
          const SizedBox(height: Sp.s16),
          Text(message, style: TextStyle(color: t.textSecondary)),
        ],
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.inbox_rounded,
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Sp.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(Sp.s16),
              decoration: BoxDecoration(
                color: t.primaryContainer,
                borderRadius: BorderRadius.circular(Rd.lg),
              ),
              child: Icon(icon, color: t.primary, size: 32),
            ),
            const SizedBox(height: Sp.s16),
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: Sp.s8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: t.textSecondary),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: Sp.s20),
              SizedBox(
                width: 220,
                child: PrimaryButton(label: actionLabel!, onPressed: onAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Sp.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, color: t.error, size: 40),
            const SizedBox(height: Sp.s16),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: Sp.s8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: t.textSecondary),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: Sp.s20),
              SizedBox(
                width: 160,
                child: PrimaryButton(
                  label: 'Try again',
                  icon: Icons.refresh_rounded,
                  onPressed: onRetry,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
