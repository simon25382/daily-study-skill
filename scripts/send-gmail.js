// send-gmail.js — Send email via Gmail API using saved OAuth credentials
// Usage: node send-gmail.js <to> <subject> <htmlBody>

const https = require('https');
const fs = require('fs');
const path = require('path');

const CREDS_DIR = path.join(process.env.USERPROFILE, '.gmail-mcp');
const OAUTH_PATH = path.join(CREDS_DIR, 'gcp-oauth.keys.json');
const TOKEN_PATH = path.join(CREDS_DIR, 'token.json');

function readJSON(p) { return JSON.parse(fs.readFileSync(p, 'utf8')); }
function writeJSON(p, d) { fs.writeFileSync(p, JSON.stringify(d, null, 2)); }

function httpsRequest(options, postData) {
  return new Promise((resolve, reject) => {
    const req = https.request(options, res => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => resolve({ status: res.statusCode, body: data }));
    });
    req.on('error', reject);
    if (postData) req.write(postData);
    req.end();
  });
}

async function refreshToken(oauth, token) {
  const postData = new URLSearchParams({
    client_id: oauth.client_id,
    client_secret: oauth.client_secret,
    refresh_token: token.refresh_token,
    grant_type: 'refresh_token'
  }).toString();

  const res = await httpsRequest({
    hostname: 'oauth2.googleapis.com', path: '/token', method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'Content-Length': Buffer.byteLength(postData) }
  }, postData);

  const newToken = JSON.parse(res.body);
  if (newToken.error) throw new Error(`Token refresh failed: ${newToken.error} - ${newToken.error_description}`);

  token.access_token = newToken.access_token;
  token.expiry_date = Date.now() + (newToken.expires_in * 1000);
  writeJSON(TOKEN_PATH, token);
  return token;
}

function buildRawEmail(to, subject, htmlBody) {
  const boundary = '===boundary_' + Date.now() + '===';
  const lines = [
    `To: ${to}`,
    `Subject: =?UTF-8?B?${Buffer.from(subject).toString('base64')}?=`,
    'MIME-Version: 1.0',
    `Content-Type: multipart/alternative; boundary="${boundary}"`,
    '',
    `--${boundary}`,
    'Content-Type: text/plain; charset=UTF-8',
    '',
    'Please view this email in an HTML-capable client.',
    '',
    `--${boundary}`,
    'Content-Type: text/html; charset=UTF-8',
    'Content-Transfer-Encoding: base64',
    '',
    Buffer.from(htmlBody, 'utf8').toString('base64').match(/.{1,76}/g).join('\n'),
    '',
    `--${boundary}--`
  ];
  return Buffer.from(lines.join('\r\n')).toString('base64url');
}

async function sendEmail(to, subject, htmlBody) {
  const oauth = readJSON(OAUTH_PATH).installed;
  let token = readJSON(TOKEN_PATH);

  // Refresh if expired
  if (!token.access_token || Date.now() >= (token.expiry_date || 0)) {
    console.log('Refreshing token...');
    token = await refreshToken(oauth, token);
  }

  const raw = buildRawEmail(to, subject, htmlBody);
  const postData = JSON.stringify({ raw });

  const res = await httpsRequest({
    hostname: 'gmail.googleapis.com',
    path: '/gmail/v1/users/me/messages/send',
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${token.access_token}`,
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(postData)
    }
  }, postData);

  if (res.status === 401) {
    console.log('Token expired, refreshing...');
    token = await refreshToken(oauth, token);
    const retryRes = await httpsRequest({
      hostname: 'gmail.googleapis.com',
      path: '/gmail/v1/users/me/messages/send',
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${token.access_token}`,
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(postData)
      }
    }, postData);
    return JSON.parse(retryRes.body);
  }

  return JSON.parse(res.body);
}

// Main: read args or stdin
async function main() {
  const to = process.argv[2];
  const subject = process.argv[3];
  let htmlBody = process.argv[4];

  // If htmlBody is a file path, read it
  if (htmlBody && fs.existsSync(htmlBody)) {
    htmlBody = fs.readFileSync(htmlBody, 'utf8');
  }

  if (!to || !subject || !htmlBody) {
    console.error('Usage: node send-gmail.js <to> <subject> <htmlBodyOrFilePath>');
    process.exit(1);
  }

  const result = await sendEmail(to, subject, htmlBody);
  if (result.error) {
    console.error('Send failed:', JSON.stringify(result.error, null, 2));
    process.exit(1);
  }
  console.log('Email sent! Message ID:', result.id);
  console.log('Thread ID:', result.threadId);
}

main().catch(err => { console.error(err); process.exit(1); });
