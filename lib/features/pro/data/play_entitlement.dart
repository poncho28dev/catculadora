import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

enum PlayDecision { active, revoked, unknown }

/// Verificación opcional. La versión offline no guarda tokens ni abre conexiones.
class PlayEntitlement {
  static const endpoint = String.fromEnvironment('PLAY_VERIFY_URL');
  static const _key = 'pro.activeToken';
  static const _revoked = 'pro.revokedToken';

  Future<String?> current() async =>
      (await SharedPreferences.getInstance()).getString(_key);

  Future<void> remember(String token) async {
    await (await SharedPreferences.getInstance()).setString(_key, token);
  }

  Future<PlayDecision> check(String token) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_revoked) == token) return PlayDecision.revoked;
    final uri = Uri.parse(endpoint);
    if (uri.scheme != 'https' || uri.host.isEmpty) return PlayDecision.unknown;
    final client = HttpClient();
    try {
      final decision = await _query(
        client,
        uri,
        token,
      ).timeout(const Duration(seconds: 8));
      if (decision == PlayDecision.revoked) {
        await prefs.setString(_revoked, token);
      }
      return decision;
    } catch (_) {
      return PlayDecision.unknown;
    } finally {
      client.close(force: true);
    }
  }

  Future<PlayDecision> _query(HttpClient client, Uri uri, String token) async {
    final request = await client.postUrl(uri);
    request.followRedirects = false;
    request.headers.contentType = ContentType.json;
    request.write(jsonEncode({'token': token}));
    final response = await request.close();
    if (response.statusCode != 200) return PlayDecision.unknown;
    return switch (await response.transform(utf8.decoder).join()) {
      'active' => PlayDecision.active,
      'revoked' => PlayDecision.revoked,
      _ => PlayDecision.unknown,
    };
  }
}
