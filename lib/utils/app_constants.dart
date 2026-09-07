/// Constants for the app, including the Caesar cipher key used to
/// encrypt/decrypt sensitive text fields in the database.
class AppConstants {
  AppConstants._();

  /// Keyword used by [Caesar] to encrypt the hymn texts in `hira.db`.
  static const String caesarKey = 'zakaranda29';
}
