sealed class UserEvent {
  const UserEvent();
}

class CheckUserStatus extends UserEvent {
  const CheckUserStatus();
}

class SubmitUsername extends UserEvent {
  final String username;

  const SubmitUsername(this.username);
}