// Start both downloads while the browser parses the menu and loads Godot JS.
const loadGameFile = (() => {
    const engine = "engine-ENGINE_HASH.wasm";
    const pack = "PACK_NAME";
    const cacheName = "organic-lab-payload-v1";
    async function downloadEngine() {
        if (typeof TransformStream === "undefined") return fetch("index.wasm");
        try {
            const [response, decoder] = await Promise.all([
                fetch("engine-ENGINE_HASH.bin"),
                import("./brotli_dec_wasm.js").then(async mod => {
                    await mod.default();
                    return mod;
                })
            ]);
            if (!response.ok) throw Error("Missing compressed engine");
            const stream = new decoder.DecompressStream();
            const codes = decoder.BrotliStreamResultCode;
            let code;
            const body = response.body.pipeThrough(new TransformStream({
                transform(chunk, controller) {
                    let offset = 0;
                    do {
                        const result = stream.decompress(chunk.subarray(offset), 131072);
                        offset += result.input_offset;
                        code = result.code;
                        const bytes = result.buf;
                        result.free();
                        if (bytes.length) controller.enqueue(bytes);
                    } while (code === codes.NeedsMoreOutput);
                },
                flush() {
                    stream.free();
                    if (code !== codes.ResultSuccess) throw Error("Incomplete engine");
                }
            }));
            return new Response(body, {headers: {"Content-Type":"application/wasm"}});
        } catch {
            return fetch("index.wasm");
        }
    }

    async function load(key, retry = false) {
        // Cache the decoded engine by content, independently of game releases.
        let cache;
        try {
            cache = await caches.open(cacheName);
            const hit = !retry && await cache.match(key);
            if (hit) return hit;
        } catch { /* Private browsing can disable storage. */ }
        const response = retry ? await fetch("index.wasm", {cache: "reload"})
            : await (key === engine ? downloadEngine() : fetch(key));
        if (cache && response.ok) {
            cache.put(key, response.clone()).catch(() => {});
        }
        return response;
    }
    const pending = new Map();
    for (const file of ["index.wasm", pack]) {
        const request = load(file === "index.wasm" ? engine : pack);
        request.catch(() => {}); // Godot handles retries when consuming the promise.
        pending.set(file, request);
    }
    return file => {
        const request = pending.get(file);
        pending.delete(file);
        return request || (file === "index.wasm" ? load(engine, true) : fetch(file));
    };
})();
