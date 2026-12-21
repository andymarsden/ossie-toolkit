import { cp, readFile, writeFile, mkdir, rm, readdir } from 'node:fs/promises';
import path from 'node:path';

export async function initProject(root, slug) {
  if (typeof slug !== 'string' || !/^[a-z][a-z0-9]*(?:-[a-z0-9]+)*$/.test(slug) || slug.length > 80)
    throw new Error('Use a lowercase kebab-case slug (max 80 characters).');
  const projects = path.join(root, 'projects');
  const template = path.join(projects, '_template');
  const target = path.join(projects, slug);
  // Atomic reservation prevents overwriting existing projects.
  await mkdir(target);
  try {
    for (const entry of await readdir(template)) {
      await cp(path.join(template, entry), path.join(target, entry), { recursive: true, force: false, errorOnExist: true });
    }
    for (const name of ['project.yaml', 'README.md']) {
      const file = path.join(target, name);
      const content = await readFile(file, 'utf8');
      await writeFile(file, content.replaceAll('__PROJECT_SLUG__', slug));
    }
    return target;
  } catch (error) {
    await rm(target, { recursive: true, force: true });
    throw error;
  }
}
