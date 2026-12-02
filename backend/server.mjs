import http from 'node:http';
import 'dotenv/config';
import * as projectsApi from './api/projects.mjs';
import * as galleryApi from './api/gallery.mjs';
import * as exploringApi from './api/exploring.mjs';
import * as interestsApi from './api/interests.mjs';
import * as siteApi from './api/site.mjs';
import * as authApi from './api/auth.mjs';

const PORT = process.env.PORT || 3001;

function json(res, data, status = 200) {
  res.writeHead(status, {
    'Content-Type': 'application/json',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  });
  res.end(JSON.stringify(data));
}

function parseBody(req) {
  return new Promise((resolve, reject) => {
    let body = '';
    req.on('data', (chunk) => (body += chunk));
    req.on('end', () => {
      try {
        resolve(body ? JSON.parse(body) : {});
      } catch (err) {
        reject(err);
      }
    });
  });
}

const server = http.createServer(async (req, res) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    });
    return res.end();
  }

  const url = new URL(req.url, `http://${req.headers.host}`);
  const path = url.pathname;

  try {
    // Health check
    if (path === '/api/health') {
      return json(res, { status: 'healthy', time: new Date().toISOString() });
    }

    // Projects endpoints
    if (path === '/api/projects') {
      if (req.method === 'GET') {
        const projects = await projectsApi.getProjects();
        return json(res, projects);
      }
      if (req.method === 'POST') {
        const body = await parseBody(req);
        const result = await projectsApi.upsertProject(body);
        return json(res, result, 201);
      }
    }

    // Gallery endpoints
    if (path === '/api/gallery') {
      if (req.method === 'GET') {
        const frames = await galleryApi.getGalleryFrames();
        return json(res, frames);
      }
      if (req.method === 'POST') {
        const body = await parseBody(req);
        const result = await galleryApi.upsertGalleryFrame(body);
        return json(res, result, 201);
      }
    }

    // Exploring endpoints
    if (path === '/api/exploring') {
      if (req.method === 'GET') {
        const entries = await exploringApi.getExploringEntries();
        return json(res, entries);
      }
      if (req.method === 'POST') {
        const body = await parseBody(req);
        const result = await exploringApi.createExploringEntry(body);
        return json(res, result, 201);
      }
    }

    // Technical Interests endpoints
    if (path === '/api/interests') {
      if (req.method === 'GET') {
        const groups = await interestsApi.getInterests();
        return json(res, groups);
      }
      if (req.method === 'POST') {
        const body = await parseBody(req);
        const result = await interestsApi.upsertInterests(body);
        return json(res, result);
      }
    }

    // Site Profile endpoints
    if (path === '/api/site') {
      if (req.method === 'GET') {
        const site = await siteApi.getSiteSettings();
        return json(res, site);
      }
      if (req.method === 'POST') {
        const body = await parseBody(req);
        const result = await siteApi.updateSiteSettings(body);
        return json(res, result);
      }
    }

    // Auth endpoint
    if (path === '/api/auth/login' && req.method === 'POST') {
      const { email, password } = await parseBody(req);
      const valid = await authApi.verifyAdminCredentials(email, password);
      if (valid) {
        return json(res, { success: true, message: 'Authenticated' });
      } else {
        return json(
          res,
          { success: false, message: 'Invalid credentials' },
          401,
        );
      }
    }

    // 404
    json(res, { error: 'Not found' }, 404);
  } catch (err) {
    console.error('Server error:', err);
    json(res, { error: err.message }, 500);
  }
});

server.listen(PORT, () => {
  console.log(`Backend REST API server running on http://localhost:${PORT}`);
});

export default server;
