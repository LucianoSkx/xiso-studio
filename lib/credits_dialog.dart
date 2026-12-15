import 'dart:io';

import 'package:flutter/material.dart';
import 'l10n_ext.dart';
import 'state.dart';
import 'version.dart';

/// Abre o diálogo de Créditos dentro da janela.
Future<void> showXisoCredits(BuildContext context, AppState state) {
  return showDialog<void>(
    context: context,
    builder: (_) => _CreditsBox(state: state),
  );
}

class _CreditsBox extends StatelessWidget {
  const _CreditsBox({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
...content rows using extractToolName(state)...

  @override
  Widget build(BuildContext context) {
    final state = context.widgetState;
    final t = Theme.of(context);
    final l = context.l10n;

    final rows = <Widget>[
      Text(
        l.creditsIntro,
        style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 16),
      Text(l.creditsThanks, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      linha(l.creditExtractXiso, extractToolName(state)),
      linha(l.creditFlutter,
          'Flutter / Dart ${Platform.version.split(' ').first}'),
      linha(l.creditGtk, '${Platform.operatingSystem}/${Platform.operatingSystemVersion}'.trim()),
      Text(
        l.creditXboxNotice,
        style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
      ),
    ];

    return AlertDialog(
      backgroundColor: const Color(0xFF14161C),
      titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      title: Row(
        children: [
          Image.asset(
            'packaging/icons/xiso-studio-128.png',
            width: 36,
            height: 36,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.info_outline, size: 30, color: Color(0xFF52B043)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.appName,
                  style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  l.creditsTitle,
                  style: t.textTheme.bodySmall?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: t.colorScheme.primary.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'v$appVersion',
              style: t.textTheme.labelSmall?.copyWith(
                color: t.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width < 560 ? MediaQuery.of(context).size.width - 32 : 520,
        ),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: rows)),
      ),
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => abrirUrl(repoSite),
          icon: const Icon(Icons.code, size: 16),
          label: Text(l.aboutOpenRepo),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.actionClose),
        ),
      ],
    );
  }
}

/// Nome do extract-xiso embutido ou placeholder caso ainda esteja preparando.
String extractToolName(AppState state) =>
    state.version.isEmpty ? '—' : 'extract-xiso v${state.version}';


/// Linha simples label: valor para a listagem de créditos.
Widget linha(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 150,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, color: Colors.white70),
          ),
        ),
      ],
    ),
  );
}
