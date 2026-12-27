// Monta Relatorio_Resumo_Testes_AmazonTrackData.md (RRT-ATD-001 v2.0) a partir de:
//   fontes/01_inicio.md        — seções 0 a 4.2 e cabeçalho da 4.3 (campanha C2)
//   fontes/02_rrt_v1.1_base.md — v1.1: corpo da 4.3 e seções 5 a 9 (campanha C1), com atualizações
//   fontes/04_reteste_c3.md    — seção 10: correções e reteste (v3.0)
//   fontes/03_apendices.md     — apêndices da campanha C2
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const dir = dirname(fileURLToPath(import.meta.url));
const ler = (f) => readFileSync(join(dir, 'fontes', f), 'utf8').replace(/\r\n/g, '\n');
const base = ler('02_rrt_v1.1_base.md');

const trecho = (inicio, fim) => {
  const i = base.indexOf(inicio), j = base.indexOf(fim);
  if (i < 0 || j < 0 || j <= i) throw new Error(`marcador não encontrado: ${inicio} / ${fim}`);
  return base.slice(i, j);
};
let meio = trecho('**Ambiente:** Moto G54', '## Apêndice A');

const trocas = [
  ['auth_screens_test.dart', 'telas_test.dart', true],
  ['`testes/firebase_rules`', '`suite/firebase_rules`', true],
  ['os documentos `qa-*` criados por `testes/dispositivo/sim.mjs setup`', 'os documentos `qa-*` criados pelo simulador `sim.mjs setup`'],
  ['**Estados:** **Aprovado**',
    '**Origem dos resultados:** níveis U, W, R e E — campanha C2 (03/11/2026); níveis I e S — campanha C1 (10/10/2026). Os arquivos de evidência de C1 são citados pelo nome original e não estão mais no repositório.\n\n**Estados:** **Aprovado**'],
  ['Todos os defeitos estão no estado **Novo** e aguardam triagem.',
    'Esta seção registra os defeitos como encontrados (estado **Novo**). DEF-01 a DEF-18 foram reconfirmados na campanha C2 (03/11/2026) pelos mesmos casos; DEF-19 a DEF-24 foram observados apenas em dispositivo (C1). **O estado atual de cada defeito, após as correções da v3.0, está na seção 10.1.**'],
  ['| Taxa de aprovação dos testes automatizados no computador | aprovados ÷ executados | 235 ÷ 267 = **88,0 %** |',
    '| Taxa de aprovação dos testes automatizados no computador (C2) | aprovados ÷ executados | 219 ÷ 250 = **87,6 %** |'],
  ['| Taxa de reabertura | reabertos ÷ retestados | não aplicável (sem reteste nesta iteração) |',
    '| Taxa de reabertura | reabertos ÷ retestados | não aplicável (nenhuma correção entre C1 e C2) |'],
  ['**Medições em dispositivo:**', '**Medições em dispositivo (C1):**'],
  ['**Medições de desempenho (host, indicativas):** processamento local de um ponto (Kalman + SQLite) p95 = 2,6 ms (n = 60; limite 2 s); consulta do lote com 5.000 pendentes < 1 ms; início da sincronização após reconexão simulada < 1 s (limite 30 s).',
    '**Medições de desempenho (host, C2, indicativas):** processamento local de um ponto (Kalman + SQLite) p95 = 3,1 ms (n = 60; limite 2 s); inserção de 5.000 pontos em ≈ 12,3 s e consulta do lote com 5.000 pendentes < 1 ms; início da sincronização após reconexão simulada < 1 s (limite 30 s).'],
  ['| Regressão automatizada 100 % aprovada | 24 testes Flutter e 8 de regras reprovam (refletem defeitos) | Não |',
    '| Regressão automatizada 100 % aprovada | Em C2, 23 testes Flutter e 8 de regras reprovam (todos refletem defeitos) | Não |'],
  ['| Reprovado | R | rules.test.mjs | DEF-02 |', '| Reprovado | R, E | rules.test.mjs, inspecao_configuracao_test.dart | DEF-02 |'],
  ['| CT-SEG-01 | Impedir leitura/escrita de dados privados de outro usuário | Reprovado | R | rules.test.mjs | DEF-01 |',
    '| CT-SEG-01 | Impedir leitura/escrita de dados privados de outro usuário | Reprovado | R, E | rules.test.mjs, inspecao_configuracao_test.dart | DEF-01 |'],
  ['| OBS-05 | 6 avisos do analisador em `lib/`', '| OBS-05 | 6 avisos do analisador em `lib/`, reconfirmados em C2'],
  ['1. Corrigir DEF-01, DEF-11 e DEF-12 e reexecutar a regressão automatizada (meta: 0 falhas em PROC-01/02/03) e as sessões em dispositivo.',
    '1. Corrigir DEF-01, DEF-11 e DEF-12 e reexecutar a suíte desta pasta (meta: 0 falhas em PROC-01/02/03) e as sessões em dispositivo.\n2. Recriar os scripts da campanha em dispositivo (sessões do passageiro e do barqueiro, simulador) dentro de `suite/`, já que os da v1.1 não estão mais no repositório, e corrigir os pontos de entrada `integration_test/*.dart`.'],
  ['2. Criar um projeto Firebase exclusivo', '3. Criar um projeto Firebase exclusivo'],
  ['3. Executar os roteiros ainda bloqueados', '4. Executar os roteiros ainda bloqueados'],
  ['4. Executar PROC-12', '5. Executar PROC-12'],
  ['5. Emitir nova versão deste relatório', '6. Emitir nova versão deste relatório'],
];
for (const [de, para, todas] of trocas) {
  if (!meio.includes(de)) throw new Error(`trecho não encontrado: ${de.slice(0, 80)}`);
  meio = todas ? meio.split(de).join(para) : meio.replace(de, para);
}
const resto = meio.match(/`testes\/[^`]*`/g);
if (resto) console.warn('caminhos antigos remanescentes:', [...new Set(resto)].join(', '));

const saida = ler('01_inicio.md').trimEnd() + '\n\n' + meio.trimEnd() + '\n\n'
  + ler('04_reteste_c3.md').trimEnd() + '\n\n' + ler('03_apendices.md');
writeFileSync(join(dir, 'Relatorio_Resumo_Testes_AmazonTrackData.md'), saida);
console.log('ok:', join(dir, 'Relatorio_Resumo_Testes_AmazonTrackData.md'));
