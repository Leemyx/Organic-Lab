"""Prepare a fresh Godot 4.5 web export for both public Pages URLs."""
import hashlib
import os
import shutil
import sys
from pathlib import Path


def replace_once(text, old, new):
    if text.count(old) != 1:
        raise ValueError(f"Unexpected Godot template near {old!r}")
    return text.replace(old, new)


def prepare(folder):
    pack = folder / "index.pck"
    version = hashlib.sha256(pack.read_bytes()).hexdigest()[:12]
    name = f"joc-{version}.pck"
    html = (folder / "index.html").read_text(encoding="utf-8")
    html = replace_once(html, '"index.pck"', f'"{name}"')
    html = replace_once(html, '"executable":"index"',
                        f'"executable":"index","mainPack":"{name}"')
    worker = folder / "index.service.worker.js"
    js = worker.read_text(encoding="utf-8")
    js = replace_once(js, '"index.pck"', f'"{name}"')
    js = replace_once(js, "cache.addAll(CACHED_FILES)",
                      "cache.addAll(CACHED_FILES.map(file => new Request(file, {cache: 'reload'}))).then(() => self.skipWaiting())")
    js = replace_once(js, "return ('navigationPreload' in self.registration) ? self.registration.navigationPreload.enable() : Promise.resolve();",
                      "return self.clients.claim();")
    # Prefer the live page on every visit, even with a complete offline cache.
    start = js.index("if (isNavigate) {")
    end = js.index("let cached = await cache.match(event.request);", start)
    js = js[:start] + """if (isNavigate) {
                    try {
                        const response = await fetch(event.request, {cache: 'no-store'});
                        if (response.status < 500) return response;
                    } catch (err) { /* Offline */ }
                    const files = await Promise.all(CACHEABLE_FILES.map(file => cache.match(file)));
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
