const https = require('https');
const fs = require('fs');

function download(urlStr, dest) {
    return new Promise((resolve, reject) => {
        const url = new URL(urlStr);
        const options = {
            headers: {
                'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0.0.0 Safari/537.36',
                'Accept': 'image/avif,image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8',
                'Referer': 'https://hearthstone.wiki.gg/'
            }
        };
        const req = https.get(url, options, (res) => {
            if ([301, 302, 303, 307, 308].includes(res.statusCode)) {
                let location = res.headers.location;
                if (location.startsWith('/')) {
                    location = new URL(location, url.origin).href;
                }
                return download(location, dest).then(resolve).catch(reject);
            }
            if (res.statusCode !== 200) {
                reject(new Error(`Failed: ${res.statusCode} ${res.statusMessage}`));
                return;
            }
            const file = fs.createWriteStream(dest);
            res.pipe(file);
            file.on('finish', () => {
                file.close();
                resolve();
            });
        });
        req.on('error', reject);
    });
}

const assets = {
    'mana_crystal.png': 'https://hearthstone.wiki.gg/images/thumb/5/53/Mana_Crystal.png/120px-Mana_Crystal.png',
    'card_back.png': 'https://hearthstone.wiki.gg/images/thumb/1/10/Card_back-Classic.png/200px-Card_back-Classic.png',
    'end_turn.png': 'https://hearthstone.wiki.gg/images/thumb/d/d4/End_Turn_Button.png/300px-End_Turn_Button.png'
};

async function run() {
    for (const [name, url] of Object.entries(assets)) {
        try {
            console.log(`Downloading ${name}...`);
            await download(url, `/Users/wzj/demo/assets/${name}`);
            console.log(`Success: ${name}`);
        } catch (e) {
            console.log(`Error on ${name}: ${e.message}`);
        }
    }
}

run();
