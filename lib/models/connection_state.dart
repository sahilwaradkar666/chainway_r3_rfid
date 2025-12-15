enum ConnectionState {
  disconnected,
  connecting,
  connected,
  disconnecting,
}

extension ConnectionStateExtension on ConnectionState {
  String get name {
    switch (this) {
      case ConnectionState.disconnected:
        return 'disconnected';
      case ConnectionState.connecting:
        return 'connecting';
      case ConnectionState.connected:
        return 'connected';
      case ConnectionState.disconnecting:
        return 'disconnecting';
    }
  }

  static ConnectionState fromString(String state) {
    switch (state.toLowerCase()) {
      case 'connecting':
        return ConnectionState.connecting;
      case 'connected':
        return ConnectionState.connected;
      case 'disconnecting':
        return ConnectionState.disconnecting;
      default:
        return ConnectionState.disconnected;
    }
  }
}