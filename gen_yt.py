import json

ids = ['zG5OC8E_gaY', 'BNVJPHXpH2E', 'cHd9XNjzS44', 'slCV--0DE3c', 'IsLuGLD1yUE', 'AjvIuwSf1QE', 'mUrGKTEKBOE', 'ibQbDgvzqac', '5e_jVzB4Oxg', 'CElSb76K-Cs', '1V2lxhAMfI8', 'ozx-xrxjwfM', '8-tT-3_Ao14', 'lhQFQ9MuP8w', 'DtKuARHzwKs', 'RlsVSZwhkYI', 'vBjB-RIXX8Q', 'Hqsv9UKWmIo', 'e1tCInTT6m4', 'CxanA1j6mY8', 'gbVfd4r0H6k', 'Y8lPMgy-T6Q', 'bcwhOikFsJQ', 'USE65WGrWJM', '51y8jsRG0DM', '52PZg6EFVoA', '-vIUVClsHi8', 'Yj57ZTYqQBk', 'fRD97ZHl8pI', 'JwH6iXLwGjE']

dart_code = "  final List<Map<String, String>> _qutoofEpisodes = [\n"
for i, vid in enumerate(ids):
    dart_code += f"    {{'title': 'الحلقة {i+1} - قطوف من حدائق الإيمان', 'url': 'https://www.youtube.com/watch?v={vid}'}},\n"
dart_code += "  ];\n"

with open('yt_dart.txt', 'w', encoding='utf-8') as f:
    f.write(dart_code)
