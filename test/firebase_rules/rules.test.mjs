// PROC-02 — tabela de decisão de autorização (EAPT-ATD-001, seção 3.4).
// Contas: A barqueiro proprietário, B passageiro, C terceiro autenticado.
//
// RULES=vigente (padrão): docs/FIRESTORE_RULES.txt e docs/STORAGE_RULES.txt
// RULES=proposta: firestore.rules.proposta e storage.rules.proposta

import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection, doc, getDoc, getDocs, orderBy, query, setDoc, updateDoc, where, writeBatch,
} from 'firebase/firestore';
import { ref, getBytes, uploadBytes } from 'firebase/storage';

const modo = process.env.RULES ?? 'vigente';
const docs = new URL('../../docs/', import.meta.url);
const regras =
  modo === 'proposta'
    ? {
        firestore: readFileSync(new URL('firestore.rules.proposta', import.meta.url), 'utf8'),
        storage: readFileSync(new URL('storage.rules.proposta', import.meta.url), 'utf8'),
      }
    : {
        firestore: readFileSync(new URL('FIRESTORE_RULES.txt', docs), 'utf8'),
        storage: readFileSync(new URL('STORAGE_RULES.txt', docs), 'utf8'),
      };

const R = '_root/amazontrackdata';
const A = 'uid-barqueiro-a';
const B = 'uid-passageiro-b';
const C = 'uid-atacante-c';
const D = 'uid-inativo-d';
const N = 'uid-novo-n';
const CHAT = [A, B].sort().join('_');
const JPEG = new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 0, 0x10]);
const jpeg = { contentType: 'image/jpeg' };

let env;
const fs = (uid) => (uid ? env.authenticatedContext(uid) : env.unauthenticatedContext()).firestore();
const st = (uid) => (uid ? env.authenticatedContext(uid) : env.unauthenticatedContext()).storage();

before(async () => {
  console.log(`Regras avaliadas: ${modo}`);
  env = await initializeTestEnvironment({
    projectId: 'demo-atd',
    firestore: { rules: regras.firestore, host: '127.0.0.1', port: 8080 },
    storage: { rules: regras.storage, host: '127.0.0.1', port: 9199 },
  });
});

after(() => env?.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.clearStorage();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, `${R}/users/${A}`), {
      uid: A, fullName: 'Barqueiro A', cpf: '52998224725', userType: 'barqueiro', isActive: true,
    });
    await setDoc(doc(db, `${R}/users/${B}`), {
      uid: B, fullName: 'Passageiro B', cpf: '11144477735', userType: 'passageiro', isActive: true,
    });
    await setDoc(doc(db, `${R}/users/${D}`), {
      uid: D, fullName: 'Inativo D', cpf: '', userType: 'passageiro', isActive: false,
    });
    await setDoc(doc(db, `${R}/cpfs/52998224725`), { uid: A });
    await setDoc(doc(db, `${R}/cpfs/11144477735`), { uid: B });
    await setDoc(doc(db, `${R}/boats/boat-a`), { id: 'boat-a', ownerId: A, name: 'Comandante Silva', isActive: true });
    await setDoc(doc(db, `${R}/locations/${A}/tracks/1757239200000`), { userId: A, tripId: 't1', timestamp: 1757239200000 });
    // Viagem antiga de A (t0) e viagem ativa (t1), anunciada em livePositions.
    await setDoc(doc(db, `${R}/locations/${A}/tracks/1757000000000`), { userId: A, tripId: 't0', timestamp: 1757000000000 });
    await setDoc(doc(db, `${R}/tripMeta/${A}/trips/t0`), { tripId: 't0', userId: A, departurePoint: 'Manaus' });
    await setDoc(doc(db, `${R}/tripMeta/${A}/trips/t1`), { tripId: 't1', userId: A, departurePoint: 'Manaus' });
    await setDoc(doc(db, `${R}/livePositions/${A}`), {
      userId: A, tripId: 't1', active: true, userType: 'barqueiro', userName: 'Barqueiro A',
    });
    // Passageiro B com posição gravada: não deve ser visível a terceiros.
    await setDoc(doc(db, `${R}/livePositions/${B}`), {
      userId: B, tripId: 'tb', active: true, userType: 'passageiro', userName: 'Passageiro B',
    });
    await setDoc(doc(db, `${R}/tripSummaries/sa`), { userId: A, tripId: 't0', distanceKm: 12 });
    await setDoc(doc(db, `${R}/chats/${CHAT}`), { participants: [A, B], lastTimestamp: 1 });
    await setDoc(doc(db, `${R}/chats/${CHAT}/messages/m1`), { senderId: B, text: 'Que horas sai?' });
    await setDoc(doc(db, `${R}/chats/${CHAT}/messages/m0`), { senderId: A, text: 'Saio às 8h', isRead: false });
    await setDoc(doc(db, `${R}/scheduledTrips/s1`), { ownerId: A, isCancelled: false });
    await uploadBytes(ref(ctx.storage(), 'boat_images/boat-a.jpg'), JPEG, jpeg);
  });
});

// ── Firestore ──────────────────────────────────────────────────────────────
test('CT-SEG-01 terceiro C não lê o perfil (com CPF) de A', () =>
  assertFails(getDoc(doc(fs(C), `${R}/users/${A}`))));

test('CT-SEG-01 A lê o próprio perfil', () =>
  assertSucceeds(getDoc(doc(fs(A), `${R}/users/${A}`))));

test('CT-SEG-02 anônimo não lê perfil', () =>
  assertFails(getDoc(doc(fs(null), `${R}/users/${A}`))));

test('CT-SEG-02 anônimo não grava localização', () =>
  assertFails(setDoc(doc(fs(null), `${R}/locations/${A}/tracks/1`), { userId: A })));

test('CT-SEG-08 C não altera userType/isActive de A', () =>
  assertFails(updateDoc(doc(fs(C), `${R}/users/${A}`), { userType: 'passageiro', isActive: false })));

test('CT-EMB-02 C não edita a embarcação de A', () =>
  assertFails(updateDoc(doc(fs(C), `${R}/boats/boat-a`), { name: 'Invadido' })));

test('CT-EMB-04 A edita a própria embarcação', () =>
  assertSucceeds(updateDoc(doc(fs(A), `${R}/boats/boat-a`), { name: 'Comandante Silva II' })));

test('CT-HCH-04 C não lê a conversa A–B', () =>
  assertFails(getDoc(doc(fs(C), `${R}/chats/${CHAT}/messages/m1`))));

test('CT-HCH-04 C não grava na conversa A–B', () =>
  assertFails(setDoc(doc(fs(C), `${R}/chats/${CHAT}/messages/m2`), { senderId: C, text: 'oi' })));

test('CT-HCH-04 participante B lê a conversa', () =>
  assertSucceeds(getDoc(doc(fs(B), `${R}/chats/${CHAT}/messages/m1`))));

test('CT-HCH-10 C não grava no histórico de A', () =>
  assertFails(setDoc(doc(fs(C), `${R}/locations/${A}/tracks/2`), { userId: A })));

test('CT-HCH-10 A grava no próprio histórico', () =>
  assertSucceeds(setDoc(doc(fs(A), `${R}/locations/${A}/tracks/2`), { userId: A })));

test('CT-AGE-02 C não cancela a agenda de A', () =>
  assertFails(updateDoc(doc(fs(C), `${R}/scheduledTrips/s1`), { isCancelled: true })));

test('CT-AGE-04 A cancela a própria agenda', () =>
  assertSucceeds(updateDoc(doc(fs(A), `${R}/scheduledTrips/s1`), { isCancelled: true })));

// ── Perfil, conta inativa e unicidade de CPF (DEF-09, DEF-10) ─────────────
const perfil = (uid, cpf) => ({
  uid, email: `${uid}@teste.example`, fullName: 'Novo', cpf,
  userType: 'passageiro', createdAt: 1, isActive: true,
});

test('CT-SEG-08 A não altera o próprio userType nem isActive', async () => {
  await assertFails(updateDoc(doc(fs(A), `${R}/users/${A}`), { userType: 'passageiro' }));
  await assertFails(updateDoc(doc(fs(A), `${R}/users/${A}`), { isActive: false }));
});

test('CT-SEG-08 A atualiza o próprio nome mantendo os campos de controle', () =>
  assertSucceeds(updateDoc(doc(fs(A), `${R}/users/${A}`), {
    uid: A, fullName: 'Barqueiro A Silva', cpf: '52998224725', userType: 'barqueiro', isActive: true,
  })));

test('CT-SEG-05 conta inativa D não se reativa', () =>
  assertFails(updateDoc(doc(fs(D), `${R}/users/${D}`), { isActive: true })));

test('CT-AUT-03 novo usuário N cria perfil e reserva o CPF na mesma operação', () => {
  const db = fs(N);
  const b = writeBatch(db);
  b.set(doc(db, `${R}/users/${N}`), perfil(N, '39053344705'));
  b.set(doc(db, `${R}/cpfs/39053344705`), { uid: N });
  return assertSucceeds(b.commit());
});

test('CT-AUT-03 CPF já reservado por A não é reutilizado por N', () => {
  const db = fs(N);
  const b = writeBatch(db);
  b.set(doc(db, `${R}/users/${N}`), perfil(N, '52998224725'));
  b.set(doc(db, `${R}/cpfs/52998224725`), { uid: N });
  return assertFails(b.commit());
});

test('CT-AUT-03 perfil com CPF sem reserva no índice é negado', () =>
  assertFails(setDoc(doc(fs(N), `${R}/users/${N}`), perfil(N, '39053344705'))));

test('CT-SEG-08 N não cria perfil já inativo nem com outro uid', async () => {
  await assertFails(setDoc(doc(fs(N), `${R}/users/${N}`), { ...perfil(N, ''), isActive: false }));
  await assertFails(setDoc(doc(fs(N), `${R}/users/${N}`), { ...perfil(N, ''), uid: A }));
});

// ── Caixa de entrada do barqueiro (consulta usada pelo app) ────────────────
test('CT-HCH-01 participante lista as próprias conversas', () =>
  assertSucceeds(getDocs(query(collection(fs(B), `${R}/chats`), where('participants', 'array-contains', B)))));

test('CT-HCH-04 C não lista conversas de A', () =>
  assertFails(getDocs(query(collection(fs(C), `${R}/chats`), where('participants', 'array-contains', A)))));

// ── Storage ────────────────────────────────────────────────────────────────
test('CT-EMB-06 dono A envia foto no caminho usado pelo app', () =>
  assertSucceeds(uploadBytes(ref(st(A), 'boat_images/boat-a.jpg'), JPEG, jpeg)));

test('CT-SEG-06 C não substitui a foto da embarcação de A', () =>
  assertFails(uploadBytes(ref(st(C), 'boat_images/boat-a.jpg'), JPEG, jpeg)));

test('CT-SEG-07 gravação fora dos caminhos permitidos é negada', () =>
  assertFails(uploadBytes(ref(st(A), 'outros/arquivo.txt'), new Uint8Array([1]), { contentType: 'text/plain' })));

test('CT-SEG-02 anônimo não lê foto', () =>
  assertFails(getBytes(ref(st(null), 'boat_images/boat-a.jpg'))));

// ── Localização: histórico privado, só a viagem ativa do barqueiro é pública ─
const tracks = (uid, owner) => collection(fs(uid), `${R}/locations/${owner}/tracks`);
const meta = (uid, owner, trip) => doc(fs(uid), `${R}/tripMeta/${owner}/trips/${trip}`);
const vivas = (uid) => query(
  collection(fs(uid), `${R}/livePositions`),
  where('active', '==', true), where('userType', '==', 'barqueiro'),
);

test('CT-SEG-01 C acompanha os pontos da viagem ativa de A (consulta por tripId)', () =>
  assertSucceeds(getDocs(query(tracks(C, A), where('tripId', '==', 't1')))));

test('CT-SEG-01 C não lê pontos de viagem encerrada de A', () =>
  assertFails(getDocs(query(tracks(C, A), where('tripId', '==', 't0')))));

test('CT-SEG-01 C não lista o histórico completo de A', () =>
  assertFails(getDocs(query(tracks(C, A), orderBy('timestamp')))));

test('CT-SEG-01 A lista o próprio histórico completo', () =>
  assertSucceeds(getDocs(query(tracks(A, A), orderBy('timestamp')))));

test('CT-SEG-01 após encerrar a viagem, C não lê mais os pontos dela', async () => {
  await assertSucceeds(setDoc(doc(fs(A), `${R}/livePositions/${A}`), { active: false }, { merge: true }));
  await assertFails(getDocs(query(tracks(C, A), where('tripId', '==', 't1'))));
});

test('CT-SEG-01 C lê os metadados da viagem ativa de A', () =>
  assertSucceeds(getDoc(meta(C, A, 't1'))));

test('CT-SEG-01 C não lê metadados de viagem encerrada nem lista as viagens de A', async () => {
  await assertFails(getDoc(meta(C, A, 't0')));
  await assertFails(getDocs(collection(fs(C), `${R}/tripMeta/${A}/trips`)));
});

test('CT-SEG-01 A lista os metadados das próprias viagens', () =>
  assertSucceeds(getDocs(collection(fs(A), `${R}/tripMeta/${A}/trips`))));

test('CT-SEG-01 C lista as posições ao vivo de barqueiros em viagem', () =>
  assertSucceeds(getDocs(vivas(C))));

test('CT-SEG-01 C não lê a posição ao vivo do passageiro B', () =>
  assertFails(getDoc(doc(fs(C), `${R}/livePositions/${B}`))));

test('CT-SEG-01 consulta de posições sem filtrar barqueiros é negada', () =>
  assertFails(getDocs(query(collection(fs(C), `${R}/livePositions`), where('active', '==', true)))));

test('CT-SEG-01 B lê a própria posição ao vivo', () =>
  assertSucceeds(getDoc(doc(fs(B), `${R}/livePositions/${B}`))));

test('CT-SEG-01 A não grava a própria posição com userId de outro usuário', () =>
  assertFails(setDoc(doc(fs(A), `${R}/livePositions/${A}`), { userId: C, active: false }, { merge: true })));

test('CT-EMB-02 A publica posição ativa com a própria embarcação', () =>
  assertSucceeds(setDoc(doc(fs(A), `${R}/livePositions/${A}`), {
    userId: A, tripId: 't2', boatId: 'boat-a', active: true, userType: 'barqueiro',
  })));

test('CT-EMB-02 C não aparece no mapa como a embarcação de A', () =>
  assertFails(setDoc(doc(fs(C), `${R}/livePositions/${C}`), {
    userId: C, tripId: 'tc', boatId: 'boat-a', active: true, userType: 'barqueiro',
  })));

test('CT-SEG-01 C não grava posição ao vivo em nome de A', () =>
  assertFails(setDoc(doc(fs(C), `${R}/livePositions/${A}`), { active: false }, { merge: true })));

// ── Índice de CPF: sem descoberta do dono e uma reserva por perfil ─────────
test('CT-SEG-01 C não descobre o uid do dono de um CPF', () =>
  assertFails(getDoc(doc(fs(C), `${R}/cpfs/52998224725`))));

test('CT-AUT-03 A lê a própria reserva de CPF', () =>
  assertSucceeds(getDoc(doc(fs(A), `${R}/cpfs/52998224725`))));

test('CT-AUT-03 N consulta um CPF livre durante o cadastro', () =>
  assertSucceeds(getDoc(doc(fs(N), `${R}/cpfs/39053344705`))));

test('CT-AUT-03 N não reserva CPF sem gravá-lo no próprio perfil', () =>
  assertFails(setDoc(doc(fs(N), `${R}/cpfs/39053344705`), { uid: N })));

test('CT-AUT-03 N não reserva dois CPFs no cadastro', () => {
  const db = fs(N);
  const b = writeBatch(db);
  b.set(doc(db, `${R}/users/${N}`), perfil(N, '39053344705'));
  b.set(doc(db, `${R}/cpfs/39053344705`), { uid: N });
  b.set(doc(db, `${R}/cpfs/86288366757`), { uid: N });
  return assertFails(b.commit());
});

// ── Resumos de viagem: só o dono ─────────────────────────────────────────
test('CT-SEG-01 C não lê nem sobrescreve o resumo de viagem de A', async () => {
  await assertFails(getDoc(doc(fs(C), `${R}/tripSummaries/sa`)));
  await assertFails(setDoc(doc(fs(C), `${R}/tripSummaries/sa`), { userId: C, tripId: 't0' }));
});

test('CT-SEG-01 A atualiza o próprio resumo de viagem', () =>
  assertSucceeds(setDoc(doc(fs(A), `${R}/tripSummaries/sa`), { userId: A, tripId: 't0', distanceKm: 13 })));

// ── Conversas: participantes fixos pelo chatId, mensagens imutáveis ───────
test('CT-HCH-04 participante B envia mensagem como o app (mensagem + conversa)', () => {
  const db = fs(B);
  const b = writeBatch(db);
  b.set(doc(db, `${R}/chats/${CHAT}/messages/m2`), { senderId: B, text: 'Obrigado' });
  b.set(doc(db, `${R}/chats/${CHAT}`), {
    participants: CHAT.split('_'), lastSenderId: B, lastMessage: 'Obrigado', lastTimestamp: 2,
  }, { merge: true });
  return assertSucceeds(b.commit());
});

test('CT-HCH-04 participante não inclui terceiro na conversa', () =>
  assertFails(setDoc(doc(fs(B), `${R}/chats/${CHAT}`), {
    participants: [A, B, C], lastSenderId: B, lastTimestamp: 3,
  }, { merge: true })));

test('CT-HCH-04 participante não assina a última mensagem em nome do outro', () =>
  assertFails(setDoc(doc(fs(B), `${R}/chats/${CHAT}`), {
    participants: CHAT.split('_'), lastSenderId: A, lastTimestamp: 3,
  }, { merge: true })));

test('CT-HCH-04 participante não edita mensagem do outro', () =>
  assertFails(updateDoc(doc(fs(B), `${R}/chats/${CHAT}/messages/m0`), { text: 'Saio às 10h' })));

// ── Storage: só imagens rasterizadas ─────────────────────────────────────
test('CT-SEG-07 dono A não envia SVG como foto da embarcação', () =>
  assertFails(uploadBytes(ref(st(A), 'boat_images/boat-a.jpg'), new Uint8Array([60, 115, 118, 103]), { contentType: 'image/svg+xml' })));
