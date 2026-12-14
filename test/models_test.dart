import 'package:flutter_test/flutter_test.dart';
import 'package:miss_voca/data/models.dart';

void main() {
  test('keepWords: 한글이 낀 글자 사이에만 단어 결합자를 넣고 띄어쓰기는 그대로 둔다', () {
    String show(String s) => s.replaceAll('⁠', '|');
    expect(show(keepWords('부정행위는 cheating이다.')), '부|정|행|위|는 cheating|이|다|.');
    expect(keepWords('only english'), 'only english');
    expect(keepWords('부정 행위').replaceAll('⁠', ''), '부정 행위');
  });
}
