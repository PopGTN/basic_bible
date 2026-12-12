import 'package:basic_bible/src/features/memory/models/memory_text.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> words(List<MemoryToken> tokens) => [
  for (final token in tokens) token.word,
];

void main() {
  group('tokenizeMemoryLines', () {
    test('keeps punctuation with its word', () {
      final tokens = tokenizeMemoryLines([
        '“Jesus wept.” And, behold—the LORD’s hand.',
      ]);
      expect(words(tokens), [
        'Jesus',
        'wept',
        'And',
        'behold',
        'the',
        'LORD’s',
        'hand',
      ]);
      expect(tokens.first.text, '“Jesus');
      expect(tokens[1].text, 'wept.”');
      expect(tokens[3].text, 'behold—');
      expect(
        joinMemoryTokens(tokens),
        '“Jesus wept.” And, behold— the LORD’s hand.',
      );
    });

    test('drops KJV paragraph marks, stray brackets and lone dashes', () {
      final tokens = tokenizeMemoryLines([
        '¶ In the beginning [was] the Word — and',
      ]);
      expect(words(tokens), [
        'In',
        'the',
        'beginning',
        'was',
        'the',
        'Word',
        'and',
      ]);
      expect(tokens[5].text, 'Word —');
    });

    test('records which verse each word is from, skipping empty verses', () {
      final tokens = tokenizeMemoryLines(['Jesus wept.', '  ', 'Rejoice']);
      expect([for (final t in tokens) t.line], [0, 0, 2]);
    });

    test('splits Chinese per character and attaches its punctuation', () {
      final tokens = tokenizeMemoryLines(['「神爱世人，甚至」']);
      expect(words(tokens), ['神', '爱', '世', '人', '甚', '至']);
      expect(tokens.first.leading, '「');
      expect(tokens[3].trailing, '，');
      expect(tokens.last.trailing, '」');
      expect(joinMemoryTokens(tokens), '「神爱世人，甚至」');
      expect(memoryTextSupportsTyping(tokens), isFalse);
    });

    test('folds case, curly quotes, hyphens and accents', () {
      expect(foldMemoryWord('LORD’s'), "lords");
      expect(foldMemoryWord("Lord's"), "lords");
      expect(foldMemoryWord('Être'), 'etre');
      expect(foldMemoryWord('well-pleased'), 'wellpleased');
      final tokens = tokenizeMemoryLines(['Être béni']);
      expect(tokens.first.firstLetter, 'e');
      expect(memoryTextSupportsTyping(tokens), isTrue);
    });
  });

  group('chunkMemoryTokens', () {
    test('a short verse is one piece', () {
      final tokens = tokenizeMemoryLines(['Jesus wept.']);
      expect(chunkMemoryTokens(tokens), [const MemoryChunk(0, 2)]);
    });

    test('long text breaks after punctuation, never over the limit', () {
      final text = List.generate(40, (i) => i % 7 == 6 ? 'w$i,' : 'w$i');
      final tokens = tokenizeMemoryLines([text.join(' ')]);
      final chunks = chunkMemoryTokens(tokens);
      expect(chunks.first.start, 0);
      expect(chunks.last.end, tokens.length);
      for (var i = 1; i < chunks.length; i++) {
        expect(chunks[i].start, chunks[i - 1].end);
      }
      for (final chunk in chunks.take(chunks.length - 1)) {
        expect(chunk.length, lessThanOrEqualTo(16));
        expect(tokens[chunk.end - 1].trailing, ',');
      }
    });

    test('breaks at verse ends once a piece is long enough', () {
      final tokens = tokenizeMemoryLines([
        'one two three four five six seven eight nine',
        'ten eleven twelve thirteen fourteen',
      ]);
      expect(chunkMemoryTokens(tokens), [
        const MemoryChunk(0, 9),
        const MemoryChunk(9, 14),
      ]);
    });

    test('a tiny tail joins the piece before it', () {
      final tokens = tokenizeMemoryLines([
        List.generate(17, (i) => 'w$i').join(' '),
      ]);
      final chunks = chunkMemoryTokens(tokens);
      expect(chunks, [const MemoryChunk(0, 17)]);
    });
  });
}
