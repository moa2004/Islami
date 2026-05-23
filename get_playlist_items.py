import urllib.request, re, json
html = urllib.request.urlopen('https://www.youtube.com/playlist?list=PLS0TUdbi3o_7ugFqy-h31rNFE0_9PKXgl').read().decode('utf-8')
ids = re.findall(r'"videoId":"([a-zA-Z0-9_-]{11})"', html)
unique_ids = list(dict.fromkeys(ids))

dart_code = "  final List<Map<String, String>> _qutoofEpisodes = [\n"
for i, vid in enumerate(unique_ids):
    dart_code += f"    {{'title': 'الحلقة {i+1} - قطوف من حدائق الإيمان', 'url': 'https://www.youtube.com/watch?v={vid}'}},\n"
dart_code += "  ];\n"

with open('yt_dart_100.txt', 'w', encoding='utf-8') as f:
    f.write(dart_code)
print("Done", len(unique_ids))
