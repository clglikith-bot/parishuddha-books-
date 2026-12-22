enum ReadingMode {
  teluguOnly,
  romanTeluguOnly,
  both;

  String get storageKey {
    switch (this) {
      case ReadingMode.teluguOnly:
        return 'telugu_only';
      case ReadingMode.romanTeluguOnly:
        return 'roman_telugu_only';
      case ReadingMode.both:
        return 'both';
    }
  }

  String get shortLabel {
    switch (this) {
      case ReadingMode.teluguOnly:
        return 'తెలుగు';
      case ReadingMode.romanTeluguOnly:
        return 'Roman Telugu';
      case ReadingMode.both:
        return 'Both';
    }
  }

  String get description {
    switch (this) {
      case ReadingMode.teluguOnly:
        return 'Display verses in Telugu script only';
      case ReadingMode.romanTeluguOnly:
        return 'Display Telugu verses written in English letters';
      case ReadingMode.both:
        return 'Display Telugu script with Roman Telugu directly underneath';
    }
  }

  static ReadingMode fromStorage(String? value) {
    switch (value) {
      case 'telugu_only':
        return ReadingMode.teluguOnly;
      case 'roman_telugu_only':
        return ReadingMode.romanTeluguOnly;
      case 'both':
      default:
        return ReadingMode.both;
    }
  }
}
