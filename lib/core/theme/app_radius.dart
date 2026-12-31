/// Centralized border radius tokens for SHAMA edu ERP mobile UI.
class AppRadius {
  const AppRadius._();

  static const double badge = 6;
  static const double chip = 10;
  static const double control = 12;
  static const double card = 16;
  static const double hero = 20;
  static const double sheet = 24;
  static const double pill = 999;
}

/// Alias preserving compatibility with existing `AppRadii` references.
class AppRadii {
  const AppRadii._();

  static const double badge = AppRadius.badge;
  static const double control = AppRadius.control;
  static const double card = AppRadius.card;
  static const double hero = AppRadius.hero;
  static const double sheet = AppRadius.sheet;
  static const double pill = AppRadius.pill;
}
