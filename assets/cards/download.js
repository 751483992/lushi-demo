const fs = require('fs');
const https = require('https');
const path = require('path');

const MANIFEST_PATH = path.join(__dirname, 'missing_cards_manifest.json');
const OUTPUT_DIR = __dirname;
const BASE_URL = 'https://art.hearthstonejson.com/v1/render/latest/zhCN/512x';

function loadManifest() {
    return JSON.parse(fs.readFileSync(MANIFEST_PATH, 'utf8')).cards;
}

async function downloadImage(url, dest) {
    return new Promise((resolve, reject) => {
        const file = fs.createWriteStream(dest);
        https.get(url, (response) => {
            if (response.statusCode === 200) {
                response.pipe(file);
                file.on('finish', () => {
                    file.close(resolve);
                });
            } else if (response.statusCode === 301 || response.statusCode === 302) {
                // handle redirect
                downloadImage(response.headers.location, dest).then(resolve).catch(reject);
            } else {
                reject(`Server responded with ${response.statusCode}: ${response.statusMessage} for ${url}`);
            }
        }).on('error', (err) => {
            fs.unlink(dest, () => reject(err.message));
        });
    });
}

async function run() {
    const cardsToFetch = loadManifest();
    console.log(`Starting asset download for ${cardsToFetch.length} cards...`);
    for (const card of cardsToFetch) {
        if (!card.art_id) {
            console.log(`Skipping ${card.name}: no art_id in manifest`);
            continue;
        }
        const imgUrl = `${BASE_URL}/${card.art_id}.png`;
        const destPath = path.join(OUTPUT_DIR, card.filename);
        
        try {
            console.log(`Downloading ${card.name} from ${imgUrl} ...`);
            await downloadImage(imgUrl, destPath);
            console.log(`Saved: ${card.filename}`);
        } catch (e) {
            console.error(`Failed to download ${card.name}:`, e);
        }
    }
    console.log("Finished generating assets.");
}

run();
