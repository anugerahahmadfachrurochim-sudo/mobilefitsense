import 'package:material_ui/material_ui.dart';

/// Opens the app's standard rounded bottom sheet.
///
/// Every modal surface in the app goes through this helper so the corners,
/// drag handle and background match the rest of the design system.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool isDismissible = true,
  bool enableDrag = true,
  bool useSafeArea = true,
  bool showDragHandle = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useSafeArea: useSafeArea,
    showDragHandle: showDragHandle,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: builder,
  );
}

/// Asks the user to confirm an action.
///
/// Returns `true` for the confirm button, `false` for cancel and `null` when
/// the sheet is dismissed. [destructive] paints the confirm button with the
/// error color.
Future<bool?> showAppConfirmSheet({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) {
  return showAppSheet<bool>(
    context: context,
    builder: (sheetContext) => _ConfirmSheet(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
    ),
  );
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.title, required this.closeLabel});

  final String title;
  final String closeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        _SheetCloseButton(closeLabel: closeLabel),
      ],
    );
  }
}

class _SheetCloseButton extends StatelessWidget {
  const _SheetCloseButton({required this.closeLabel});

  final String closeLabel;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: closeLabel,
      onPressed: () => Navigator.of(context).pop(),
      icon: const Icon(Icons.close),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(color: colors.onSurfaceVariant, height: 1.4),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(cancelLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: destructive
                      ? FilledButton.styleFrom(
                          backgroundColor: colors.error,
                          foregroundColor: colors.onError,
                        )
                      : null,
                  child: Text(confirmLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shows a short read-only message with a single close button.
Future<void> showAppInfoSheet({
  required BuildContext context,
  required String title,
  required String message,
  required String closeLabel,
}) {
  return showAppSheet<void>(
    context: context,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SheetHeader(title: title, closeLabel: closeLabel),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Shows a scrollable document, such as a privacy policy or export preview.
Future<void> showAppDocumentSheet({
  required BuildContext context,
  required String title,
  required Widget content,
  required String closeLabel,
  List<Widget> Function(BuildContext context)? actionsBuilder,
}) {
  return showAppSheet<void>(
    context: context,
    builder: (sheetContext) {
      final actions = actionsBuilder?.call(sheetContext);
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SheetHeader(title: title, closeLabel: closeLabel),
            const SizedBox(height: 12),
            Flexible(child: SingleChildScrollView(child: content)),
            if (actions != null && actions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
            ],
          ],
        ),
      );
    },
  );
}

/// Shows a blocking loading sheet. Close it with [Navigator.pop] when the
/// background work finishes.
Future<void> showAppLoadingSheet(
  BuildContext context, {
  required String message,
}) {
  return showAppSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    showDragHandle: false,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Row(
        children: [
          const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

/// Shows the app's "about" information in a bottom sheet.
Future<void> showAppAboutSheet({
  required BuildContext context,
  required String appName,
  required String version,
  required String legalese,
  required String closeLabel,
  String? body,
  IconData icon = Icons.fitness_center,
}) {
  return showAppSheet<void>(
    context: context,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final colors = theme.colorScheme;
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: _SheetCloseButton(closeLabel: closeLabel),
            ),
            Center(
              child: CircleAvatar(
                radius: 28,
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                child: Icon(icon, size: 28),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              appName,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              version,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            if (body != null && body.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(body, style: const TextStyle(height: 1.4)),
            ],
            const SizedBox(height: 16),
            Text(
              legalese,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Asks for a single line of text. Returns the trimmed value, or `null` when
/// the sheet is cancelled or dismissed.
Future<String?> showAppTextInputSheet({
  required BuildContext context,
  required String title,
  required String initialValue,
  required String saveLabel,
  required String cancelLabel,
  String? hintText,
  TextInputType? keyboardType,
  bool autocorrect = true,
}) {
  return showAppSheet<String>(
    context: context,
    builder: (sheetContext) => _TextInputSheet(
      title: title,
      initialValue: initialValue,
      saveLabel: saveLabel,
      cancelLabel: cancelLabel,
      hintText: hintText,
      keyboardType: keyboardType,
      autocorrect: autocorrect,
    ),
  );
}

class _TextInputSheet extends StatefulWidget {
  const _TextInputSheet({
    required this.title,
    required this.initialValue,
    required this.saveLabel,
    required this.cancelLabel,
    required this.hintText,
    required this.keyboardType,
    required this.autocorrect,
  });

  final String title;
  final String initialValue;
  final String saveLabel;
  final String cancelLabel;
  final String? hintText;
  final TextInputType? keyboardType;
  final bool autocorrect;

  @override
  State<_TextInputSheet> createState() => _TextInputSheetState();
}

class _TextInputSheetState extends State<_TextInputSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 4,
        bottom: 24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: widget.keyboardType,
            autocorrect: widget.autocorrect,
            decoration: InputDecoration(hintText: widget.hintText),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(widget.cancelLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      Navigator.of(context).pop(_controller.text.trim()),
                  child: Text(widget.saveLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens the calendar in a bottom sheet. Returns the chosen day or `null`.
Future<DateTime?> showAppDatePickerSheet({
  required BuildContext context,
  required String title,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  required String saveLabel,
  required String cancelLabel,
}) {
  return showAppSheet<DateTime>(
    context: context,
    builder: (sheetContext) => _DatePickerSheet(
      title: title,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      saveLabel: saveLabel,
      cancelLabel: cancelLabel,
    ),
  );
}

class _DatePickerSheet extends StatefulWidget {
  const _DatePickerSheet({
    required this.title,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.saveLabel,
    required this.cancelLabel,
  });

  final String title;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String saveLabel;
  final String cancelLabel;

  @override
  State<_DatePickerSheet> createState() => _DatePickerSheetState();
}

class _DatePickerSheetState extends State<_DatePickerSheet> {
  late DateTime _selected = _dateOnly(widget.initialDate);

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: SingleChildScrollView(
              child: CalendarDatePicker(
                initialDate: _selected,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                onDateChanged: (value) =>
                    setState(() => _selected = _dateOnly(value)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(widget.cancelLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(_selected),
                  child: Text(widget.saveLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens an hour/minute picker in a bottom sheet. Returns the chosen time or
/// `null`.
Future<TimeOfDay?> showAppTimePickerSheet({
  required BuildContext context,
  required String title,
  required TimeOfDay initialTime,
  required String saveLabel,
  required String cancelLabel,
}) {
  return showAppSheet<TimeOfDay>(
    context: context,
    builder: (sheetContext) => _TimePickerSheet(
      title: title,
      initialTime: initialTime,
      saveLabel: saveLabel,
      cancelLabel: cancelLabel,
    ),
  );
}

class _TimePickerSheet extends StatefulWidget {
  const _TimePickerSheet({
    required this.title,
    required this.initialTime,
    required this.saveLabel,
    required this.cancelLabel,
  });

  final String title;
  final TimeOfDay initialTime;
  final String saveLabel;
  final String cancelLabel;

  @override
  State<_TimePickerSheet> createState() => _TimePickerSheetState();
}

class _TimePickerSheetState extends State<_TimePickerSheet> {
  late int _hour = widget.initialTime.hour;
  late int _minute = widget.initialTime.minute;

  List<int> get _minutes {
    final values = [for (var minute = 0; minute < 60; minute += 5) minute];
    if (!values.contains(_minute)) values.add(_minute);
    values.sort();
    return values;
  }

  String _two(int value) => value.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '${_two(_hour)} : ${_two(_minute)}',
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var hour = 0; hour < 24; hour++)
                        ChoiceChip(
                          label: Text(_two(hour)),
                          selected: hour == _hour,
                          onSelected: (_) => setState(() => _hour = hour),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final minute in _minutes)
                        ChoiceChip(
                          label: Text(_two(minute)),
                          selected: minute == _minute,
                          onSelected: (_) => setState(() => _minute = minute),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(widget.cancelLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      Navigator.of(context)
                          .pop(TimeOfDay(hour: _hour, minute: _minute)),
                  child: Text(widget.saveLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
