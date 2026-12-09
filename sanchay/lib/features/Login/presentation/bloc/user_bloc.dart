import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/create_user_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final CreateUserUseCase createUserUseCase;

  UserBloc({
    required this.getCurrentUserUseCase,
    required this.createUserUseCase,
  }) : super(const UserInitial()) {
    on<CheckUserStatus>(_onCheckUserStatus);
    on<SubmitUsername>(_onSubmitUsername);
  }

  Future<void> _onCheckUserStatus(
    CheckUserStatus event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserChecking());

    try {
      final user = await getCurrentUserUseCase();

      if (user == null) {
        emit(const UserNotFound());
      } else {
        emit(UserReady(user.username));
      }
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onSubmitUsername(
    SubmitUsername event,
    Emitter<UserState> emit,
  ) async {
    emit(const UserCreating());

    try {
      await createUserUseCase(event.username);
      emit(UserCreated(event.username.trim()));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }
}