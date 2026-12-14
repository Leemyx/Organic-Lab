"""Prepare a fresh Godot 4.5 web export for both public Pages URLs."""
import hashlib
import os
import shutil
import subprocess
import sys
from pathlib import Path

WEB = Path(__file__).resolve().parent / "web"


def prepare_engine(folder):
    wasm = folder / "index.wasm"
    digest = hashlib.sha256(wasm.read_bytes()).hexdigest()[:16]
    decoder = WEB / "node_modules/brotli-dec-wasm"
    for file in ("brotli_dec_wasm.js", "brotli_dec_wasm_bg.wasm"):
        shutil.copyfile(decoder / "pkg" / file, folder / file)
    shutil.copyfile(decoder / "LICENSE-MIT.txt", folder / "LICENSE-brotli.txt")
    compressed = folder / f"engine-{digest}.bin"
    subprocess.run(["node", "-e", """
        const fs = require('node:fs'), z = require('node:zlib');
        const source = fs.readFileSync(process.argv[1]);
        const output = process.argv[2];
        if (!fs.existsSync(output)) {
            fs.writeFileSync(output, z.brotliCompressSync(source, {
                params: {[z.constants.BROTLI_PARAM_QUALITY]: 11}
            }));
        }
        if (!z.brotliDecompressSync(fs.readFileSync(output)).equals(source))
            throw Error('Invalid compressed engine');
    """, str(wasm), str(compressed)], check=True)
    return digest


def replace_once(text, old, new):
    if text.count(old) != 1:
        raise ValueError(f"Unexpected Godot template near {old!r}")
    return text.replace(old, new)


def prepare(folder):
    digest = prepare_engine(folder)
    pack = folder / "index.pck"
    version = hashlib.sha256(pack.read_bytes()).hexdigest()[:12]
    name = f"joc-{version}.pck"
    html = (folder / "index.html").read_text(encoding="utf-8")
    loader = (folder / "index.js").read_text(encoding="utf-8")
    loader = replace_once(loader, "return fetch(file).then(", "return loadGameFile(file).then(")
    # Godot 4.5 otherwise leaves the progress bar pending on a broken stream.
    loader = replace_once(loader, "controller.close();\n\t\t\t\t});",
                          "controller.close();\n\t\t\t\t}, err => controller.error(err));")
    loader = replace_once(loader, "WebAssembly.instantiateStreaming(Promise.resolve(r), imports).then(done);",
                          """WebAssembly.instantiateStreaming(Promise.resolve(r), imports)
                        .catch(() => WebAssembly.instantiateStreaming(loadGameFile('index.wasm'), imports))
                        .then(done, window.organicLabLoadError);""")
    loader_name = "loader-" + hashlib.sha256(loader.encode()).hexdigest()[:12] + ".js"
    (folder / loader_name).write_text(loader, encoding="utf-8")
    html = replace_once(html, 'src="index.js"', f'src="{loader_name}"')
    html = replace_once(html, 'lang="en"', 'lang="ro"')
    html = replace_once(html, "const missing = Engine.getMissingFeatures(",
                        "window.organicLabLoadError = displayFailureNotice;\n\tconst missing = Engine.getMissingFeatures(")
    start = (WEB / "start.js").read_text(encoding="utf-8")
    start = start.replace("ENGINE_HASH", digest).replace("PACK_NAME", name)
    html = replace_once(html, "</head>", f"<script>{start}</script></head>")
    launcher = (WEB / "launcher.html").read_text(encoding="utf-8")
    html = replace_once(html, '<progress id="status-progress"></progress>', launcher)
    html = replace_once(html, '"index.pck"', f'"{name}"')
    html = replace_once(html, '"executable":"index"',
                        f'"executable":"index","mainPack":"{name}"')
    worker = folder / "index.service.worker.js"
    js = worker.read_text(encoding="utf-8")
    js = replace_once(js, '"index.js"', f'"{loader_name}"')
    js = replace_once(js, '["index.wasm","index.pck"]', '[]')
    js = replace_once(js, "const FULL_CACHE", f"""
const payload = ['engine-{digest}.wasm', '{name}'];
const openPayload = () => caches.open('organic-lab-payload-v1');
const FULL_CACHE""")
    js = replace_once(js, "cache.addAll(CACHED_FILES)",
                      "cache.addAll(CACHED_FILES.map(file => new Request(file, {cache: 'reload'}))).then(() => self.skipWaiting())")
    js = replace_once(js, "return ('navigationPreload' in self.registration) ? self.registration.navigationPreload.enable() : Promise.resolve();",
                      """return self.clients.claim().then(async () => {
                          const store = await openPayload();
                          const keep = payload.map(file => new URL(file, self.registration.scope).href);
                          for (const key of await store.keys()) {
                              if (!keep.includes(key.url)) await store.delete(key);
                          }
                      });""")
    # Prefer the live page on every visit, even with a complete offline cache.
    start = js.index("if (isNavigate) {")
    end = js.index("let cached = await cache.match(event.request);", start)
    js = js[:start] + """if (isNavigate) {
                    try {
                        const response = await fetch(event.request, {cache: 'no-store'});
                        if (response.status < 500) return response;
                    } catch (err) { /* Offline */ }
                    const store = await openPayload();
                    const files = await Promise.all(payload.map(file => store.match(file)));
                    return cache.match(files.every(Boolean) ? 'index.html' : OFFLINE_URL);
                }
                """ + js[end:]
    worker.write_text(js, encoding="utf-8")
    for page in ("index.html", "joc.html"):
        (folder / page).write_text(html, encoding="utf-8")
    shutil.copyfile(pack, folder / name)
    shutil.copyfile(Path(__file__).resolve().parents[1] / "assets/fonts/LICENSE-DejaVu.txt",
                    folder / "LICENSE-DejaVu.txt")
    (folder / "version.txt").write_text(f"{os.environ.get('GITHUB_SHA', version)}\n", encoding="utf-8")


if __name__ == "__main__":
    prepare(Path(sys.argv[1]))
