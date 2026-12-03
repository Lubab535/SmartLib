<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="theme-color" content="#0b1220">
    <title>LibSmart REST API</title>
    @if (file_exists(public_path('build/manifest.json')) || file_exists(public_path('hot')))
        @vite(['resources/css/app.css', 'resources/js/app.js'])
    @endif
    <style>
        :root { color-scheme: dark; font-family: Inter, ui-sans-serif, system-ui, sans-serif; background: #0b1220; color: #e5edf8; }
        * { box-sizing: border-box; }
        body { margin: 0; min-height: 100vh; background: radial-gradient(ellipse at top, #172b45 0, #0b1220 55%); }
        .api-container { width: min(1120px, calc(100% - 32px)); margin: 0 auto; padding: 38px 0 64px; }
        .api-brand { color: #f8fafc; font-size: 15px; font-weight: 700; text-decoration: none; letter-spacing: .02em; }
        .api-brand span { color: #8293ac; font-weight: 500; }
        .api-hero { padding: 52px 0 30px; }
        .api-eyebrow { color: #62d6bd; font-size: 12px; font-weight: 700; letter-spacing: .16em; text-transform: uppercase; }
        h1 { margin: 10px 0; color: #f8fafc; font-size: clamp(32px, 6vw, 48px); letter-spacing: -.04em; }
        .api-description { max-width: 650px; color: #9eacc1; line-height: 1.7; }
        .api-base { display: inline-block; margin-top: 12px; padding: 10px 14px; border: 1px solid #293a52; border-radius: 9px; background: #111d2d; color: #8de2d0; font-family: ui-monospace, monospace; }
        .api-note { border: 1px solid #27374c; border-radius: 14px; background: rgb(17 29 45 / 88%); }
        .api-note { display: flex; gap: 14px; align-items: flex-start; margin: 0 0 32px; padding: 18px 20px; }
        .api-note-mark { color: #62d6bd; font-size: 20px; }
        .api-note strong { color: #eaf2fc; }
        .api-note p { margin: 5px 0 0; color: #9eacc1; line-height: 1.6; }
        .api-heading { display: flex; justify-content: space-between; gap: 16px; align-items: baseline; margin-bottom: 14px; }
        h2 { margin: 0; color: #f8fafc; font-size: 20px; }
        .api-count { color: #8293ac; font-size: 13px; }
        .api-method { display: inline-block; min-width: 74px; padding: 5px 8px; border-radius: 6px; background: #1c344b; color: #8de2d0; font-family: ui-monospace, monospace; font-size: 11px; font-weight: 700; text-align: center; }
        .api-uri { color: #e7eef9; font-family: ui-monospace, monospace; }
        .api-access { color: #9eacc1; }
        .api-footer { margin-top: 20px; color: #74849a; font-size: 12px; }
        .api-token-panel { display: grid; grid-template-columns: minmax(0, 1fr) minmax(260px, 360px); gap: 18px; align-items: end; }
        .api-token-label, .api-field-label { display: grid; gap: 7px; color: #b6c4d6; font-size: 12px; font-weight: 600; }
        .api-input, .api-select, .api-textarea { width: 100%; border: 1px solid #34465d; border-radius: 8px; background: #0c1726; color: #edf4fc; padding: 10px 12px; font: 13px ui-monospace, monospace; }
        .api-textarea { min-height: 132px; resize: vertical; line-height: 1.5; }
        .api-token-help, .api-field-help { color: #8293ac; font-size: 11px; font-weight: 400; }
        .api-endpoints { display: grid; gap: 10px; }
        .api-operation { overflow: hidden; border: 1px solid #27374c; border-radius: 12px; background: #111d2d; }
        .api-operation summary { display: flex; flex-wrap: wrap; gap: 12px; align-items: center; padding: 15px 18px; cursor: pointer; list-style: none; }
        .api-operation summary::-webkit-details-marker { display: none; }
        .api-operation summary::after { margin-left: auto; color: #8293ac; content: '+'; font-size: 20px; }
        .api-operation[open] summary::after { content: '−'; }
        .api-operation summary:hover { background: #17263a; }
        .api-panel { display: grid; gap: 16px; padding: 18px; border-top: 1px solid #27374c; }
        .api-form-grid { display: grid; grid-template-columns: minmax(0, 1fr) 220px; gap: 14px; }
        .api-upload { color: #b6c4d6; font-size: 12px; }
        .api-send { justify-self: start; border: 0; border-radius: 8px; background: #63d7bd; color: #09201e; padding: 10px 18px; font-weight: 800; cursor: pointer; }
        .api-send:disabled { cursor: wait; opacity: .6; }
        .api-response-wrap { display: grid; gap: 8px; }
        .api-response-title { display: flex; justify-content: space-between; color: #9eacc1; font-size: 12px; }
        .api-response { overflow: auto; max-height: 360px; min-height: 56px; margin: 0; padding: 14px; border: 1px solid #27374c; border-radius: 8px; background: #08111d; color: #c9d6e6; font: 12px/1.6 ui-monospace, monospace; white-space: pre-wrap; overflow-wrap: anywhere; }
        .api-method-get { color: #8de2d0; }
        .api-method-post { color: #a7c7ff; }
        .api-method-put, .api-method-patch { color: #f5cf7a; }
        .api-method-delete { color: #ff9a9a; }
        @media (max-width: 640px) {
            .api-container { width: min(100% - 22px, 1120px); padding-top: 24px; }
            .api-hero { padding-top: 38px; }
            .api-token-panel, .api-form-grid { grid-template-columns: 1fr; }
            .api-operation summary { gap: 8px; padding: 13px; }
        }
    </style>
</head>
<body>
    <main class="api-container min-h-screen bg-slate-950 text-slate-100">
        <a class="api-brand" href="/">LibSmart <span>/ REST API</span></a>

        <header class="api-hero">
            <p class="api-eyebrow">API Reference</p>
            <h1>Endpoint REST API</h1>
            <p class="api-description">
                Daftar route yang tersedia untuk aplikasi LibSmart. Endpoint yang memerlukan autentikasi
                menggunakan token Sanctum melalui header <code>Authorization: Bearer &lt;token&gt;</code>.
            </p>
            <code class="api-base">{{ url('/api') }}</code>
        </header>

        <aside class="api-note api-token-panel">
            <div>
                <strong>Cara mencoba</strong>
                <p>Login terlebih dahulu menggunakan endpoint login. Token dari respons login akan otomatis diisikan untuk request berikutnya. Token hanya disimpan sementara di halaman ini.</p>
            </div>
            <label class="api-token-label" for="api-token">
                Bearer token
                <input class="api-input" id="api-token" type="password" autocomplete="off" placeholder="Token Sanctum">
                <span class="api-token-help">Endpoint publik tidak memerlukan token.</span>
            </label>
        </aside>

        <section aria-labelledby="endpoint-title">
            <div class="api-heading">
                <h2 id="endpoint-title">Coba endpoint</h2>
                <span class="api-count">{{ $endpoints->count() }} route</span>
            </div>
            <div class="api-endpoints">
                @foreach ($endpoints as $index => $endpoint)
                    <details class="api-operation" @if ($index === 0) open @endif>
                        <summary>
                            <span class="api-method api-method-{{ strtolower($endpoint['method']) }}">{{ $endpoint['method'] }}</span>
                            <code class="api-uri">{{ $endpoint['uri'] }}</code>
                            <span class="api-access">{{ $endpoint['access'] }}</span>
                        </summary>
                        <form class="api-panel api-request-form" data-method="{{ $endpoint['method'] }}">
                            <label class="api-field-label">
                                Request URL
                                <input class="api-input api-request-url" type="url" required value="{{ url($endpoint['uri']) }}">
                                <span class="api-field-help">Ganti placeholder seperti {item} atau {transaction} dengan ID yang sesuai. Query bisa ditambahkan di URL.</span>
                            </label>
                            @if ($endpoint['sample'] !== '')
                                <label class="api-field-label">
                                    Request body (JSON)
                                    <textarea class="api-textarea api-request-body" spellcheck="false">{{ $endpoint['sample'] }}</textarea>
                                </label>
                            @endif
                            @if ($endpoint['supports_upload'])
                                <div class="api-form-grid">
                                    <label class="api-field-label">
                                        Format body
                                        <select class="api-select api-request-format">
                                            <option value="json">JSON</option>
                                            <option value="multipart">multipart/form-data</option>
                                        </select>
                                    </label>
                                    <label class="api-field-label">
                                        Sampul buku (opsional)
                                        <input class="api-upload" type="file" accept=".jpg,.jpeg,.png,.webp">
                                        <span class="api-field-help">Pilih multipart/form-data untuk mengirim file.</span>
                                    </label>
                                </div>
                            @endif
                            <button class="api-send" type="submit">Kirim request</button>
                            <div class="api-response-wrap">
                                <div class="api-response-title">
                                    <strong>Response</strong>
                                    <span class="api-response-status">Belum ada request</span>
                                </div>
                                <pre class="api-response" aria-live="polite">Respons API akan tampil di sini.</pre>
                            </div>
                        </form>
                    </details>
                @endforeach
            </div>
        </section>

        <p class="api-footer">Route dimuat dari Laravel. Request hanya dapat dikirim ke API pada host yang sama.</p>
    </main>
    <script>
        const apiTokenInput = document.querySelector('#api-token');

        function appendFormValue(formData, key, value) {
            if (Array.isArray(value)) {
                value.forEach((item, index) => appendFormValue(formData, `${key}[${index}]`, item));
                return;
            }

            if (value !== null && typeof value === 'object') {
                Object.entries(value).forEach(([childKey, childValue]) => {
                    appendFormValue(formData, `${key}[${childKey}]`, childValue);
                });
                return;
            }

            formData.append(key, value === null ? '' : String(value));
        }

        document.querySelectorAll('.api-request-form').forEach((form) => {
            form.addEventListener('submit', async (event) => {
                event.preventDefault();

                const button = form.querySelector('.api-send');
                const status = form.querySelector('.api-response-status');
                const output = form.querySelector('.api-response');
                const urlInput = form.querySelector('.api-request-url');
                const method = form.dataset.method;
                let requestUrl;

                try {
                    requestUrl = new URL(urlInput.value, window.location.origin);
                    if (requestUrl.origin !== window.location.origin || !requestUrl.pathname.startsWith('/api/')) {
                        throw new Error('Request hanya boleh dikirim ke endpoint /api pada host ini.');
                    }
                } catch (error) {
                    status.textContent = 'URL tidak valid';
                    output.textContent = error.message;
                    return;
                }

                const headers = { Accept: 'application/json' };
                const token = apiTokenInput.value.trim();
                if (token) {
                    headers.Authorization = `Bearer ${token}`;
                }

                const options = { method, headers };
                const bodyField = form.querySelector('.api-request-body');
                const formatField = form.querySelector('.api-request-format');
                const fileField = form.querySelector('input[type="file"]');
                const shouldSendBody = !['GET', 'HEAD', 'DELETE'].includes(method);

                try {
                    if (shouldSendBody && formatField?.value === 'multipart') {
                        const formData = new FormData();
                        const body = bodyField?.value.trim() ? JSON.parse(bodyField.value) : {};
                        Object.entries(body).forEach(([key, value]) => appendFormValue(formData, key, value));

                        if (fileField?.files[0]) {
                            formData.append('cover', fileField.files[0]);
                        }
                        if (method !== 'POST') {
                            formData.append('_method', method);
                            options.method = 'POST';
                        }
                        options.body = formData;
                    } else if (shouldSendBody && bodyField?.value.trim()) {
                        headers['Content-Type'] = 'application/json';
                        options.body = bodyField.value;
                    }
                } catch (error) {
                    status.textContent = 'Body tidak valid';
                    output.textContent = error instanceof SyntaxError
                        ? 'Request body harus berupa JSON yang valid.'
                        : error.message;
                    return;
                }

                button.disabled = true;
                status.textContent = 'Mengirim...';
                output.textContent = '';

                try {
                    const response = await fetch(requestUrl, options);
                    const responseText = await response.text();
                    let formattedResponse = responseText;

                    try {
                        const responseJson = JSON.parse(responseText);
                        formattedResponse = JSON.stringify(responseJson, null, 2);
                        if (responseJson?.data?.token) {
                            apiTokenInput.value = responseJson.data.token;
                        }
                    } catch (error) {
                        if (!(error instanceof SyntaxError)) {
                            throw error;
                        }
                        formattedResponse = `Response bukan JSON yang valid.\n${responseText}`;
                    }

                    status.textContent = `${response.status} ${response.statusText}`;
                    output.textContent = formattedResponse || '(response kosong)';
                } catch (error) {
                    status.textContent = 'Request gagal';
                    output.textContent = error.message;
                } finally {
                    button.disabled = false;
                }
            });
        });
    </script>
</body>
</html>
