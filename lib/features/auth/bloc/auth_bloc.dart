import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/user_model.dart';
import '../../../core/api/api_client.dart';
import '../../../core/local_storage/local_storage.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiClient apiClient;

  AuthBloc({required this.apiClient}) : super(AuthInitial()) {
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);

    // ⚠️ RegisterEvent sirf tab rakho agar tum apna backend banate ho
    // on<RegisterEvent>(_onRegister);
  }

  // 🔹 Login
  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final data = await apiClient.post(
        '/auth/login',
        data: {
          'username': event.username,
          'password': event.password,
        },
      );

      final user = User.fromJson(data);
      await LocalStorage.saveString('token', user.token);

      emit(AuthAuthenticated(user: user));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  // 🔹 (Optional) Register
  // DummyJSON support nahi karta, apne backend ke liye rakh sakte ho

  // 🔹 Logout
  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    await LocalStorage.remove('token');
    emit(AuthInitial());
  }

  // 🔹 Auto-login check
  Future<void> _onCheckAuthStatus(
      CheckAuthStatusEvent event, Emitter<AuthState> emit) async {
    final token = await LocalStorage.getString('token');
    if (token != null) {
      emit(
        AuthAuthenticated(
          user: User(
            id: "local",
            username: "cached_user",
            name: "Cached User",
            email: "",
            token: token,
          ),
        ),
      );
    } else {
      emit(AuthInitial());
    }
  }
}
