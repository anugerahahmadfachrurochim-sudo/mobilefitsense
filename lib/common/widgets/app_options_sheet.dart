import 'package:material_ui/material_ui.dart';

class AppOption<T> {
  const AppOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

Future<T?> showAppOptionsSheet<T>({
  required BuildContext context,
  required String title,
  required List<AppOption<T>> options,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          RadioGroup<T>(
            groupValue: selected,
            onChanged: (value) {
              if (value != null) Navigator.of(context).pop(value);
            },
            child: Column(
              children: options
                  .map(
                    (option) => RadioListTile<T>(
                      value: option.value,
                      title: Text(option.label),
                      secondary: option.icon == null ? null : Icon(option.icon),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    ),
  );
}
