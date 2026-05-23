import urllib.request, re
html = urllib.request.urlopen('https://www.youtube.com/results?search_query=%D9%82%D8%B7%D9%88%D9%81+%D9%85%D9%86+%D8%AD%D8%AF%D8%A7%D8%A6%D9%82+%D8%A7%D9%84%D8%A7%D9%8A%D9%85%D8%A7%D9%86+%D8%B4%D8%AD%D8%A7%D8%AA%D8%A9+%D8%A7%D9%84%D8%B9%D8%B1%D8%A7%D8%A8%D9%8A+playlist').read().decode('utf-8')
ids = re.findall(r'"playlistId":"(PL[a-zA-Z0-9_-]+)"', html)
unique_ids = list(dict.fromkeys(ids))
print(unique_ids)
