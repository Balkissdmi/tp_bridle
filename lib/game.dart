import 'dart:collection';
import 'dart:math';

const int wordLength = 5;
const defaultNumGuesses = 5;

enum HitType { none, hit, partial, miss, removed }

typedef Letter = ({String char, HitType type});

class Game {
  Game({this.numAllowedGuesses = defaultNumGuesses, this.seed}) {
    _wordToGuess = seed == null ? Word.random() : Word.fromSeed(seed!);
    _guesses = List<Word>.filled(numAllowedGuesses, Word.empty());
  }

  late final int numAllowedGuesses;
  late List<Word> _guesses;
  late Word _wordToGuess;
  int? seed;

  Word get hiddenWord => _wordToGuess;

  int get guessesMade {
    return _guesses.where((w) => w.isNotEmpty).length;
  }

  int get hintLevel {
    final level = guessesMade;
    if (level <= 0) return 0;
    if (level >= wordLength) return wordLength;
    return level;
  }

  String get hint {
    final secret = _wordToGuess.toString();
    final reveal = hintLevel;
    final buffer = StringBuffer();
    for (var i = 0; i < wordLength; i++) {
      if (i > 0) buffer.write(' ');
      buffer.write(i < reveal ? secret[i].toUpperCase() : '_');
    }
    return buffer.toString();
  }

  UnmodifiableListView<Word> get guesses => UnmodifiableListView(_guesses);

  Word get previousGuess {
    final index = _guesses.lastIndexWhere((word) => word.isNotEmpty);
    return index == -1 ? Word.empty() : _guesses[index];
  }

  int get activeIndex {
    return _guesses.indexWhere((word) => word.isEmpty);
  }

  int get guessesRemaining {
    if (activeIndex == -1) return 0;
    return numAllowedGuesses - activeIndex;
  }

  void resetGame() {
    _wordToGuess = seed == null ? Word.random() : Word.fromSeed(seed!);
    _guesses = List.filled(numAllowedGuesses, Word.empty());
  }

  Word guess(String guess) {
    if (didWin || didLose) {
      throw StateError('Game is already finished.');
    }

    if (!isLegalGuess(guess)) {
      throw ArgumentError.value(guess, 'guess', 'Illegal guess');
    }

    final result = matchGuessOnly(guess);
    addGuessToList(result);
    return result;
  }

  bool get didWin {
    if (_guesses.first.isEmpty) return false;

    for (var letter in previousGuess) {
      if (letter.type != HitType.hit) return false;
    }

    return true;
  }

  bool get didLose => guessesRemaining == 0 && !didWin;
  bool isLegalGuess(String guess) {
    return Word.fromString(guess).isLegalGuess;
  }

  Word matchGuessOnly(String guess) {
    // The hidden word will be used by subsequent guesses.
    var hiddenCopy = Word.fromString(_wordToGuess.toString());
    return Word.fromString(guess).evaluateGuess(hiddenCopy);
  }

  void addGuessToList(Word guess) {
    final i = _guesses.indexWhere((word) => word.isEmpty);
    if (i == -1) {
      throw StateError('No guesses remaining.');
    }
    _guesses[i] = guess;
  }
}

class Word with IterableMixin<Letter> {
  Word(this._letters);

  factory Word.empty() {
    return Word(List.filled(wordLength, (char: '', type: HitType.none)));
  }

  factory Word.fromString(String guess) {
    var list = guess.toLowerCase().split('');
    var letters =
        list.map((String char) => (char: char, type: HitType.none)).toList();
    return Word(letters);
  }

  factory Word.random() {
    return Word._randomFrom(Random());
  }

  factory Word.fromSeed(int seed) {
    return Word._randomFrom(Random(seed));
  }

  factory Word._randomFrom(Random rand) {
    const alphabet = 'abcdefghijklmnopqrstuvwxyz';
    final letters = List<Letter>.generate(
      wordLength,
      (_) {
        final c = alphabet[rand.nextInt(alphabet.length)];
        return (char: c, type: HitType.none);
      },
    );
    return Word(letters);
  }

  final List<Letter> _letters;
  @override
  Iterator<Letter> get iterator => _letters.iterator;

  @override
  bool get isEmpty {
    return every((letter) => letter.char.isEmpty);
  }

  @override
  bool get isNotEmpty => !isEmpty;

  Letter operator [](int i) => _letters[i];
  operator []=(int i, Letter value) => _letters[i] = value;

  @override
  String toString() {
    return _letters.map((Letter c) => c.char).join().trim();
  }

  String toStringVerbose() {
    return _letters.map((l) => '${l.char} - ${l.type.name}').join('\n');
  }
}

// Domain specific methods that contain word related logic.
extension WordUtils on Word {
  bool get isLegalGuess {
    final value = toString();
    if (value.length != wordLength) return false;
    return RegExp(r'^[a-z]+$').hasMatch(value);
  }

  Word evaluateGuess(Word other) {
    if (!isLegalGuess) {
      throw ArgumentError.value(toString(), 'guess', 'Illegal guess');
    }

    for (var i = 0; i < length; i++) {
      if (other[i].char == this[i].char) {
        this[i] = (char: this[i].char, type: HitType.hit);
        other[i] = (char: other[i].char, type: HitType.removed);
      }
    }

    for (var i = 0; i < other.length; i++) {
      Letter targetLetter = other[i];
      if (targetLetter.type != HitType.none) continue;

      for (var j = 0; j < length; j++) {
        Letter guessedLetter = this[j];
        if (guessedLetter.type != HitType.none) continue;
        if (guessedLetter.char == targetLetter.char) {
          this[j] = (char: guessedLetter.char, type: HitType.partial);
          other[i] = (char: targetLetter.char, type: HitType.removed);
          break;
        }
      }
    }

    for (var i = 0; i < length; i++) {
      if (this[i].type == HitType.none) {
        this[i] = (char: this[i].char, type: HitType.miss);
      }
    }

    return this;
  }
}
