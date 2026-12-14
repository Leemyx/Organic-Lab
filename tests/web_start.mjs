// Run with Node 22+ against a prepared Pages directory, without network access.
import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {join} from "node:path";
import {Readable} from "node:stream";

const read = name => readFileSync(join(process.argv[2], name));
const html = read("index.html").toString();
assert.equal(html, read("joc.html").toString());
const pack = html.match(/"mainPack":"([^"]+)"/)[1];
const compressed = html.match(/engine-[a-f0-9]+\.bin/)[0];
const wasm = read("index.wasm");
assert.ok(read(compressed).length < wasm.length / 5, "Engine transfer budget exceeded");
const moduleURL = bytes => "data:text/javascript;base64," + Buffer.from(bytes).toString("base64");
const decoderURL = moduleURL(read("brotli_dec_wasm.js"));
const decoder = await import(decoderURL);
decoder.initSync({module: read("brotli_dec_wasm_bg.wasm")});
const script = html.match(/<script>([^<]*?const loadGameFile =[\s\S]*?)<\/script>/)[1]
    .replace("./brotli_dec_wasm.js", decoderURL);

let downloads = [];
const stored = new Map();
const writes = [];
globalThis.caches = {open: async () => ({
    match: key => stored.get(key)?.clone(),
    put(key, response) {
        const write = response.arrayBuffer().then(bytes => stored.set(key, new Response(bytes)));
        writes.push(write);
        return write;
    }
})};
globalThis.fetch = async name => {
    downloads.push(name);
    const bytes = read(name);
    function* chunks() {
        for (let i = 0; i < bytes.length; i += 16384) yield bytes.subarray(i, i + 16384);
    }
    return new Response(Readable.toWeb(Readable.from(chunks())));
};

async function start(id) {
    const {loadGameFile} = await import(moduleURL(script + "\nexport {loadGameFile};") + "#" + id);
    for (const name of ["index.wasm", pack]) {
        const response = await loadGameFile(name);
        assert.ok(read(name).equals(Buffer.from(await response.arrayBuffer())), name + " mismatch");
    }
    await Promise.all(writes);
}
await start("first");
assert.deepEqual(downloads.sort(), [compressed, pack].sort());
downloads = [];
await start("cached");
assert.deepEqual(downloads, []);
globalThis.caches = undefined;
globalThis.TransformStream = undefined;
await start("fallback");
assert.deepEqual(downloads.sort(), ["index.wasm", pack].sort());
console.log("PASS: Pages aliases, streaming decoder, first-visit cache and fallback");
