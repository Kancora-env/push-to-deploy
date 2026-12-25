'use strict';

const http = require('node:http');
const { version } = require('../package.json');

function createServer() {
  return http.createServer((req, res) => {
    const send = (status, body) => {
      res.writeHead(status, {
        'Content-Type': 'application/json',
        'X-Content-Type-Options': 'nosniff',
        'Cache-Control': 'no-store',
      });
      res.end(JSON.stringify(body));
    };

    if (req.method !== 'GET') return send(405, { error: 'method not allowed' });

    switch (req.url) {
      case '/':
        return send(200, { service: 'push-to-deploy-demo', message: 'Shipped by the pipeline' });
      case '/health':
        return send(200, { status: 'ok' });
      case '/version':
        return send(200, {
          version,
          commit: process.env.GIT_SHA || 'dev',
          environment: process.env.APP_ENV || 'local',
        });
      default:
        return send(404, { error: 'not found' });
    }
  });
}

if (require.main === module) {
  const port = Number(process.env.PORT) || 3000;
  createServer().listen(port, () => console.log(`listening on ${port}`));
}

module.exports = { createServer };
