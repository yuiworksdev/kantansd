#!/usr/bin/env python3
"""かんたんSD（仮）: 静的UI配信 + Forge API へのプロキシ。
CORS回避のため、ブラウザはこのサーバーだけを見て、/sdapi/* を Forge に中継する。
使い方: FORGE_URL=http://127.0.0.1:7860 python3 server.py [port=8080]
"""
import os, sys, urllib.request, urllib.error
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

FORGE = os.environ.get("FORGE_URL", "http://127.0.0.1:7860").rstrip("/")
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 8080
HERE = os.path.dirname(os.path.abspath(__file__))

class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def _send(self, code, body, ctype="application/json"):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)
    def do_GET(self):
        if self.path.startswith("/sdapi/"):
            return self._proxy()
        path = self.path.split("?")[0]
        if path in ("/", ""): path = "/index.html"
        fp = os.path.join(HERE, path.lstrip("/"))
        if os.path.isfile(fp):
            with open(fp, "rb") as f: data = f.read()
            ctype = "text/html; charset=utf-8" if fp.endswith(".html") else "application/octet-stream"
            return self._send(200, data, ctype)
        self._send(404, b"not found", "text/plain")
    def do_POST(self):
        if self.path.startswith("/sdapi/"):
            return self._proxy()
        self._send(404, b"not found", "text/plain")
    def _proxy(self):
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length) if length else None
        req = urllib.request.Request(FORGE + self.path, data=body, method=self.command)
        req.add_header("Content-Type", "application/json")
        try:
            with urllib.request.urlopen(req, timeout=900) as r:
                self._send(r.status, r.read())
        except urllib.error.HTTPError as e:
            self._send(e.code, e.read())
        except Exception as e:
            self._send(502, ('{"error":"Forge\u306b\u63a5\u7d9a\u3067\u304d\u307e\u305b\u3093: %s"}' % e).encode())

if __name__ == "__main__":
    print(f"UI: http://127.0.0.1:{PORT}/  -> Forge: {FORGE}")
    ThreadingHTTPServer(("0.0.0.0", PORT), H).serve_forever()
