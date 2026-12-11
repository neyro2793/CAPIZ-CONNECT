import 'package:material_ui/material_ui.dart';

enum AppStatus { loading, empty, offline, error }

class AppStatusView extends StatelessWidget {
  const AppStatusView({
    required this.status,
    required this.title,
    required this.message,
    this.onRetry,
    this.retryLabel,
    this.compact = false,
    super.key,
  });

  final AppStatus status;
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = switch (status) {
      AppStatus.loading => null,
      AppStatus.empty => Icons.inbox_outlined,
      AppStatus.offline => Icons.cloud_off_outlined,
      AppStatus.error => Icons.error_outline,
    };

    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 28),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon == null)
                const SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(strokeWidth: 3),
                )
              else
                Icon(icon, size: 36, color: colors.primary),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
              if (onRetry != null && retryLabel != null) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(retryLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
