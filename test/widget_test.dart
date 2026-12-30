import 'package:flutter_test/flutter_test.dart';
import 'package:lecture10/models/note.dart';

void main() {
  group('Note 序列化', () {
    test('toMap / fromMap 往返一致', () {
      final note = Note(
        id: 1,
        title: '买书',
        body: '去书店取《Flutter实战》',
        pinned: true,
        color: 'green',
        updatedAt: '2026-11-26T10:00:00',
      );

      final restored = Note.fromMap(note.toMap());

      expect(restored.id, 1);
      expect(restored.title, '买书');
      expect(restored.pinned, isTrue);
      expect(restored.color, 'green');
    });
  });
}
