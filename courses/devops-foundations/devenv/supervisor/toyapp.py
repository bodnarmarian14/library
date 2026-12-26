import os
import sys
import time
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(os.environ.get("TOYAPP_PORT", "9000"))


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        print(f"{time.strftime('%Y-%m-%d %H:%M:%S')} GET {self.path}", flush=True)
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"web is up\n")


if __name__ == "__main__":
    print(f"{time.strftime('%Y-%m-%d %H:%M:%S')} starting on :{PORT}", flush=True)
    try:
        HTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
    except KeyboardInterrupt:
        sys.exit(0)
