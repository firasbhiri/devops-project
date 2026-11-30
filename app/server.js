'use strict';
const http = require('http');

function createServer() {
  return http.createServer((req, res) => {
    const send = (code, body) => {
      res.writeHead(code, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify(body));
    };

    if (req.url === '/health') {
      // BREAK_HEALTH=true permet de simuler un smoke test en échec (démo Failed)
      if (process.env.BREAK_HEALTH === 'true') return send(500, { status: 'down' });
      return send(200, { status: 'ok' });
    }
    if (req.url === '/version') {
      return send(200, { version: process.env.APP_VERSION || 'dev', node: process.version });
    }
    if (req.url === '/') {
      return send(200, { message: 'Hello DevOps - ISG Sousse' });
    }
    return send(404, { error: 'not found' });
  });
}

if (require.main === module) {
  const port = process.env.PORT || 3000;
  createServer().listen(port, '0.0.0.0', () => console.log(`Server listening on ${port}`));
}

module.exports = { createServer };
