// Preenche o índice de unicidade _root/amazontrackdata/cpfs/{cpf} → {uid}
// para os perfis criados antes da correção do DEF-09.
//
// Uso (PowerShell, nesta pasta):
//   npm install
//   $env:GOOGLE_APPLICATION_CREDENTIALS = "C:\caminho\conta-de-servico.json"
//   node backfill_cpf_index.mjs --project fir-capdex            # simulação
//   node backfill_cpf_index.mjs --project fir-capdex --aplicar  # grava
//
// Contra o emulador: defina FIRESTORE_EMULATOR_HOST=127.0.0.1:8080.
// CPFs já compartilhados por mais de um perfil NÃO são indexados: são
// listados para decisão manual (qual conta mantém o CPF).
import { initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

const args = process.argv.slice(2);
const aplicar = args.includes('--aplicar');
const projectId = args[args.indexOf('--project') + 1];
if (!args.includes('--project') || !projectId) {
  console.error('uso: node backfill_cpf_index.mjs --project <id> [--aplicar]');
  process.exit(2);
}

initializeApp({ projectId });
const db = getFirestore();
const R = '_root/amazontrackdata';

const usuarios = await db.collection(`${R}/users`).get();
const porCpf = new Map();
for (const doc of usuarios.docs) {
  const cpf = String(doc.get('cpf') ?? '').replace(/\D/g, '');
  if (cpf.length !== 11) continue; // perfis sem CPF (login com Google)
  if (!porCpf.has(cpf)) porCpf.set(cpf, []);
  porCpf.get(cpf).push(doc.id);
}

const duplicados = [...porCpf].filter(([, uids]) => uids.length > 1);
const unicos = [...porCpf].filter(([, uids]) => uids.length === 1);

let criados = 0, existentes = 0, conflitos = 0;
for (const [cpf, [uid]] of unicos) {
  const ref = db.doc(`${R}/cpfs/${cpf}`);
  const atual = await ref.get();
  if (atual.exists) {
    if (atual.get('uid') === uid) existentes++;
    else { conflitos++; console.warn(`conflito: cpfs/${mascara(cpf)} aponta para ${atual.get('uid')}, perfil é ${uid}`); }
    continue;
  }
  if (aplicar) await ref.create({ uid });
  criados++;
}

console.log(`${usuarios.size} perfis; ${porCpf.size} CPFs distintos`);
console.log(`${aplicar ? 'criados' : 'a criar'}: ${criados}; já indexados: ${existentes}; conflitos: ${conflitos}`);
if (duplicados.length) {
  console.log(`CPFs compartilhados por mais de um perfil (${duplicados.length}), não indexados:`);
  for (const [cpf, uids] of duplicados) console.log(`  ${mascara(cpf)}: ${uids.join(', ')}`);
}
if (!aplicar) console.log('Simulação: nada foi gravado. Use --aplicar para gravar.');

function mascara(cpf) {
  return `***.${cpf.slice(3, 6)}.${cpf.slice(6, 9)}-**`;
}
