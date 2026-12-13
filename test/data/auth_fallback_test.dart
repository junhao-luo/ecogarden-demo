import 'package:ecogarden/data/auth_service.dart';
import 'package:ecogarden/data/memory_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ProviderContainer offline() => ProviderContainer(
      overrides: [firebaseAvailableProvider.overrideWithValue(false)]);

  test('without Firebase the repository is in-memory', () {
    final c = offline();
    addTearDown(c.dispose);
    expect(c.read(repositoryProvider), isA<MemoryRepository>());
  });

  test('without Firebase signInDemo returns a local uid', () async {
    final c = offline();
    addTearDown(c.dispose);
    final auth = c.read(authServiceProvider);
    expect(auth.usingFirebase, isFalse);
    expect(await auth.signInDemo(), startsWith('local-'));
    expect(await auth.signInGoogle(), isNull);
  });
}
