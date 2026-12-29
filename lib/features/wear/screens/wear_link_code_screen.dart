import 'package:material_ui/material_ui.dart';

import '../../../bindings/app_bindings.dart';
import '../../../localization/app_localizations.dart';
import '../../../utils/theme/app_theme.dart';
import '../services/wear_local_store.dart';
import '../wear_scaffold.dart';

/// Round-screen-friendly 6-digit pairing code entry on Wear OS.
///
/// Exchanges the short-lived code generated on the phone (`Health Sync`) for a
/// revocable backend device token linked to the phone's verified Google /
/// Firebase account.
class WearLinkCodeScreen extends StatefulWidget {
  const WearLinkCodeScreen({super.key, this.localStore});

  final WearLocalStore? localStore;

  @override
  State<WearLinkCodeScreen> createState() => _WearLinkCodeScreenState();
}

class _WearLinkCodeScreenState extends State<WearLinkCodeScreen> {
  late final WearLocalStore _localStore = widget.localStore ?? WearLocalStore();
  String _code = '';
  bool _submitting = false;
  String? _status;
  bool _isError = false;

  void _append(String digit) {
    if (_submitting || _code.length >= 6) return;
    setState(() {
      _code += digit;
      _status = null;
      _isError = false;
    });
  }

  void _backspace() {
    if (_submitting || _code.isEmpty) return;
    setState(() {
      _code = _code.substring(0, _code.length - 1);
      _status = null;
      _isError = false;
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_code.length != 6 || _submitting) return;
    final bindings = AppBindingsScope.maybeOf(context);
    if (bindings == null) {
      setState(() {
        _status = l10n.wearCodeInvalid;
        _isError = true;
      });
      return;
    }
    setState(() {
      _submitting = true;
      _status = null;
      _isError = false;
    });
    try {
      final account = await bindings.wearLinkRepository.exchangePairingCode(
        code: _code,
        deviceName: 'Wear OS',
      );
      await _localStore.saveLinkedAccount(account);
      try {
        await _localStore.flushToBackend(
          activityRepository: bindings.activityRepository,
          healthApi: bindings.healthApi,
        );
      } catch (_) {
        // Pending queue stays local if network drops right after linking.
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _status = l10n.wearCodeInvalid;
        _isError = true;
        _submitting = false;
      });
    }
  }

  String _formattedCode() {
    final padded = _code.padRight(6, '•');
    return '${padded.substring(0, 3)} ${padded.substring(3, 6)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return WearScaffold(
      title: l10n.wearLinkWithCode,
      showBackButton: true,
      children: [
        Text(
          l10n.wearEnterCode,
          textAlign: TextAlign.center,
          style: const TextStyle(color: FitSenseTheme.muted, fontSize: 10),
        ),
        const SizedBox(height: 6),
        WearCard(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          borderColor: _isError
              ? const Color(0xFFFF453A)
              : FitSenseTheme.lime.withValues(alpha: 0.45),
          child: Text(
            _formattedCode(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (_status != null) ...[
          const SizedBox(height: 6),
          Text(
            _status!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _isError ? const Color(0xFFFF453A) : FitSenseTheme.lime,
              fontSize: 10,
            ),
          ),
        ],
        const SizedBox(height: 8),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ]) ...[
          Row(
            children: [
              for (final digit in row) ...[
                Expanded(
                  child: _PadButton(
                    label: digit,
                    onTap: () => _append(digit),
                  ),
                ),
                if (digit != row.last) const SizedBox(width: 4),
              ],
            ],
          ),
          const SizedBox(height: 4),
        ],
        Row(
          children: [
            Expanded(
              child: _PadButton(
                label: l10n.wearDeleteDigit,
                icon: Icons.backspace_outlined,
                onTap: _backspace,
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _PadButton(
                label: '0',
                onTap: () => _append('0'),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _PadButton(
                label: l10n.wearConnect,
                icon: _submitting ? null : Icons.check,
                highlight: _code.length == 6,
                onTap: _code.length == 6 && !_submitting ? _submit : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PadButton extends StatelessWidget {
  const _PadButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.highlight = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final bg = highlight
        ? FitSenseTheme.lime
        : FitSenseTheme.darkCard;
    final fg = highlight ? FitSenseTheme.ink : Colors.white;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withValues(alpha: highlight ? 0 : 0.10),
            ),
          ),
          child: icon != null
              ? Icon(icon, size: 16, color: onTap == null ? Colors.white24 : fg)
              : Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: onTap == null ? Colors.white24 : fg,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}
