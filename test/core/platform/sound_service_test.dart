import 'package:audioplayers/audioplayers.dart';
import 'package:catculador/core/platform/sound_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _Pool extends Fake implements AudioPool {
  int starts = 0;
  int stops = 0;
  bool disposed = false;

  @override
  PlayerMode get playerMode => PlayerMode.lowLatency;

  @override
  Future<StopFunction> start({double volume = 1}) async {
    starts++;
    return () async {
      stops++;
    };
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

void main() {
  testWidgets('recupera una carga fallida compartida y recicla cada clic', (
    tester,
  ) async {
    final pool = _Pool();
    var loads = 0;
    final service = OfflineSoundService(
      createPool: (_) async {
        if (++loads == 1) throw StateError('fallo simulado');
        return pool;
      },
    );
    await service.play(CatSoundEffect.keyTap, enabled: false);
    expect(loads, 0);
    await Future.wait(
      List.generate(
        6,
        (_) => service.play(CatSoundEffect.keyTap, enabled: true),
      ),
    );
    expect(loads, 2);
    expect(pool.starts, 6);
    expect(pool.stops, 0);
    await tester.pump(const Duration(milliseconds: 120));
    expect(pool.stops, 6);
    await service.dispose();
    expect(pool.disposed, isTrue);
    await service.play(CatSoundEffect.keyTap, enabled: true);
    expect(pool.starts, 6);
  });
  test('limita los reintentos si no hay audio disponible', () async {
    var loads = 0;
    final service = OfflineSoundService(
      createPool: (_) async {
        loads++;
        throw StateError('sin audio');
      },
    );
    await service.play(CatSoundEffect.keyTap, enabled: true);
    expect(loads, 2);
    await service.dispose();
  });
}
