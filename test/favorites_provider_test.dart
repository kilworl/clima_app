import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:clima_app/features/favorites/providers/favorites_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> waitForState(
    ProviderContainer container,
    bool Function(Set<String>) predicate,
  ) async {
    final start = DateTime.now();
    while (DateTime.now().difference(start) < const Duration(seconds: 1)) {
      final s = container.read(favoriteEventsProvider);
      if (predicate(s)) return;
      await Future.delayed(const Duration(milliseconds: 20));
    }
  }

  test('Carga inicial: lee favoritos desde SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({
      'favorite_events_ids': ['ev1|2025-01-01T00:00:00.000Z'],
    });

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await waitForState(container, (s) => s.isNotEmpty);
    expect(container.read(favoriteEventsProvider), {
      'ev1|2025-01-01T00:00:00.000Z',
    });
  });

  test('Agregar favorito: actualiza estado y persiste', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container
        .read(favoriteEventsProvider.notifier)
        .toggleFavorite('ev2|2025-01-02T00:00:00.000Z');

    expect(container.read(favoriteEventsProvider), {
      'ev2|2025-01-02T00:00:00.000Z',
    });

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('favorite_events_ids'), [
      'ev2|2025-01-02T00:00:00.000Z',
    ]);
  });

  test('Quitar favorito: actualiza estado y persiste', () async {
    SharedPreferences.setMockInitialValues({
      'favorite_events_ids': ['ev3|2025-01-03T00:00:00.000Z'],
    });

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await waitForState(container, (s) => s.contains('ev3|2025-01-03T00:00:00.000Z'));
    expect(container.read(favoriteEventsProvider), {
      'ev3|2025-01-03T00:00:00.000Z',
    });

    await container
        .read(favoriteEventsProvider.notifier)
        .toggleFavorite('ev3|2025-01-03T00:00:00.000Z');

    expect(container.read(favoriteEventsProvider), <String>{});

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('favorite_events_ids'), <String>[]);
  });

  test('isFavorite refleja correctamente el estado', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(favoriteEventsProvider.notifier);
    await notifier.toggleFavorite('ev4|2025-01-04T00:00:00.000Z');
    expect(notifier.isFavorite('ev4|2025-01-04T00:00:00.000Z'), true);

    await notifier.toggleFavorite('ev4|2025-01-04T00:00:00.000Z');
    expect(notifier.isFavorite('ev4|2025-01-04T00:00:00.000Z'), false);
  });

  test(
    'Notificación de cambios: Riverpod emite actualizaciones a listeners',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final states = <Set<String>>[];
      final sub = container.listen<Set<String>>(
        favoriteEventsProvider,
        (prev, next) => states.add(next),
        fireImmediately: true,
      );

      final notifier = container.read(favoriteEventsProvider.notifier);
      await notifier.toggleFavorite('ev5|2025-01-05T00:00:00.000Z');
      await notifier.toggleFavorite('ev5|2025-01-05T00:00:00.000Z');

      await Future.delayed(const Duration(milliseconds: 10));
      expect(states.isNotEmpty, true);
      expect(states.last, <String>{});

      sub.close();
    },
  );

  test(
    'Persistencia entre sesiones: nuevo contenedor carga los favoritos guardados',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await container
          .read(favoriteEventsProvider.notifier)
          .toggleFavorite('ev6|2025-01-06T00:00:00.000Z');

      final newContainer = ProviderContainer();
      addTearDown(newContainer.dispose);

      await waitForState(newContainer, (s) => s.contains('ev6|2025-01-06T00:00:00.000Z'));
    expect(newContainer.read(favoriteEventsProvider), {
      'ev6|2025-01-06T00:00:00.000Z',
    });
    },
  );
}
