/// Stock photo URLs per breed for pets when no custom photo is uploaded.
///
/// Replace URLs here if you have specific assets. Matching is fuzzy on the
/// breed string (case/spacing/typos like "German Sheperd").
library;

/// Default when breed does not match any known entry.
const String kDefaultBreedStockImage =
    'https://images.pexels.com/photos/1108099/pexels-photo-1108099.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=600';

const String _germanShepherdImage =
    'https://images.pexels.com/photos/333083/pexels-photo-333083.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=600';

const String _labradorImage =
    'https://images.pexels.com/photos/33749205/pexels-photo-33749205.jpeg';

/// Black-and-tan Rottweiler (replaces older Pexels asset that could show the wrong dog).
const String _rottweilerImage =
    'https://images.pexels.com/photos/6722987/pexels-photo-6722987.jpeg';

const String _pomeranianImage =
    'https://images.pexels.com/photos/3687770/pexels-photo-3687770.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=600';

/// Optional: common in demos / APIs.
const String _goldenRetrieverImage =
    'https://images.pexels.com/photos/1485637/pexels-photo-1485637.jpeg?auto=compress&cs=tinysrgb&dpr=1&w=600';

String _normalizeBreed(String breed) {
  return breed
      .toLowerCase()
      .replaceAll(RegExp(r'[_\-]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// Breed text without spaces so `rott weiler` / `rott-weiler` still matches.
String _compactBreedLetters(String normalized) {
  return normalized.replaceAll(RegExp(r'\s'), '');
}

/// Returns a stock image URL when [breed] matches a known breed; otherwise `null`.
String? stockImageUrlForBreed(String? breed) {
  if (breed == null || breed.trim().isEmpty) return null;
  final n = _normalizeBreed(breed);
  final compact = _compactBreedLetters(n);

  // German Shepherd (common API misspellings)
  if (n.contains('german')) {
    if (n.contains('shepherd') ||
        n.contains('shepard') ||
        n.contains('sheperd') ||
        n.contains('shephered')) {
      return _germanShepherdImage;
    }
  }

  if (n.contains('labrador')) return _labradorImage;
  if (compact.contains('rottweiler') ||
      compact.contains('rotweiler') ||
      compact.contains('rottwieler') ||
      n.contains('rottie')) {
    return _rottweilerImage;
  }
  if (n.contains('pomeranian')) return _pomeranianImage;
  if (n.contains('golden') && n.contains('retriever')) {
    return _goldenRetrieverImage;
  }

  return null;
}

/// URL to store on the dog document or show in the UI.
String resolveDogImageUrl({
  required String? breed,
  String? storedImageUrl,
}) {
  final fromBreed = stockImageUrlForBreed(breed);
  if (fromBreed != null) return fromBreed;

  final stored = storedImageUrl?.trim();
  if (stored != null && stored.isNotEmpty) return stored;

  return kDefaultBreedStockImage;
}
