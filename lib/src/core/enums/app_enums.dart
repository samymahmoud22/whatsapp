enum AuthStatus {
  initial,
  loading,
  codeSent,
  authenticated,
  unauthenticated,
  failure,
}

enum MessageType {
  text,
  image,
  audio,
  video,
  document,
  location,
  contact,
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  seen,
}

enum CallType {
  audio,
  video,
}

enum CallDirection {
  incoming,
  outgoing,
  missed,
}

enum StatusType {
  text,
  image,
  video,
}

enum AppThemeMode {
  system,
  light,
  dark,
}

