import 'package:material_ui/material_ui.dart';

enum AppButtonType { primary, secondary, text, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = AppButtonType.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final Widget button = switch (type) {
      AppButtonType.primary => FilledButton.icon(
        onPressed: loading ? null : onPressed,
        icon: loading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon ?? Icons.check),
        label: Text(label),
      ),
      AppButtonType.secondary => OutlinedButton.icon(
        onPressed: loading ? null : onPressed,
        icon: Icon(icon ?? Icons.arrow_forward),
        label: Text(label),
      ),
      AppButtonType.text => TextButton.icon(
        onPressed: loading ? null : onPressed,
        icon: Icon(icon ?? Icons.chevron_right),
        label: Text(label),
      ),
      AppButtonType.destructive => FilledButton.icon(
        onPressed: loading ? null : onPressed,
        icon: Icon(icon ?? Icons.delete_outline),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      ),
    };
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
