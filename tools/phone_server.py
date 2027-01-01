"""Serve only the game files to phones on the same private network."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from ipaddress import ip_address, ip_network
from urllib.parse import urlsplit
import os, secrets, shutil, socket, sys, threading

ROOT = Path(__file__).resolve().parent
if ROOT.name == "tools":
    ROOT = ROOT.parent / "dist"
FILES = {
    "index.html": "text/html; charset=utf-8",
    "index.js": "application/javascript",
    "index.audio.worklet.js": "application/javascript",
    "index.audio.position.worklet.js": "application/javascript",
    "index.icon.png": "image/png",
    "index.apple-touch-icon.png": "image/png",
    "index.png": "image/png",
    "index.wasm": "application/wasm",
    "index.pck": "application/octet-stream"
}
LAN = [ip_network(cidr) for cidr in ("10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16")]
APK = "RiftDuel-Android.apk"

class GameFiles(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_GET(self):
        path = urlsplit(self.path).path
        if not path.startswith(self.server.prefix):
            return self.send_error(404)
        key = path[len(self.server.prefix):] or "index.html"
        if key == APK:
            file, mime = ROOT / APK, "application/vnd.android.package-archive"
        elif key in FILES:
            file, mime = ROOT / "PhoneWeb" / key, FILES[key]
        else:
            return self.send_error(404)
        if not file.is_file():
            return self.send_error(404)
        self.send_response(200)
        self.send_header("Content-Type", mime)
        self.send_header("Content-Length", str(file.stat().st_size))
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        if key==APK:
            self.send_header("Content-Disposition", 'attachment; filename="'+APK+'"')
        self.end_headers()
        try:
            with file.open("rb") as stream:
                shutil.copyfileobj(stream,self.wfile)
        except (ConnectionError, BrokenPipeError):
            pass

def server(address):
    s = ThreadingHTTPServer((address,0),GameFiles)
    s.prefix = "/" + secrets.token_hex(4) + "/"
    url = f"http://{address}:{s.server_port}{s.prefix}"
    threading.Thread(target=s.serve_forever, daemon=True).start()
    return s, url

def qr(text):
    from reportlab.graphics.barcode.qrencoder import QRCode, QRErrorCorrectLevel
    code=QRCode(None,QRErrorCorrectLevel.M)
    code.addData(text)
    code.make()
    return code

def show(url):
    import tkinter as tk
    root = tk.Tk()
    root.title("裂界对决 · 手机横屏版")
    root.configure(bg="#0b0d19")
    def label(text, size, color="#ffffff"):
        tk.Label(root,text=text,font=("Microsoft YaHei UI",size,"bold"),bg="#0b0d19",fg=color).pack(pady=6)
    label("裂界对决    /    RIFT DUEL",20,"#ffe244")
    label("手机和电脑连接同一个 Wi-Fi，用手机相机扫码",12)
    frame=tk.Frame(root,bg="#0b0d19")
    frame.pack(padx=24,pady=12)
    links=[("浏览器横屏游玩",url)]
    if (ROOT/APK).exists():
        links.append(("安卓下载安装包",url+APK))
    for i,(title,link) in enumerate(links):
        col=tk.Frame(frame,bg="#0b0d19")
        col.grid(column=i,row=0,padx=14)
        tk.Label(col,text=title,font=("Microsoft YaHei UI",13,"bold"),fg="#42edff",bg="#0b0d19").pack(pady=6)
        try:
            code=qr(link)
            n=code.getModuleCount()
            scale=6
            canvas=tk.Canvas(col,width=(n+8)*scale,height=(n+8)*scale,bg="white",highlightthickness=0)
            canvas.pack()
            for y in range(n):
                for x in range(n):
                    if code.isDark(y,x):
                        canvas.create_rectangle((x+4)*scale,(y+4)*scale,(x+5)*scale,(y+5)*scale,fill="black",outline="")
        except ImportError:
            tk.Label(col,text="请在手机浏览器输入下方网址",bg="#0b0d19",fg="white").pack()
        tk.Label(col,text=link,font=("Consolas",10),bg="#0b0d19",fg="white",wraplength=330).pack(pady=10)
    label("请保留此窗口，关闭后停止共享。仅在可信局域网中使用。",10,"#b4bece")
    root.mainloop()

if __name__ == "__main__":
    if not (ROOT/"PhoneWeb"/"index.html").is_file():
        sys.exit("请先完整解压手机游戏包。")
    addresses = list(dict.fromkeys(x for x in socket.gethostbyname_ex(socket.gethostname())[2]
                                    if any(ip_address(x) in block for block in LAN)))
    if not addresses:
        sys.exit("请将电脑接入与手机相同的家庭局域网。")
    if os.name=="nt":
        # Choose the active physical adapter when VPNs and virtual switches coexist.
        import subprocess
        try:
            cmd = "Get-NetIPConfiguration | Where-Object IPv4DefaultGateway | ForEach-Object { $_.IPv4Address.IPAddress }"
            active = subprocess.check_output(["powershell.exe","-NoProfile","-Command",cmd],
                                             stderr=subprocess.DEVNULL,timeout=5).decode().splitlines()
            addresses.sort(key=lambda ip:ip not in active)
        except (OSError, subprocess.SubprocessError, UnicodeError):
            pass
    s, url = server(addresses[0])
    print("手机浏览器打开",url,flush=True)
    try:
        show(url)
    except ImportError:
        input("按回车停止服务")
    finally:
        s.shutdown()
        s.server_close()
