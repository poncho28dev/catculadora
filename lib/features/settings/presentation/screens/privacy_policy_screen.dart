import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/platform.dart';

/// Pantalla nativa 100 % offline con la Política de Privacidad de Catculadora
/// y enlace directo (clickable y copiable) a su versión pública en GitHub Pages.
class PrivacyPolicyScreen extends ConsumerWidget {
  const PrivacyPolicyScreen({super.key});

  static const String privacyPolicyUrl =
      'https://poncho28dev.github.io/catculadora/';
  static const String contactEmail = 'catculadora1@gmail.com';

  Future<void> _openOnlinePolicy(BuildContext context, WidgetRef ref) async {
    final launched = await ref
        .read(externalLinkServiceProvider)
        .openUrl(privacyPolicyUrl);
    if (!launched && context.mounted) {
      await _copyUrl(
        context,
        message:
            'No se pudo abrir el navegador. Enlace copiado al portapapeles.',
      );
    }
  }

  Future<void> _copyUrl(
    BuildContext context, {
    String message = 'Enlace copiado al portapapeles',
  }) async {
    await Clipboard.setData(const ClipboardData(text: privacyPolicyUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1800),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      child: Scaffold(
        appBar: AppBar(title: const Text('Política de privacidad')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '100 % Offline • Sin anuncios • Sin rastreo',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Tu privacidad es total',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Catculadora es una aplicación gratuita y de funcionamiento completamente sin conexión a internet. No recopilamos, almacenamos en servidores externos ni compartimos ningún dato personal o de uso.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Tarjeta con enlace público visible, clickable y copiable
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.public_rounded,
                                  size: 19,
                                  color: colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Versión pública en línea',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            key: const ValueKey('privacy_policy_url_link'),
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => _openOnlinePolicy(context, ref),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 6,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      privacyPolicyUrl,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: colorScheme.primary,
                                            fontWeight: FontWeight.w700,
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor:
                                                colorScheme.primary,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.open_in_new_rounded,
                                    size: 18,
                                    color: colorScheme.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              FilledButton.tonalIcon(
                                key: const ValueKey('open_privacy_url_button'),
                                onPressed: () =>
                                    _openOnlinePolicy(context, ref),
                                icon: const Icon(
                                  Icons.open_in_browser_rounded,
                                  size: 18,
                                ),
                                label: const Text('Abrir en navegador'),
                              ),
                              OutlinedButton.icon(
                                key: const ValueKey('copy_privacy_url_button'),
                                onPressed: () => _copyUrl(context),
                                icon: const Icon(Icons.copy_rounded, size: 17),
                                label: const Text('Copiar enlace'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _PolicySectionCard(
                    icon: Icons.block_rounded,
                    title: '1. Datos que recopilamos',
                    body:
                        'Ninguno. Catculadora no solicita registro, no utiliza cuentas de usuario, no integra SDKs de analítica ni publicidad y no declara permiso de acceso a internet.',
                  ),
                  const SizedBox(height: 10),
                  const _PolicySectionCard(
                    icon: Icons.smartphone_rounded,
                    title: '2. Almacenamiento local en tu dispositivo',
                    body:
                        'Tus preferencias (tema, color de gato, formato numérico, sonidos, vibración, unidad angular y mantener pantalla encendida) y tu historial de cálculos se guardan únicamente en el almacenamiento privado de tu dispositivo. Nunca salen de tu teléfono y puedes borrarlos en cualquier momento.',
                  ),
                  const SizedBox(height: 10),
                  const _PolicySectionCard(
                    icon: Icons.verified_user_outlined,
                    title: '3. Permisos del dispositivo',
                    body:
                        'Catculadora no solicita permisos sensibles (cámara, ubicación, contactos, micrófono, archivos externos ni internet). Solo usa capacidades locales estándar como vibración háptica, audio local incluido en la app, portapapeles al copiar un resultado y mantener la pantalla activa si activas esa opción.',
                  ),
                  const SizedBox(height: 10),
                  const _PolicySectionCard(
                    icon: Icons.campaign_outlined,
                    title: '4. Servicios de terceros y anuncios',
                    body:
                        'Catculadora no muestra anuncios, no incluye compras dentro de la aplicación y no envía información a servicios de terceros.',
                  ),
                  const SizedBox(height: 10),
                  const _PolicySectionCard(
                    icon: Icons.family_restroom_rounded,
                    title: '5. Privacidad infantil',
                    body:
                        'Al no recopilar ningún dato personal ni conectarse a internet, Catculadora es segura para personas de todas las edades.',
                  ),
                  const SizedBox(height: 10),
                  const _PolicySectionCard(
                    icon: Icons.mail_outline_rounded,
                    title: '6. Contacto',
                    body:
                        'Si tienes preguntas sobre esta Política de Privacidad o sobre Catculadora, puedes escribir a $contactEmail.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PolicySectionCard extends StatelessWidget {
  const _PolicySectionCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(body, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
