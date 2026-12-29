import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';

const html = readFileSync('index.html', 'utf8');
const sw = readFileSync('sw.js', 'utf8');
const manifest = JSON.parse(readFileSync('manifest.webmanifest', 'utf8'));

const scripts = [...html.matchAll(/<script(?:\\s[^>]*)?>([\\s\\S]*?)<\\/script>/gi)]
  .map(match => match[1]).filter(source => source.trim());
assert.ok(scripts.length, 'index.html precisa conter JavaScript inline');
for (const [index, source] of scripts.entries()) {
  try { new Function(source); }
  catch (error) { throw new Error('JavaScript inline #' + (index + 1) + ': ' + error.message); }
}
assert.ok(manifest.name && manifest.start_url, 'Manifest precisa de name e start_url');
assert.ok(sw.includes("request.method!=='GET'"), 'Service Worker não pode armazenar métodos que alteram dados');
assert.ok(sw.includes("if(url.origin!==self.location.origin)return"), 'Service Worker não deve armazenar tráfego externo');
assert.ok(sw.includes("caches.match('./index.html')"), 'Precisa existir fallback offline do shell');
assert.ok(!/MP_ACCESS_TOKEN|SUPABASE_SERVICE_ROLE_KEY/.test(html), 'Segredo de backend encontrado no HTML');
console.log('RMobil: sintaxe JS, manifest, política básica de cache offline e ausência de segredos no HTML validados.');
