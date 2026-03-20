import urllib.request
import ssl

ssl._create_default_https_context = ssl._create_unverified_context

assets = {
    'jaina.png': 'https://hearthstone.wiki.gg/images/thumb/5/52/Jaina_Proudmoore%2832%29.png/200px-Jaina_Proudmoore%2832%29.png',
    'garrosh.png': 'https://hearthstone.wiki.gg/images/thumb/7/7b/Garrosh_Hellscream%287%29.png/200px-Garrosh_Hellscream%287%29.png',
    'fireblast.png': 'https://hearthstone.wiki.gg/images/thumb/6/6f/Fireblast.png/200px-Fireblast.png',
    'armor_up.png': 'https://hearthstone.wiki.gg/images/thumb/9/90/Armor_Up%21.png/200px-Armor_Up%21.png'
}

req_headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
}

for name, url in assets.items():
    try:
        req = urllib.request.Request(url, headers=req_headers)
        with urllib.request.urlopen(req) as response:
            with open(f"/Users/wzj/demo/assets/{name}", "wb") as f:
                f.write(response.read())
        print(f"Downloaded {name} successfully.")
    except Exception as e:
        print(f"Failed to download {name}: {e}")
