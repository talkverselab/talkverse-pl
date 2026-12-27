import 'package:flutter_test/flutter_test.dart';
import 'package:polish_universe/services/recorded_audio.dart';

void main() {
  test('녹음은 글자로 찾고, 판(m·f)이 없으면 없는 것으로 본다', () {
    final a = RecordedAudio.instance;
    expect(
        a.apply('{"base":"https://x/art/","items":['
            '{"episode":"l0_d01","turn":1,"voice":"m","key":"audio/pl/l0_d01/01_m.mp4?v=1","ms":900,"text":"Dzień dobry!"},'
            '{"episode":"l0_d01","turn":2,"voice":"f","key":"audio/pl/l0_d01/02_f.mp4?v=1","ms":800,"text":"Nic nie mówiłam."}]}'),
        true);
    expect(a.count, 2);
    expect(a.find('dzień dobry', voice: 'm')?.$1, 'https://x/art/audio/pl/l0_d01/01_m.mp4?v=1');
    expect(a.find('Dzień dobry!', voice: 'f'), isNull);
    expect(a.find('Dzień dobry!', voice: 'f', learner: false)?.$1, endsWith('01_m.mp4?v=1')); // 상대역 줄은 그 글이 있는 판을 쓴다
    expect(a.find('Dzień dobry.')?.$2, 900);
    expect(a.find('Dobry wieczór.'), isNull);
    expect(a.apply('깨진 목록'), false);
    expect(a.count, 2);
  });
}
