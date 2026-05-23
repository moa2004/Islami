import urllib.request
import subprocess
import re
import os

url = 'https://archive.org/download/QutufMenHadaekAlEman/QutufMenHadaekAlEman.mp3'
file_name = 'qutoof_full.mp3'

if not os.path.exists(file_name):
    print("Downloading mp3...")
    urllib.request.urlretrieve(url, file_name)
    print("Downloaded!")

print("Running silence detect...")
cmd = ['ffmpeg', '-i', file_name, '-af', 'silencedetect=noise=-35dB:d=2', '-f', 'null', '-']
result = subprocess.run(cmd, stderr=subprocess.PIPE, text=True)

silence_ends = [0.0]
for line in result.stderr.split('\n'):
    if 'silence_end' in line:
        match = re.search(r'silence_end:\s+([\d\.]+)', line)
        if match:
            silence_ends.append(float(match.group(1)))

print("Found episodes:", len(silence_ends))
print("First 20 offsets:", silence_ends[:20])

import json
with open('offsets.json', 'w') as f:
    json.dump(silence_ends, f)
