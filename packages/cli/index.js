import { initProject } from '@ossie-toolkit/core';
import { fileURLToPath } from 'node:url';
const [command, slug, ...rest] = process.argv.slice(2);
try {
  if (command !== 'init' || !slug || rest.length) throw new Error('Usage: npm run project:init -- project-slug');
  const root = fileURLToPath(new URL('../../', import.meta.url));
  console.log('Draft project created:', await initProject(root, slug));
  console.log('Complete project.yaml; no OSSIE models or validation generated.');
} catch (error) {
  console.error(error.code === 'EEXIST' ? 'Project already exists; no overwrite performed.' : error.message);
  process.exitCode = 1;
}
