import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:unimi_app/data/unimi_data_source_provider.dart';

part 'auth_controller.g.dart';

enum AuthStatus { loggedIn, loggedOut }

/// Session state. While a login runs the state is loading but keeps its
/// previous value; a failed login becomes an error that still carries
/// [AuthStatus.loggedOut], so views can tell "show the form" from "show
/// what went wrong".
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  Future<AuthStatus> build() async {
    final restored = await ref.read(unimiDataSourceProvider).restoreSession();
    return restored ? AuthStatus.loggedIn : AuthStatus.loggedOut;
  }

  Future<void> login(String username, String password) async {
    state = const AsyncLoading<AuthStatus>().copyWithPrevious(state);
    try {
      await ref.read(unimiDataSourceProvider).login(username, password);
      state = const AsyncData(AuthStatus.loggedIn);
    } catch (error, stackTrace) {
      state = AsyncError<AuthStatus>(
        error,
        stackTrace,
      ).copyWithPrevious(const AsyncData(AuthStatus.loggedOut));
    }
  }

  Future<void> logout() async {
    state = const AsyncLoading<AuthStatus>().copyWithPrevious(state);
    await ref.read(unimiDataSourceProvider).logout();
    state = const AsyncData(AuthStatus.loggedOut);
  }

  /// Called when the server no longer accepts the saved session.
  void sessionExpired() => state = const AsyncData(AuthStatus.loggedOut);
}
