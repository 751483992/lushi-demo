Card art status

Current state:
- Only a small subset of cards has real PNG art in this folder.
- Missing cards now fall back to an in-game generated card face.

Bulk download workflow:
1. Review `missing_cards_manifest.json`.
2. Adjust any `art_id` or proxy entries if you want different artwork.
3. Run `node assets/cards/download.js`.

Notes:
- `source: official` means the manifest points at the original Hearthstone card art.
- `source: proxy` means this demo card is custom and currently maps to the closest official art.
- `Mirror Image` token currently reuses the spell art as a placeholder.
