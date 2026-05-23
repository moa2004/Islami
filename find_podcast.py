import urllib.request
import json
try:
    response = urllib.request.urlopen("https://archive.org/metadata/qutoof_gmail")
    data = json.loads(response.read())
    files = [f['name'] for f in data.get('files', []) if 'audio' in f.get('format', '').lower() or f['name'].endswith(('.mp3', '.ogg', '.m4a'))]
    print("qutoof_gmail:", len(files), files[:5])
    
    response = urllib.request.urlopen("https://archive.org/metadata/Qutoof24112015mp3Audio_highestQualityVbrStereoAudio0.mp3")
    data = json.loads(response.read())
    files = [f['name'] for f in data.get('files', []) if f['name'].endswith('.mp3')]
    print("Qutoof24112015mp3Audio:", len(files), files[:5])
except Exception as e:
    print(e)
