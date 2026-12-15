import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'l10n_ext.dart';
import 'state.dart';
import 'version.dart';

/// Endereço público do projeto.
const repoSite = 'https://github.com/LucianoSkx/xiso-studio';

/// Abre um endereço no navegador padrão; sem navegador, fica em silêncio.
Future<void> abrirUrl(String url) async {
  try {
    await Process.start('xdg-open', [url]);
  } catch (_) {
    // ambiente sem xdg-open: nada a fazer
  }
}

/// Linhas de informação exibidas no Sobre e copiadas para a área de transferência.
String aboutInfoText(AppState state) {
  final linhas = [
    'XISO Studio $appVersion',
    'extract-xiso ${state.version.isEmpty ? '—' : state.version} (embedded)',
    '${Platform.operatingSystem} ${Platform.operatingSystemVersion}'.trim(),
    'repo: $repoSite',
  ];
  return linhas.join('\n');
}

/// Ex.: `linux_x64`, lido do mesmo texto que o Dart usa para se identificar.
String _plataforma() {
  final m = RegExp(r'on "([^"]+)"').firstMatch(Platform.version);
  return m?.group(1) ?? Platform.operatingSystem;
}

/// Versão do Dart VM que vem no bundle (o Flutter não expõe a dele aqui).
String _runtime() {
  final m = RegExp(r'^(\S+)').firstMatch(Platform.version);
  return 'Dart ${m?.group(1) ?? '?'}';
}

Future<void> showXisoAbout(BuildContext context, AppState state) {
  return showDialog<void>(
    context: context,
    builder: (_) => _AboutBox(state: state),
  );
}

class _AboutBox extends StatelessWidget {
  const _AboutBox({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final l = context.l10n;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.colorScheme.outlineVariant),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Header(state: state),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionLabel(l.aboutBuildTitle),
                        const SizedBox(height: 8),
                        _InfoGrid(state: state),
                        const SizedBox(height: 16),
                        Divider(height: 1, color: t.colorScheme.outlineVariant),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.aboutMadeBy,
                                style: t.textTheme.bodySmall?.copyWith(
                                  color: t.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: l.aboutCopy,
                              icon: const Icon(
                                Icons.copy_all_outlined,
                                size: 16,
                              ),
                              visualDensity: VisualDensity.compact,
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: aboutInfoText(state)),
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l.aboutCopied)),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _SectionLabel(l.creditsThanks),
                        const SizedBox(height: 8),
                        _CreditRow(
                          icon: Icons.terminal,
                          title: 'extract-xiso',
                          text: l.creditExtractXiso,
                        ),
                        _CreditRow(
                          icon: Icons.flutter_dash,
                          title: 'Flutter',
                          text: l.creditFlutter,
                        ),
                        _CreditRow(
                          icon: Icons.desktop_windows_outlined,
                          title: 'GTK',
                          text: l.creditGtk,
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: t.colorScheme.surfaceContainerHighest
                                .withValues(alpha: .5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            l.creditXboxNotice,
                            style: t.textTheme.bodySmall?.copyWith(
                              color: t.colorScheme.onSurfaceVariant,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                const _Footer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Faixa superior com a identidade do app.
class _Header extends StatelessWidget {
  const _Header({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final l = context.l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            t.colorScheme.primary.withValues(alpha: .22),
            t.colorScheme.surfaceContainerHigh,
          ],
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.asset(
              'packaging/icons/xiso-studio-128.png',
              width: 52,
              height: 52,
              errorBuilder: (_, __, ___) =>
                  const SizedBox(width: 52, height: 52),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      l.appName,
                      style: t.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: t.colorScheme.primary.withValues(alpha: .18),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: t.colorScheme.primary.withValues(alpha: .35),
                        ),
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
                const SizedBox(height: 2),
                Text(
                  l.aboutTagline,
                  style: t.textTheme.bodySmall?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rótulo de seção em caixa alta discreto.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Text(
      text.toUpperCase(),
      style: t.textTheme.labelSmall?.copyWith(
        letterSpacing: 1.1,
        fontWeight: FontWeight.w700,
        color: t.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Pares rótulo/valor em duas colunas alinhadas.
class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final l = context.l10n;
    final linhas = <(String, String)>[
      (l.aboutApp, appVersion),
      (l.aboutTool, state.version.isEmpty ? '—' : state.version),
      (l.aboutSystem, _plataforma()),
      (l.aboutRuntime, _runtime()),
      (l.aboutLicense, l.aboutLicenseValue),
    ];

    return Column(
      children: [
        for (final (rotulo, valor) in linhas)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 116,
                  child: Text(
                    rotulo,
                    style: t.textTheme.bodySmall?.copyWith(
                      color: t.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: SelectableText(
                    valor,
                    style: t.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Item de agradecimento: ícone, nome da tecnologia e descrição.
class _CreditRow extends StatelessWidget {
  const _CreditRow({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: t.colorScheme.primary.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(icon, size: 15, color: t.colorScheme.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: t.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  text,
                  style: t.textTheme.bodySmall?.copyWith(
                    color: t.colorScheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Rodapé fixo com o link do repositório.
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: t.colorScheme.surfaceContainerHighest.withValues(alpha: .45),
        border: Border(top: BorderSide(color: t.colorScheme.outlineVariant)),
      ),
      child: Row(
        children: [
          Flexible(
            child: _LinkChip(
              icon: Icons.code,
              label: repoSite.replaceFirst('https://', ''),
              onTap: () => abrirUrl(repoSite),
            ),
          ),
          const SizedBox(width: 8),
          const Spacer(),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    );
  }
}

/// Link em forma de pílula, usado no rodapé.
class _LinkChip extends StatelessWidget {
  const _LinkChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: t.colorScheme.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: t.textTheme.bodySmall?.copyWith(
                  color: t.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
