import 'package:material_ui/material_ui.dart';

class AppOption<T> {
  const AppOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Opens a rounded, searchable option sheet and returns the chosen value.
///
/// Every select in the app goes through this sheet so long lists stay easy to
/// navigate and the corners match the rest of the design system.
Future<T?> showAppOptionsSheet<T>({
  required BuildContext context,
  required String title,
  required List<AppOption<T>> options,
  T? selected,
  String? searchHint,
  String noResultsLabel = '',
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (context) => _SearchableOptionsSheet<T>(
      title: title,
      options: options,
      selected: selected,
      searchHint: searchHint,
      noResultsLabel: noResultsLabel,
    ),
  );
}

class _SearchableOptionsSheet<T> extends StatefulWidget {
  const _SearchableOptionsSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.searchHint,
    required this.noResultsLabel,
  });

  final String title;
  final List<AppOption<T>> options;
  final T? selected;
  final String? searchHint;
  final String noResultsLabel;

  @override
  State<_SearchableOptionsSheet<T>> createState() =>
      _SearchableOptionsSheetState<T>();
}

class _SearchableOptionsSheetState<T>
    extends State<_SearchableOptionsSheet<T>> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<AppOption<T>> get _filtered {
    final query = _query.text.trim().toLowerCase();
    if (query.isEmpty) return widget.options;
    return widget.options
        .where((option) => option.label.toLowerCase().contains(query))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final filtered = _filtered;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                widget.title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _query,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: colors.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        widget.noResultsLabel,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 4),
                      itemBuilder: (context, index) {
                        final option = filtered[index];
                        final isSelected = option.value == widget.selected;
                        return Material(
                          color: isSelected
                              ? colors.primary.withValues(alpha: 0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            leading: option.icon == null
                                ? null
                                : Icon(option.icon),
                            title: Text(option.label),
                            trailing: isSelected
                                ? Icon(Icons.check, color: colors.primary)
                                : null,
                            onTap: () =>
                                Navigator.of(context).pop(option.value),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A form-style select that always opens the searchable option sheet.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.icon,
    this.searchHint,
    this.noResultsLabel = '',
  });

  final String label;
  final T value;
  final List<AppOption<T>> options;
  final ValueChanged<T> onChanged;
  final IconData? icon;
  final String? searchHint;
  final String noResultsLabel;

  String get _selectedLabel {
    for (final option in options) {
      if (option.value == value) return option.label;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        final selected = await showAppOptionsSheet<T>(
          context: context,
          title: label,
          options: options,
          selected: value,
          searchHint: searchHint,
          noResultsLabel: noResultsLabel,
        );
        if (selected != null) onChanged(selected);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon == null ? null : Icon(icon),
          suffixIcon: const Icon(Icons.expand_more),
        ),
        child: Text(_selectedLabel),
      ),
    );
  }
}
