import urllib.request
import ssl

ssl._create_default_https_context = ssl._create_unverified_context

assets = {
    'mana_crystal.png': 'https://hearthstone.wiki.gg/images/thumb/5/53/Mana_Crystal.png/120px-Mana_Crystal.png',
    'card_back.png': 'https://hearthstone.wiki.gg/images/thumb/1/10/Card_back-Classic.png/200px-Card_back-Classic.png',
    'end_turn.png': 'https://hearthstone.wiki.gg/images/thumb/d/d4/End_Turn_Button.png/300px-End_Turn_Button.png'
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
