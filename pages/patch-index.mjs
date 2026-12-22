// Replaces the stock Topola index.html with the GrandaFamilio shell while
// keeping the hashed Vite asset tags from the build.
//
// Usage: node patch-index.mjs <dist/index.html> <index.template.html>
import {readFileSync, writeFileSync} from 'node:fs';

const [indexPath, templatePath] = process.argv.slice(2);
if (!indexPath || !templatePath) {
  console.error(
    'Usage: node patch-index.mjs <dist/index.html> <index.template.html>',
  );
  process.exit(1);
}

const builtHtml = readFileSync(indexPath, 'utf8');

const scriptTags = [
  ...builtHtml.matchAll(
    /<script\b[^>]*\bsrc="\.\/assets\/[^"]+"[^>]*><\/script>/g,
  ),
].map((match) => match[0]);
const linkTags = [
  ...builtHtml.matchAll(
    /<link\b[^>]*\brel="(?:stylesheet|modulepreload)"[^>]*\bhref="\.\/assets\/[^"]+"[^>]*>/g,
  ),
].map((match) => match[0]);

const assetTags = [...linkTags, ...scriptTags];
if (assetTags.length < 2) {
  console.error(
    `No Vite asset tags found in ${indexPath} (found ${assetTags.length}).`,
  );
  process.exit(1);
}

const template = readFileSync(templatePath, 'utf8');
if (!template.includes('{{ASSET_TAGS}}')) {
  console.error(`Placeholder {{ASSET_TAGS}} not found in ${templatePath}.`);
  process.exit(1);
}

const html = template.replace(
  '{{ASSET_TAGS}}',
  assetTags.map((tag) => `    ${tag}`).join('\n'),
);
writeFileSync(indexPath, html);
console.log(`Patched ${indexPath} (${assetTags.length} asset tags).`);
