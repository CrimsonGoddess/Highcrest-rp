const http = require('http');
const https = require('https');

function uploadToDiscord(webhookUrl, base64Data, filename) {
    return new Promise((resolve, reject) => {
        try {
            const b64Data = base64Data.replace(/^data:image\/\w+;base64,/, "");
            const buffer = Buffer.from(b64Data, 'base64');
            const boundary = "--------------------------" + Math.random().toString(16).substring(2);
            
            const body = Buffer.concat([
                Buffer.from(`--${boundary}\r\n`),
                Buffer.from(`Content-Disposition: form-data; name="file"; filename="${filename}"\r\n`),
                Buffer.from(`Content-Type: image/jpeg\r\n\r\n`),
                buffer,
                Buffer.from(`\r\n--${boundary}--\r\n`)
            ]);
            
            let finalUrl = webhookUrl;
            if (!finalUrl.includes('?wait=true')) {
                finalUrl += '?wait=true';
            }
            
            const urlObj = new URL(finalUrl);
            const options = {
                method: 'POST',
                headers: {
                    'Content-Type': `multipart/form-data; boundary=${boundary}`,
                    'Content-Length': body.length.toString(),
                    'User-Agent': 'FiveM Server'
                }
            };
            
            const req = https.request(urlObj, options, (res) => {
                let chunks = [];
                res.on('data', (d) => chunks.push(d));
                res.on('end', () => {
                    const resBody = Buffer.concat(chunks).toString('utf8');
                    try {
                        const json = JSON.parse(resBody);
                        if (json && json.attachments && json.attachments.length > 0) {
                            resolve(json.attachments[0].url);
                        } else {
                            reject(new Error("No attachments found in discord response: " + resBody));
                        }
                    } catch(e) {
                        reject(new Error("Failed to parse discord response: " + resBody));
                    }
                });
            });
            
            req.on('error', (e) => reject(e));
            req.write(body);
            req.end();
        } catch(e) {
            reject(e);
        }
    });
}

function uploadToFivemanage(token, base64Data, filename) {
    return new Promise((resolve, reject) => {
        try {
            const payload = JSON.stringify({
                base64: base64Data,
                filename: filename || 'screenshot.jpg'
            });
            
            const options = {
                method: 'POST',
                headers: {
                    'Authorization': token,
                    'Content-Type': 'application/json',
                    'Content-Length': Buffer.byteLength(payload)
                }
            };
            
            const req = https.request(new URL('https://api.fivemanage.com/api/v3/file/base64'), options, (res) => {
                let chunks = [];
                res.on('data', (d) => chunks.push(d));
                res.on('end', () => {
                    const resBody = Buffer.concat(chunks).toString('utf8');
                    try {
                        const json = JSON.parse(resBody);
                        if (json && json.data && json.data.url) {
                            resolve(json.data.url);
                        } else {
                            reject(new Error("No url found in fivemanage response: " + resBody));
                        }
                    } catch(e) {
                        reject(new Error("Failed to parse fivemanage response: " + resBody));
                    }
                });
            });
            
            req.on('error', (e) => reject(e));
            req.write(payload);
            req.end();
        } catch(e) {
            reject(e);
        }
    });
}

const chunks = {};
const WINDOW_SIZE = 4;

const MAX_CHUNKS = 2000; // 2000 * 20KB = 40MB, well past any real screenshot

onNet('aty_lib:forwardScreenshotChunkSync', async (id, chunkIndex, totalChunks, chunk, config) => {
    const src = global.source;

    // Everything here is client-supplied: totalChunks used to size an array directly, so
    // a crafted value was enough to make the server allocate until it fell over.
    if (typeof id !== 'string' || id.length > 32) return;
    if (!Number.isInteger(totalChunks) || totalChunks < 1 || totalChunks > MAX_CHUNKS) return;
    if (!Number.isInteger(chunkIndex) || chunkIndex < 0 || chunkIndex >= totalChunks) return;
    if (typeof chunk !== 'string') return;

    if (!chunks[src]) chunks[src] = {};
    if (!chunks[src][id]) chunks[src][id] = new Array(totalChunks);
    
    chunks[src][id][chunkIndex] = chunk;
    
    if ((chunkIndex + 1) % WINDOW_SIZE === 0 && chunkIndex < totalChunks - 1) {
        emitNet('aty_lib:screenshotChunkAck', src, id);
    }
    
    let complete = true;
    for (let i = 0; i < totalChunks; i++) {
        if (!chunks[src][id][i]) {
            complete = false;
            break;
        }
    }
    
    if (complete) {
        const base64Data = chunks[src][id].join('');
        delete chunks[src][id];
        
        if (!config || !base64Data) return;
        
        try {
            const uniqueFilename = 'screenshot_' + Date.now() + '_' + Math.random().toString(36).substring(2, 8) + '.jpg';
            if (config.method === 'fivemanage') {
                const url = await uploadToFivemanage(config.token, base64Data, uniqueFilename);
                emitNet('aty_lib:screenshotResult', src, url);
            } else if (config.method === 'discord') {
                const url = await uploadToDiscord(config.webhook, base64Data, uniqueFilename);
                emitNet('aty_lib:screenshotResult', src, url);
            }
        } catch (err) {
            console.error("^1[aty_lib] Screenshot upload failed: ", err.message, "^0");
            emitNet('aty_lib:screenshotResult', src, null);
        }
    }
});

on('playerDropped', () => {
    const src = global.source;
    if (chunks[src]) delete chunks[src];
});
