import json
import math

with open('offsets.json') as f:
    offsets = json.load(f)

valid_offsets = [0.0]
for offset in offsets:
    if offset - valid_offsets[-1] > 180: 
        valid_offsets.append(offset)

dart_code = "  final List<Map<String, dynamic>> _qutoofEpisodes = [\n"
for i, offset in enumerate(valid_offsets):
    sec = int(offset)
    dart_code += f"    {{'title': 'الحلقة {i+1} - قطوف من حدائق الإيمان', 'url': 'https://archive.org/download/QutufMenHadaekAlEman/QutufMenHadaekAlEman.mp3', 'offsetSeconds': {sec}}},\n"
dart_code += "  ];\n"

with open('qutoof_dart.txt', 'w', encoding='utf-8') as f:
    f.write(dart_code)

print(f"Generated {len(valid_offsets)} episodes.")
