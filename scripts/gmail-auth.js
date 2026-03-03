// gmail-auth.js — One-time OAuth setup for Gmail API
// Usage: node gmail-auth.js
// Requires: ~/.gmail-mcp/gcp-oauth.keys.json (Google OAuth Desktop App credentials)

const http = require('http');
const https = require('https');
const fs = require('fs');
const path = require('path');

const CREDS_DIR = path.join(process.env.USERPROFILE || process.env.HOME, '.gmail-mcp');
const CREDS_PATH = path.join(CREDS_DIR, 'gcp-oauth.keys.json');
const TOKEN_PATH = path.join(CREDS_DIR, 'token.json');
const PORT = 3001;

if (!fs.existsSync(CREDS_PATH)) {
  console.error('ERROR: OAuth credentials not found at:', CREDS_PATH);
  console.error('');
  console.error('Please follow these steps:');
  console.error('1. Go to https://console.cloud.google.com');
  console.error('2. Create a project → Enable Gmail API');
  console.error('3. Create OAuth 2.0 Client ID (Desktop App)');
  console.error('4. Download JSON and save as:', CREDS_PATH);
  process.exit(1);
}

const creds = JSON.parse(fs.readFileSync(CREDS_PATH)).installed;
const { client_id, client_secret } = creds;
const REDIRECT = `http://localhost:${PORT}/oauth2callback`;
const SCOPES = 'https://mail.google.com/';

const authUrl =
  `https://accounts.google.com/o/oauth2/v2/auth` +
  `?client_id=${encodeURIComponent(client_id)}` +
  `&redirect_uri=${encodeURIComponent(REDIRECT)}` +
  `&response_type=code` +
  `&scope=${encodeURIComponent(SCOPES)}` +
  `&access_type=offline` +
  `&prompt=consent`;

console.log('\n=== Gmail OAuth Authorization ===\n');
console.log('Open this URL in your browser:\n');
console.log(authUrl);
console.log('\nWaiting for authorization...');

const server = http.createServer((req, res) => {
  const url = new URL(req.url, `http://localhost:${PORT}`);
  const code = url.searchParams.get('code');

  if (!code) { res.end('No code received.'); return; }

  res.end('<h2>Authorization successful! You can close this tab.</h2>');

  const postData = new URLSearchParams({
    code, client_id, client_secret,
    redirect_uri: REDIRECT,
    grant_type: 'authorization_code'
  }).toString();

  const tokenReq = https.request({
    hostname: 'oauth2.googleapis.com', path: '/token', method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'Content-Length': Buffer.byteLength(postData) }
  }, tokenRes => {
    let data = '';
    tokenRes.on('data', chunk => data += chunk);
    tokenRes.on('end', () => {
      const token = JSON.parse(data);
      if (token.error) {
        console.error('Token error:', token.error, token.error_description);
        server.close(); process.exit(1);
      }
      const saved = {
        type: "authorized_user",
        client_id, client_secret,
        refresh_token: token.refresh_token,
        access_token: token.access_token,
        token_type: token.token_type,
        expiry_date: Date.now() + (token.expires_in * 1000)
      };
      fs.writeFileSync(TOKEN_PATH, JSON.stringify(saved, null, 2));
      fs.writeFileSync(path.join(CREDS_DIR, 'credentials.json'), JSON.stringify(saved, null, 2));
      console.log('\nToken saved successfully!');
      console.log('You can now use the daily-study skill.');
      server.close();
    });
  });
  tokenReq.write(postData);
  tokenReq.end();
});

server.listen(PORT, () => {
  console.log(`Local server ready on port ${PORT}...`);
});
