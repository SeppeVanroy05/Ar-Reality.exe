import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';

const auth = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1';
const root = 'projects/demo-reality-exe/databases/(default)/documents';
const firestore = `http://127.0.0.1:8080/v1/${root}`;
const password = 'local-test-password';

async function request(url, {method = 'GET', token, body} = {}) {
  const headers = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  if (body) headers['Content-Type'] = 'application/json';
  const response = await fetch(url, {
    method, headers, body: body && JSON.stringify(body),
  });
  return {status: response.status, data: await response.json()};
}

async function account() {
  const email = `agent-${randomUUID()}@example.test`;
  const credentials = { email, password, returnSecureToken: true };
  const signup = await request(`${auth}/accounts:signUp?key=demo`, {
    method: 'POST', body: credentials,
  });
  assert.equal(signup.status, 200);
  const login = await request(`${auth}/accounts:signInWithPassword?key=demo`, {
    method: 'POST', body: credentials,
  });
  assert.equal(login.status, 200);
  assert.equal(login.data.localId, signup.data.localId);
  return {token: login.data.idToken, uid: login.data.localId};
}

function saveRepair(uid, token, glitchId, durationSeconds) {
  return request(`${firestore}:commit`, {
    method: 'POST', token, body: {
      writes: [{
        update: {
          name: `${root}/users/${uid}/repairs/${glitchId}`,
          fields: {durationSeconds: {integerValue: String(durationSeconds)}},
        },
        updateTransforms: [{fieldPath: 'repairedAt', setToServerValue: 'REQUEST_TIME'}],
        currentDocument: {exists: false},
      }],
    },
  });
}

const owner = await account();
const other = await account();
const profilePath = `${firestore}/users/${owner.uid}`;
const repairPath = `${profilePath}/repairs/glitch_001`;

assert.equal((await request(profilePath, {
  method: 'PATCH', token: owner.token, body: {fields: {agentName: {stringValue: 'Agent Test'}}},
})).status, 200);
assert.equal((await request(profilePath, {token: other.token})).status, 403);
assert.equal((await request(profilePath)).status, 403);
assert.equal((await saveRepair(owner.uid, other.token, 'glitch_001', 12)).status, 403);
assert.equal((await saveRepair(owner.uid, owner.token, 'unknown', 12)).status, 403);
assert.equal((await saveRepair(owner.uid, owner.token, 'glitch_001', -1)).status, 403);
assert.equal((await saveRepair(owner.uid, owner.token, 'glitch_001', 12)).status, 200);

const replay = await saveRepair(owner.uid, owner.token, 'glitch_001', 7);
assert.equal(replay.status, 409);
assert.equal(replay.data.error.status, 'ALREADY_EXISTS');
const repair = await request(repairPath, {token: owner.token});
assert.equal(repair.status, 200);
assert.equal(repair.data.fields.durationSeconds.integerValue, '12');
assert.ok(repair.data.fields.repairedAt.timestampValue);
assert.equal((await request(repairPath, {token: other.token})).status, 403);
assert.equal((await request(repairPath, {method: 'DELETE', token: other.token})).status, 403);
assert.equal((await request(repairPath, {method: 'DELETE', token: owner.token})).status, 200);
assert.equal((await request(repairPath, {token: owner.token})).status, 404);
assert.equal((await request(profilePath, {token: owner.token})).data.fields.agentName.stringValue, 'Agent Test');
console.log('Registratie, aanmelden, Firestore-regels, AR-opslag, opnieuw spelen en wissen geslaagd.');
