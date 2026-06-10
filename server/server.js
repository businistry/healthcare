#!/usr/bin/env node
/**
 * MyChart Mock — content server + admin portal.
 *
 * Zero-dependency Node server that:
 *   - serves the patient-facing content as JSON   GET  /api/content
 *   - lets the admin portal publish updates       PUT  /api/content   (requires X-Admin-Key)
 *   - serves the admin web portal                 GET  /admin
 *
 * Content is persisted to server/data.json (seeded on first run).
 *
 * Usage:
 *   node server/server.js                # listens on :8080
 *   PORT=3000 ADMIN_KEY=secret node server/server.js
 */

const http = require('http');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const PORT = parseInt(process.env.PORT || '8080', 10);
const ADMIN_KEY = process.env.ADMIN_KEY || 'evergreen-admin';
const DATA_FILE = path.join(__dirname, 'data.json');
const PUBLIC_DIR = path.join(__dirname, 'public');

// ---------------------------------------------------------------------------
// Seed data — mirrors the sample data originally bundled in the iOS app.
// Dates are generated relative to "now" so the demo always looks current.
// ---------------------------------------------------------------------------

function daysFromNow(days, hour = 9, minute = 0) {
  const d = new Date();
  d.setDate(d.getDate() + days);
  d.setHours(hour, minute, 0, 0);
  return d.toISOString();
}

function seedContent() {
  return {
    patient: {
      name: 'Sarah Mitchell',
      preferredName: 'Sarah',
      dateOfBirth: 'March 14, 1986',
      mrn: 'EH-4821937',
      primaryCareProvider: 'Dr. Anita Rao, MD',
      organization: 'Evergreen Health',
    },
    upcomingAppointments: [
      {
        providerName: 'Dr. Anita Rao, MD',
        specialty: 'Family Medicine',
        visitType: 'Annual Physical',
        date: daysFromNow(3, 10, 30),
        location: 'Evergreen Health — Lakeview Clinic',
        address: '2200 Lakeview Ave, Suite 310',
        isVideoVisit: false,
        instructions:
          'Please arrive 15 minutes early and bring your insurance card. Fasting is not required for this visit.',
      },
      {
        providerName: 'Dr. Marcus Webb, DO',
        specialty: 'Dermatology',
        visitType: 'Video Visit — Follow-Up',
        date: daysFromNow(12, 14, 0),
        location: 'Video Visit',
        address: 'Join from the appointment details page',
        isVideoVisit: true,
        instructions:
          'Test your camera and microphone before the visit. You can join up to 15 minutes early.',
      },
      {
        providerName: 'Jamie Ortiz, RDN',
        specialty: 'Nutrition Services',
        visitType: 'Nutrition Consult',
        date: daysFromNow(27, 9, 0),
        location: 'Evergreen Health — Downtown Campus',
        address: '415 5th Ave N, Floor 2',
        isVideoVisit: false,
        instructions: 'Bring a 3-day food log if you have one.',
      },
    ],
    pastAppointments: [
      {
        providerName: 'Dr. Anita Rao, MD',
        specialty: 'Family Medicine',
        visitType: 'Office Visit',
        date: daysFromNow(-45, 11, 15),
        location: 'Evergreen Health — Lakeview Clinic',
        address: '2200 Lakeview Ave, Suite 310',
        isVideoVisit: false,
        instructions: '',
      },
      {
        providerName: 'Quest Lab Services',
        specialty: 'Laboratory',
        visitType: 'Lab Draw',
        date: daysFromNow(-9, 8, 0),
        location: 'Evergreen Health — Lakeview Clinic',
        address: '2200 Lakeview Ave, Suite 100',
        isVideoVisit: false,
        instructions: '',
      },
    ],
    messageThreads: [
      {
        senderName: 'Dr. Anita Rao, MD',
        senderRole: 'Family Medicine',
        subject: 'Your recent lab results',
        date: daysFromNow(-1, 16, 42),
        isUnread: true,
        messages: [
          {
            fromPatient: false,
            text: "Hi Sarah, I reviewed your lab results from last week. Overall things look great. Your cholesterol has improved since last year — keep up whatever you're doing! Your vitamin D is slightly low, so I'd recommend a daily 2000 IU supplement. We can discuss more at your physical next week.",
            date: daysFromNow(-1, 16, 42),
          },
        ],
      },
      {
        senderName: 'Lakeview Clinic Nursing',
        senderRole: 'Care Team',
        subject: 'Appointment reminder & eCheck-In',
        date: daysFromNow(-2, 9, 5),
        isUnread: true,
        messages: [
          {
            fromPatient: false,
            text: 'This is a reminder that you have an Annual Physical with Dr. Rao coming up. eCheck-In is now available — completing it ahead of time will save you about 10 minutes at the front desk.',
            date: daysFromNow(-2, 9, 5),
          },
        ],
      },
      {
        senderName: 'Dr. Marcus Webb, DO',
        senderRole: 'Dermatology',
        subject: 'Re: Question about prescription',
        date: daysFromNow(-6, 13, 20),
        isUnread: false,
        messages: [
          {
            fromPatient: true,
            text: 'Hi Dr. Webb, should I keep using the tretinoin cream every night, or scale back if I get dryness?',
            date: daysFromNow(-7, 19, 2),
          },
          {
            fromPatient: false,
            text: "Good question — if you're seeing dryness or flaking, drop to every other night for two weeks, then try nightly again. A pea-sized amount is plenty. We'll check in at your video visit.",
            date: daysFromNow(-6, 13, 20),
          },
        ],
      },
    ],
    testResults: [
      {
        name: 'Lipid Panel',
        collectedDate: daysFromNow(-9, 8, 12),
        orderedBy: 'Dr. Anita Rao, MD',
        isNew: true,
        providerComment:
          'Nice improvement in your LDL from last year. Keep up the current diet and exercise routine.',
        components: [
          { name: 'Total Cholesterol', value: '182', unit: 'mg/dL', referenceRange: '< 200', isAbnormal: false },
          { name: 'LDL Cholesterol', value: '104', unit: 'mg/dL', referenceRange: '< 130', isAbnormal: false },
          { name: 'HDL Cholesterol', value: '58', unit: 'mg/dL', referenceRange: '> 40', isAbnormal: false },
          { name: 'Triglycerides', value: '98', unit: 'mg/dL', referenceRange: '< 150', isAbnormal: false },
        ],
        history: [
          { date: daysFromNow(-740), value: 221 },
          { date: daysFromNow(-370), value: 204 },
          { date: daysFromNow(-9), value: 182 },
        ],
      },
      {
        name: 'Vitamin D, 25-Hydroxy',
        collectedDate: daysFromNow(-9, 8, 12),
        orderedBy: 'Dr. Anita Rao, MD',
        isNew: true,
        providerComment:
          "Slightly low — recommend a daily 2000 IU vitamin D3 supplement. We'll recheck in 3 months.",
        components: [
          { name: 'Vitamin D, 25-OH', value: '24', unit: 'ng/mL', referenceRange: '30 – 100', isAbnormal: true },
        ],
        history: [
          { date: daysFromNow(-370), value: 28 },
          { date: daysFromNow(-9), value: 24 },
        ],
      },
      {
        name: 'Complete Blood Count (CBC)',
        collectedDate: daysFromNow(-9, 8, 12),
        orderedBy: 'Dr. Anita Rao, MD',
        isNew: false,
        providerComment: null,
        components: [
          { name: 'WBC', value: '6.2', unit: 'K/uL', referenceRange: '4.0 – 11.0', isAbnormal: false },
          { name: 'Hemoglobin', value: '13.8', unit: 'g/dL', referenceRange: '12.0 – 16.0', isAbnormal: false },
          { name: 'Hematocrit', value: '41.2', unit: '%', referenceRange: '36 – 48', isAbnormal: false },
          { name: 'Platelets', value: '245', unit: 'K/uL', referenceRange: '150 – 400', isAbnormal: false },
        ],
        history: [],
      },
    ],
    medications: [
      {
        name: 'Tretinoin 0.025% Cream',
        dosage: 'Apply nightly',
        instructions: 'Apply a pea-sized amount to affected areas at bedtime.',
        prescriber: 'Dr. Marcus Webb, DO',
        refillsRemaining: 2,
        lastFilled: daysFromNow(-21),
        pharmacy: 'Evergreen Pharmacy — Lakeview',
      },
      {
        name: 'Loratadine 10 mg Tablet',
        dosage: '1 tablet daily',
        instructions: 'Take 1 tablet by mouth daily as needed for allergies.',
        prescriber: 'Dr. Anita Rao, MD',
        refillsRemaining: 5,
        lastFilled: daysFromNow(-34),
        pharmacy: 'Evergreen Pharmacy — Lakeview',
      },
      {
        name: 'Vitamin D3 2000 IU Capsule',
        dosage: '1 capsule daily',
        instructions: 'Take 1 capsule by mouth daily with food.',
        prescriber: 'Dr. Anita Rao, MD',
        refillsRemaining: 0,
        lastFilled: daysFromNow(-95),
        pharmacy: 'Evergreen Pharmacy — Lakeview',
      },
    ],
    billingAccounts: [
      {
        description: 'Office Visit — Family Medicine',
        serviceDate: daysFromNow(-45),
        provider: 'Dr. Anita Rao, MD',
        totalCharged: 285.0,
        insurancePaid: 240.0,
      },
      {
        description: 'Laboratory Services',
        serviceDate: daysFromNow(-9),
        provider: 'Evergreen Health Lab',
        totalCharged: 162.5,
        insurancePaid: 162.5,
      },
    ],
  };
}

// ---------------------------------------------------------------------------
// Persistence
// ---------------------------------------------------------------------------

const REQUIRED_SECTIONS = [
  'patient',
  'upcomingAppointments',
  'pastAppointments',
  'messageThreads',
  'testResults',
  'medications',
  'billingAccounts',
];

function loadContent() {
  if (!fs.existsSync(DATA_FILE)) {
    const seeded = seedContent();
    fs.writeFileSync(DATA_FILE, JSON.stringify(seeded, null, 2));
    console.log(`Seeded ${DATA_FILE} with demo content.`);
    return seeded;
  }
  return JSON.parse(fs.readFileSync(DATA_FILE, 'utf8'));
}

function validateContent(content) {
  if (typeof content !== 'object' || content === null || Array.isArray(content)) {
    return 'Body must be a JSON object.';
  }
  for (const key of REQUIRED_SECTIONS) {
    if (!(key in content)) return `Missing section: ${key}`;
  }
  for (const key of REQUIRED_SECTIONS.slice(1)) {
    if (!Array.isArray(content[key])) return `Section must be an array: ${key}`;
  }
  return null;
}

let content = loadContent();

function saveContent(next) {
  content = next;
  const tmp = DATA_FILE + '.tmp';
  fs.writeFileSync(tmp, JSON.stringify(next, null, 2));
  fs.renameSync(tmp, DATA_FILE);
}

// ---------------------------------------------------------------------------
// HTTP server
// ---------------------------------------------------------------------------

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
};

function send(res, status, body, headers = {}) {
  res.writeHead(status, {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Content-Type, X-Admin-Key',
    'Access-Control-Allow-Methods': 'GET, PUT, POST, OPTIONS',
    ...headers,
  });
  res.end(body);
}

function sendJSON(res, status, obj) {
  send(res, status, JSON.stringify(obj), { 'Content-Type': MIME['.json'] });
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    let data = '';
    req.on('data', (chunk) => {
      data += chunk;
      if (data.length > 5 * 1024 * 1024) {
        reject(new Error('Body too large'));
        req.destroy();
      }
    });
    req.on('end', () => resolve(data));
    req.on('error', reject);
  });
}

function isAuthorized(req) {
  const key = req.headers['x-admin-key'] || '';
  const expected = Buffer.from(ADMIN_KEY);
  const provided = Buffer.from(String(key));
  return (
    expected.length === provided.length && crypto.timingSafeEqual(expected, provided)
  );
}

function serveStatic(res, relPath) {
  const safePath = path.normalize(relPath).replace(/^(\.\.[/\\])+/, '');
  const filePath = path.join(PUBLIC_DIR, safePath);
  if (!filePath.startsWith(PUBLIC_DIR) || !fs.existsSync(filePath) || !fs.statSync(filePath).isFile()) {
    send(res, 404, 'Not found');
    return;
  }
  const ext = path.extname(filePath);
  send(res, 200, fs.readFileSync(filePath), {
    'Content-Type': MIME[ext] || 'application/octet-stream',
  });
}

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, `http://${req.headers.host || 'localhost'}`);
  const route = `${req.method} ${url.pathname}`;

  try {
    if (req.method === 'OPTIONS') {
      send(res, 204, '');
      return;
    }

    if (route === 'GET /api/content') {
      sendJSON(res, 200, content);
      return;
    }

    if (route === 'PUT /api/content') {
      if (!isAuthorized(req)) {
        sendJSON(res, 401, { error: 'Invalid or missing admin key.' });
        return;
      }
      const body = await readBody(req);
      let next;
      try {
        next = JSON.parse(body);
      } catch {
        sendJSON(res, 400, { error: 'Invalid JSON.' });
        return;
      }
      const problem = validateContent(next);
      if (problem) {
        sendJSON(res, 400, { error: problem });
        return;
      }
      saveContent(next);
      console.log(`[${new Date().toISOString()}] Content updated by admin.`);
      sendJSON(res, 200, { ok: true });
      return;
    }

    if (route === 'POST /api/reset') {
      if (!isAuthorized(req)) {
        sendJSON(res, 401, { error: 'Invalid or missing admin key.' });
        return;
      }
      saveContent(seedContent());
      console.log(`[${new Date().toISOString()}] Content reset to seed data.`);
      sendJSON(res, 200, { ok: true });
      return;
    }

    if (req.method === 'GET') {
      if (url.pathname === '/' || url.pathname === '/admin' || url.pathname === '/admin/') {
        serveStatic(res, 'admin.html');
        return;
      }
      serveStatic(res, url.pathname.slice(1));
      return;
    }

    send(res, 405, 'Method not allowed');
  } catch (err) {
    console.error(err);
    sendJSON(res, 500, { error: 'Internal server error.' });
  }
});

server.listen(PORT, () => {
  console.log(`MyChart Mock content server running:`);
  console.log(`  Admin portal:  http://localhost:${PORT}/admin`);
  console.log(`  Content API:   http://localhost:${PORT}/api/content`);
  console.log(`  Admin key:     ${process.env.ADMIN_KEY ? '(from ADMIN_KEY env)' : `"${ADMIN_KEY}" (default — set ADMIN_KEY to change)`}`);
});
