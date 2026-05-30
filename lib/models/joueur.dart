class Joueur {
  // ── Attributs privés ─────────────────────────────────────────
  String _pseudo;
  String? _photoPath;
  int _bestScore;

  // ── Constructeur nommé ────────────────────────────────────────
  Joueur({required String pseudo})
      : _pseudo = pseudo,
        _photoPath = null,
        _bestScore = 0;

  // ── Getters ───────────────────────────────────────────────────
  String  get pseudo     => _pseudo;
  String? get photoPath  => _photoPath;
  int     get bestScore  => _bestScore;

  // ── Setters avec validation ───────────────────────────────────
  set pseudo(String value) {
    if (value.trim().isEmpty) return; // ignore si vide
    _pseudo = value.trim();
  }

  set photoPath(String? value) {
    _photoPath = value;
  }

  set bestScore(int value) {
    if (value < 0) return; // ignore score négatif
    if (value > _bestScore) {
      _bestScore = value; // met à jour seulement si meilleur
    }
  }
}