/// Backend error envelope: `{"error":{"code","message"}}` (PRD §8).
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    required this.status,
  });

  final String code;
  final String message;
  final int status;

  bool get isOffline => status == 0;
  bool get isInsufficientBalance => code == 'INSUFFICIENT_BALANCE';

  @override
  String toString() => message;

  static const String internalError = 'INTERNAL_ERROR';
  static const String networkMessage = 'Tidak dapat terhubung ke server.';
  static const String timeoutMessage =
      'Server terlalu lama merespons. Coba lagi.';
  static const String serverMessage = 'Terjadi kesalahan pada server.';
}
