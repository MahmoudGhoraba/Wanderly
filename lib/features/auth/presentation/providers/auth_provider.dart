import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:wanderly/features/auth/data/auth_repository.dart';
import 'package:wanderly/features/profile/data/user_repository.dart';

part 'auth_provider.g.dart';

@Riverpod(keepAlive: true)
AuthRepository authRepository(AuthRepositoryRef ref) => AuthRepository();

@Riverpod(keepAlive: true)
Stream<User?> authState(AuthStateRef ref) =>
    ref.watch(authRepositoryProvider).authStateChanges;

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<void> build() async {}

  Future<void> signInWithEmailAndPassword(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final credential =
          await ref.read(authRepositoryProvider).signInWithEmailAndPassword(
                email: email,
                password: password,
              );
      final user = credential.user;
      if (user != null) {
        await ref.read(userRepositoryProvider).ensureUserExists(user);
      }
    });
  }

  Future<void> createAccount({
    required String email,
    required String password,
    String? displayName,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final credential =
          await ref.read(authRepositoryProvider).createUserWithEmailAndPassword(
                email: email,
                password: password,
                displayName: displayName,
              );
      final user = credential.user;
      if (user != null) {
        await ref.read(userRepositoryProvider).ensureUserExists(user);
      }
    });
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final credential =
          await ref.read(authRepositoryProvider).signInWithGoogle();
      final user = credential?.user;
      if (user != null) {
        await ref.read(userRepositoryProvider).ensureUserExists(user);
      }
    });
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(authRepositoryProvider).signOut();
    });
  }
}
