// Converte um entregável em Markdown para .docx (biblioteca docx) e .pdf (HTML impresso pelo Edge headless).
// Uso: node md2doc.mjs <arquivo.md> [--sem-pdf] [--sem-docx]
import { readFileSync, writeFileSync, mkdtempSync, rmSync, existsSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { tmpdir } from 'node:os';
import { join, dirname, basename } from 'node:path';
import { pathToFileURL } from 'node:url';
import { marked } from 'marked';
import {
  AlignmentType, BorderStyle, Document, ExternalHyperlink, Footer, Header, HeadingLevel,
  LevelFormat, Packer, PageNumber, Paragraph, ShadingType, Table, TableCell, TableRow,
  TextRun, WidthType,
} from 'docx';

const arquivo = process.argv[2];
if (!arquivo) { console.error('uso: node md2doc.mjs <arquivo.md>'); process.exit(2); }
const semPdf = process.argv.includes('--sem-pdf');
const semDocx = process.argv.includes('--sem-docx');
const md = readFileSync(arquivo, 'utf8');
const base = join(dirname(arquivo), basename(arquivo, '.md'));
const ident = (md.match(/\*\*Identificador:\*\*\s*([^\s]+)/) || [])[1] || '';
const titulo = (md.match(/^#\s+(.+)$/m) || [])[1] || basename(arquivo, '.md');

const FONTE = 'Arial';
const LARGURA = 9638; // A4 (11906) − margens de 2 cm (2 × 1134), em DXA
const decodificar = (s) => s
  .replace(/&amp;/g, '&').replace(/&lt;/g, '<').replace(/&gt;/g, '>')
  .replace(/&quot;/g, '"').replace(/&#39;/g, "'");

// ---------- DOCX ----------
function corridas(tokens, est = {}) {
  const out = [];
  for (const t of tokens || []) {
    switch (t.type) {
      case 'strong': out.push(...corridas(t.tokens, { ...est, bold: true })); break;
      case 'em': out.push(...corridas(t.tokens, { ...est, italics: true })); break;
      case 'del': out.push(...corridas(t.tokens, { ...est, strike: true })); break;
      case 'codespan':
        out.push(new TextRun({ text: decodificar(t.text), font: 'Consolas', size: est.size ? est.size - 2 : 18, ...est, shading: { type: ShadingType.CLEAR, fill: 'F0F0F0', color: 'auto' } }));
        break;
      case 'br': out.push(new TextRun({ break: 1 })); break;
      case 'link':
        out.push(new ExternalHyperlink({ link: t.href, children: corridas(t.tokens, { ...est, color: '1F4E79', underline: {} }) }));
        break;
      case 'text':
        if (t.tokens) out.push(...corridas(t.tokens, est));
        else out.push(new TextRun({ text: decodificar(t.text), font: FONTE, ...est }));
        break;
      case 'escape': out.push(new TextRun({ text: decodificar(t.text), font: FONTE, ...est })); break;
      case 'html': break;
      default:
        if (t.text) out.push(new TextRun({ text: decodificar(t.text), font: FONTE, ...est }));
    }
  }
  return out;
}

const textoPlano = (tokens) => (tokens || []).map((t) => t.tokens ? textoPlano(t.tokens) : (t.text || '')).join('');

function tabela(t) {
  const n = t.header.length;
  const tam = Array(n).fill(0);
  for (const linha of [t.header, ...t.rows]) linha.forEach((c, i) => { tam[i] = Math.max(tam[i], Math.min(60, textoPlano(c.tokens).length)); });
  const peso = tam.map((x) => Math.max(6, x));
  const soma = peso.reduce((a, b) => a + b, 0);
  const larg = peso.map((p) => Math.floor((p / soma) * LARGURA));
  larg[n - 1] += LARGURA - larg.reduce((a, b) => a + b, 0);
  const size = n >= 6 ? 14 : n >= 4 ? 16 : 18;
  const borda = { style: BorderStyle.SINGLE, size: 4, color: 'A6A6A6' };
  const bordas = { top: borda, bottom: borda, left: borda, right: borda };
  const alinh = (a) => a === 'right' ? AlignmentType.RIGHT : a === 'center' ? AlignmentType.CENTER : AlignmentType.LEFT;
  const celula = (c, i, cab) => new TableCell({
    width: { size: larg[i], type: WidthType.DXA },
    borders: bordas,
    margins: { top: 40, bottom: 40, left: 80, right: 80 },
    shading: cab ? { type: ShadingType.CLEAR, fill: 'D9E2F3', color: 'auto' } : undefined,
    children: [new Paragraph({ alignment: alinh(t.align[i]), children: corridas(c.tokens, { size, bold: cab || undefined }) })],
  });
  return new Table({
    width: { size: LARGURA, type: WidthType.DXA },
    columnWidths: larg,
    rows: [
      new TableRow({ tableHeader: true, children: t.header.map((c, i) => celula(c, i, true)) }),
      ...t.rows.map((r) => new TableRow({ cantSplit: true, children: r.map((c, i) => celula(c, i, false)) })),
    ],
  });
}

function lista(t, nivel, filhos) {
  for (const item of t.items) {
    const blocos = item.tokens || [];
    let primeiro = true;
    for (const b of blocos) {
      if (b.type === 'list') { lista(b, nivel + 1, filhos); continue; }
      const runs = corridas(b.tokens || [{ type: 'text', text: b.text || '' }]);
      filhos.push(primeiro
        ? new Paragraph({ numbering: { reference: t.ordered ? 'num' : 'bullet', level: nivel, instance: t.ordered ? listaId : undefined }, spacing: { after: 60 }, children: runs })
        : new Paragraph({ indent: { left: 720 * (nivel + 1) }, spacing: { after: 60 }, children: runs }));
      primeiro = false;
    }
  }
}
let listaId = 0;

function blocos(tokens, filhos) {
  const niveis = [HeadingLevel.TITLE, HeadingLevel.HEADING_1, HeadingLevel.HEADING_2, HeadingLevel.HEADING_3, HeadingLevel.HEADING_4];
  for (const t of tokens) {
    switch (t.type) {
      case 'heading':
        filhos.push(new Paragraph({ heading: niveis[Math.min(t.depth, 5) - 1], children: corridas(t.tokens) }));
        break;
      case 'paragraph':
        filhos.push(new Paragraph({ spacing: { after: 120 }, children: corridas(t.tokens) }));
        break;
      case 'table': filhos.push(tabela(t), new Paragraph({ spacing: { after: 60 }, children: [] })); break;
      case 'list': listaId++; lista(t, 0, filhos); break;
      case 'code':
        for (const l of t.text.split('\n')) {
          filhos.push(new Paragraph({ spacing: { after: 0 }, shading: { type: ShadingType.CLEAR, fill: 'F4F4F4', color: 'auto' }, children: [new TextRun({ text: l || ' ', font: 'Consolas', size: 16 })] }));
        }
        filhos.push(new Paragraph({ children: [] }));
        break;
      case 'blockquote': {
        const sub = []; blocos(t.tokens, sub);
        for (const p of sub) filhos.push(p);
        break;
      }
      case 'hr':
        filhos.push(new Paragraph({ border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: 'BFBFBF', space: 1 } }, spacing: { after: 120 }, children: [] }));
        break;
      default: break;
    }
  }
}

async function gerarDocx() {
  const filhos = [];
  blocos(marked.lexer(md), filhos);
  const h = (size, before, after) => ({ run: { font: FONTE, size, bold: true, color: '1F3864' }, paragraph: { spacing: { before, after }, keepNext: true } });
  const doc = new Document({
    creator: 'João Gabriel da Silva Maciel',
    title: titulo,
    styles: {
      default: { document: { run: { font: FONTE, size: 20 } } },
      paragraphStyles: [
        { id: 'Title', name: 'Title', basedOn: 'Normal', next: 'Normal', ...h(36, 0, 200) },
        { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true, ...h(30, 240, 120), paragraph: { spacing: { before: 240, after: 120 }, keepNext: true, outlineLevel: 0 } },
        { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true, ...h(26, 240, 120), paragraph: { spacing: { before: 240, after: 120 }, keepNext: true, outlineLevel: 1 } },
        { id: 'Heading3', name: 'Heading 3', basedOn: 'Normal', next: 'Normal', quickFormat: true, ...h(22, 200, 80), paragraph: { spacing: { before: 200, after: 80 }, keepNext: true, outlineLevel: 2 } },
        { id: 'Heading4', name: 'Heading 4', basedOn: 'Normal', next: 'Normal', quickFormat: true, ...h(20, 160, 60), paragraph: { spacing: { before: 160, after: 60 }, keepNext: true, outlineLevel: 3 } },
      ],
    },
    numbering: {
      config: [
        { reference: 'bullet', levels: [0, 1, 2].map((l) => ({ level: l, format: LevelFormat.BULLET, text: ['•', '◦', '▪'][l], alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 720 * (l + 1), hanging: 360 } } } })) },
        { reference: 'num', levels: [0, 1, 2].map((l) => ({ level: l, format: [LevelFormat.DECIMAL, LevelFormat.LOWER_LETTER, LevelFormat.LOWER_ROMAN][l], text: `%${l + 1}.`, alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 720 * (l + 1), hanging: 360 } } } })) },
      ],
    },
    sections: [{
      properties: { page: { size: { width: 11906, height: 16838 }, margin: { top: 1134, bottom: 1134, left: 1134, right: 1134 } } },
      headers: { default: new Header({ children: [new Paragraph({ alignment: AlignmentType.RIGHT, children: [new TextRun({ text: `AmazonTrackData — ${ident || titulo}`, size: 16, color: '7F7F7F', font: FONTE })] })] }) },
      footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ children: ['Página ', PageNumber.CURRENT, ' de ', PageNumber.TOTAL_PAGES], size: 16, color: '7F7F7F', font: FONTE })] })] }) },
      children: filhos,
    }],
  });
  writeFileSync(base + '.docx', await Packer.toBuffer(doc));
  console.log('docx:', base + '.docx');
}

// ---------- PDF ----------
const CSS = `
@page { size: A4; margin: 18mm 16mm 18mm 16mm; }
body { font-family: Arial, Helvetica, sans-serif; font-size: 10pt; line-height: 1.4; color: #111; }
h1 { font-size: 17pt; color: #1F3864; margin: 0 0 6pt; }
h2 { font-size: 14pt; color: #1F3864; border-bottom: 1px solid #c9d3e6; padding-bottom: 2pt; margin-top: 16pt; break-after: avoid; }
h3 { font-size: 11.5pt; color: #1F3864; margin-top: 12pt; break-after: avoid; }
h4 { font-size: 10.5pt; color: #1F3864; break-after: avoid; }
table { border-collapse: collapse; width: 100%; margin: 4pt 0 10pt; font-size: 8.3pt; }
th, td { border: 1px solid #a6a6a6; padding: 2.5pt 4pt; vertical-align: top; text-align: left; }
th { background: #D9E2F3; }
tr { break-inside: avoid; }
code { font-family: Consolas, monospace; font-size: 8.5pt; background: #f2f2f2; padding: 0 2px; word-break: break-all; }
pre { background: #f4f4f4; padding: 6pt; font-size: 8pt; white-space: pre-wrap; }
pre code { background: none; }
hr { border: 0; border-top: 1px solid #bfbfbf; }
`;

function gerarPdf() {
  const html = `<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><title>${titulo}</title><style>${CSS}</style></head><body>${marked.parse(md)}</body></html>`;
  const tmp = mkdtempSync(join(tmpdir(), 'atd-pdf-'));
  const arqHtml = join(tmp, 'doc.html');
  writeFileSync(arqHtml, html);
  const edge = [
    'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
    'C:/Program Files/Microsoft/Edge/Application/msedge.exe',
  ].find(existsSync);
  if (!edge) throw new Error('Microsoft Edge não encontrado');
  const saidaTmp = join(tmp, 'doc.pdf');
  execFileSync(edge, ['--headless=new', '--disable-gpu', '--no-pdf-header-footer', `--user-data-dir=${join(tmp, 'perfil')}`,
    `--print-to-pdf=${saidaTmp}`, pathToFileURL(arqHtml).href], { stdio: 'ignore', timeout: 120000 });
  writeFileSync(base + '.pdf', readFileSync(saidaTmp));
  if (process.argv.includes('--previa')) {
    const png = join(tmpdir(), basename(base) + '_previa.png');
    execFileSync(edge, ['--headless=new', '--disable-gpu', '--hide-scrollbars', `--user-data-dir=${join(tmp, 'perfil2')}`,
      '--window-size=900,2600', `--screenshot=${png}`, pathToFileURL(arqHtml).href], { stdio: 'ignore', timeout: 120000 });
    console.log('prévia:', png);
  }
  rmSync(tmp, { recursive: true, force: true });
  console.log('pdf:', base + '.pdf');
}

if (!semDocx) await gerarDocx();
if (!semPdf) gerarPdf();
