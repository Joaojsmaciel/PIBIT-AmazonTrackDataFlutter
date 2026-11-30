// Verificação do backfill no Firestore Emulator (executar via
// firebase emulators:exec com FIRESTORE_EMULATOR_HOST definido).
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import assert from 'node:assert/strict';
import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

const dir = dirname(fileURLToPath(import.meta.url));
initializeApp({ projectId: 'demo-atd' });
const db = getFirestore();
const R = '_root/amazontrackdata';

await db.doc(`${R}/users/u1`).set({ uid: 'u1', cpf: '52998224725' });
await db.doc(`${R}/users/u2`).set({ uid: 'u2', cpf: '111.444.777-35' });
await db.doc(`${R}/users/u3`).set({ uid: 'u3', cpf: '11144477735' });
await db.doc(`${R}/users/u4`).set({ uid: 'u4', cpf: '' });

const rodar = (...extra) => execFileSync(process.execPath,
  [join(dir, 'backfill_cpf_index.mjs'), '--project', 'demo-atd', ...extra],
  { encoding: 'utf8', env: process.env });

const simulacao = rodar();
console.log(simulacao);
assert.equal((await db.collection(`${R}/cpfs`).get()).size, 0, 'simulação não grava');

const aplicado = rodar('--aplicar');
console.log(aplicado);
const indice = await db.collection(`${R}/cpfs`).get();
assert.deepEqual(indice.docs.map((d) => [d.id, d.get('uid')]), [['52998224725', 'u1']]);
assert.match(aplicado, /compartilhados por mais de um perfil \(1\)/);
assert.doesNotMatch(aplicado, /11144477735|52998224725/, 'saída não expõe CPF completo');

const repetido = rodar('--aplicar');
assert.match(repetido, /criados: 0; já indexados: 1/);
console.log('OK: backfill verificado no emulador');
