"""Smoke-test the exported Web build with Chromium's mobile touch events."""
import sys, urllib.request, urllib.error
from pathlib import Path
from playwright.sync_api import sync_playwright
BASE = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(BASE / "tools"))
import phone_server

httpd, url = phone_server.server("127.0.0.1")
try:
    for path in [url+"../tools",url+"phone_server.py",url+".work/",url+"unknown"]:
        try: urllib.request.urlopen(path)
        except urllib.error.HTTPError as ex: assert ex.code==404
        else: raise AssertionError(path)
    with sync_playwright() as playwright:
        browser=playwright.chromium.launch(headless=True,args=["--enable-unsafe-swiftshader"])
        page=browser.new_page(viewport={"width":844,"height":390},device_scale_factor=1,is_mobile=True,has_touch=True)
        errors=[]
        page.on("console", lambda msg: (errors.append(msg.text) if msg.type=="error" else None, print(msg.type,msg.text[:185],flush=True)))
        page.on("pageerror",lambda err: errors.append(str(err)))
        page.goto(url,wait_until="domcontentloaded",timeout=30000)
        page.locator("#status").wait_for(state="hidden", timeout=60000)
        def shot(name):
            page.wait_for_timeout(1100)
            page.screenshot(path=str(BASE/".work"/("web-"+name+".png")))
        def tap(x,y):
            b=page.locator("canvas").bounding_box()
            page.touchscreen.tap(b["x"]+x*b["width"]/1440,b["y"]+y*b["height"]/810)
        shot("start")
        print("Canvas",page.locator("canvas").bounding_box(),flush=True)
        tap(729,756)
        shot("lab")
        tap(1331,566)
        shot("burst")
        page.wait_for_timeout(1100)
        tap(716,135)
        shot("pause")
        page.set_viewport_size({"width":390,"height":844})
        assert page.locator("#rotate").is_visible()
        page.set_viewport_size({"width":740,"height":360})
        page.wait_for_timeout(600)
        tap(720,551)
        page.wait_for_timeout(350)
        tap(913,40)
        page.wait_for_timeout(350)
        tap(717,673)
        shot("vs")
        browser.close()
        assert not errors,errors[:4]
    print("BROWSER_TEST_OK")
finally:
    httpd.shutdown()
    httpd.server_close()
