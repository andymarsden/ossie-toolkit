import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, mkdir, cp, readFile, rm, stat } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { initProject } from '../packages/core/index.js';

test('initialises a draft without claiming model generation; protects existing project', async () => {
  const root = await mkdtemp(path.join(tmpdir(), 'ossie-starter-'));
  try {
    await mkdir(path.join(root, 'projects'));
    await cp(fileURLToPath(new URL('../projects/_template', import.meta.url)), path.join(root, 'projects/_template'), { recursive: true });
    const target = await initProject(root, 'synthetic-test');
    const config = await readFile(path.join(target, 'project.yaml'), 'utf8');
    assert.match(config, /^name: synthetic-test/m);
    assert.match(config, /status: draft/);
    await assert.rejects(stat(path.join(target, 'models/ontology.yaml')), { code: 'ENOENT' });
    await assert.rejects(initProject(root, 'synthetic-test'), { code: 'EEXIST' });
    assert.equal(await readFile(path.join(target, 'project.yaml'), 'utf8'), config);
    for (const slug of ['../escape', '/tmp/test', '_template', 'UPPER', 'a/b', '']) await assert.rejects(initProject(root, slug), /slug/);
  } finally { await rm(root, { recursive: true, force: true }); }
});
