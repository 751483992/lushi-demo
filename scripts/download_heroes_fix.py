import urllib.request
import ssl
import os

ssl._create_default_https_context = ssl._create_unverified_context

# Reliable image CDN links for standard Garrosh and Jaina (using Hearthstone API rendering or d0nkey reliable cdn)
assets = {
    'jaina.png': 'https://art.hearthstonejson.com/v1/256x/HERO_08.png', # Jaina Mage Hero
    'garrosh.png': 'https://art.hearthstonejson.com/v1/256x/HERO_01.png' # Garrosh Warrior Hero
}

req_headers = {
    'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko)'
}

for name, url in assets.items():
    try:
        req = urllib.request.Request(url, headers=req_headers)
        with urllib.request.urlopen(req) as response:
            with open(f"/Users/wzj/demo/assets/{name}", "wb") as f:
                f.write(response.read())
        size = os.path.getsize("/Users/wzj/demo/assets/" + name)
        print(f"Downloaded {name} successfully. Size: {size} bytes")
        if size < 1000:
            print(f"WARNING: {name} is suspiciously small ({size} bytes). Might be an error page.")
    except Exception as e:
        print(f"Failed to download {name}: {e}")
