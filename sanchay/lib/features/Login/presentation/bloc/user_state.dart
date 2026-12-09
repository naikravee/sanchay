sealed class UserState {
  const UserState();
}

class UserInitial extends UserState {
  const UserInitial();
}

class UserChecking extends UserState {
  const UserChecking();
}

class UserNotFound extends UserState {
  const UserNotFound();
}

class UserReady extends UserState {
  final String username;

  const UserReady(this.username);
}

class UserCreating extends UserState {
  const UserCreating();
}

class UserCreated extends UserState {
  final String username;

  const UserCreated(this.username);
}

class UserError extends UserState {
  final String message;

  const UserError(this.message);
}