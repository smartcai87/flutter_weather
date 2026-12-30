// Bundle the Rive runtime, WASM, artwork and licenses so file:// works offline.
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const [runtime, output, model='nori', reference] = process.argv.slice(2);
if (!runtime || !output || !['nori','dafeiyu'].includes(model)) {
  throw Error('Usage: node pack.mjs <@rive-app/canvas-advanced directory> <output.html> [nori|dafeiyu] [six-view.png]');
}
const source = (file, format='utf8') => readFileSync(new URL(file, import.meta.url), format);
const folder = '../dafeiyu_preview/';
const isFish = model === 'dafeiyu';
const compare = isFish && Boolean(reference);

function escapeText(s) {
  return s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
}

function credits() {
  const blocks = source(folder + 'NOTICE.txt').trim().split(/\n\n+/).map(paragraph => {
    const lines = paragraph.split('\n').map(line => {
      const text = escapeText(line);
      if (!line.startsWith('https://')) return text;
      const href = new URL(line).href;
      return '<a href="' + href + '" target="_blank" rel="noopener noreferrer">' + text + '</a>';
    });
    return lines.length === 1 && paragraph.length < 20
      ? '<h3>' + lines[0] + '</h3>' : '<p>' + lines.join('<br>') + '</p>';
  });
  const licenses = [
    ['CC BY-NC-SA 4.0', folder + 'licenses/CC-BY-NC-SA-4.0.txt'],
    ['大肥鱼项目署名许可 1.0', folder + 'licenses/YunYueSama/LICENSE'],
    ['YunYueSama 素材范围说明', folder + 'licenses/YunYueSama/ASSET_LICENSE.md'],
    ['Rive Web · MIT', 'LICENSE-rive.txt'],
  ];
  const texts = licenses.map(([title,path]) => '<details><summary>' + title +
    '</summary><pre>' + escapeText(source(path)) + '</pre></details>');
  return [
    '<button id="attribution" aria-label="署名与许可" title="署名与许可">',
    '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 11v6M12 7v.7"/></svg>',
    '<span>署名与许可</span></button>',
    '<dialog id="credits" aria-labelledby="credits-title">',
    '<form method="dialog"><h2 id="credits-title">署名与许可</h2><button autofocus>关闭</button></form>',
    ...blocks, ...texts, '</dialog>',
  ].join('\n');
}

const html = source('preview.template.html')
  .replaceAll('__NAME__', isFish ? '大肥鱼' : '阿浪')
  .replace('__DESCRIPTION__', isFish ? '穿蓝白女仆裙的大肥鱼在海边轻摆鲸尾' : '穿着鲸鱼雨衣的阿浪，抱着小云朵站在海边')
  .replace('<!--__CREDITS__-->', () => isFish ? credits() : '')
  .replace('<!--__COMPARE__-->', () => compare ? source(folder + 'compare.html')
    .replace('__SHEET__', readFileSync(reference,'base64')) : '')
  .replace('/*__RIVE__*/', () => '/*\n' + source('LICENSE-rive.txt') + '*/\n' +
    readFileSync(join(runtime, 'canvas_advanced.mjs'), 'utf8'))
  .replace('/*__COAST__*/', () => source('coast.mjs'))
  .replace('__ASSET__', source(isFish ? folder + 'dafeiyu.riv' : 'nori.riv', 'base64'))
  .replace('__WASM__', readFileSync(join(runtime, 'rive.wasm'), 'base64'));
writeFileSync(output, html);

