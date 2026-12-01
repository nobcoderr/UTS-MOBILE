"""Optional: browser-check the HTML design preview (pip install playwright; install Chromium).
This is not a Flutter test. Set CHROME_PATH if needed. Uses embedded local assets only.
"""
from playwright.sync_api import sync_playwright
from pathlib import Path
root=Path(__file__).resolve().parents[1]
import os, shutil
chrome = os.environ.get('CHROME_PATH') or shutil.which('chromium') or shutil.which('google-chrome')
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=chrome,headless=True,args=['--no-sandbox','--disable-dev-shm-usage','--allow-file-access-from-files'])
    page=browser.new_page(viewport={'width':390,'height':844},device_scale_factor=2,is_mobile=True,has_touch=True)
    errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
    import base64, json
    assets={f"{f.parent.name}/{f.name}":"data:image/webp;base64,"+base64.b64encode(f.read_bytes()).decode('ascii') for f in (root/'assets/cars').glob('*/*.webp')}
    html=(root/'docs/preview.html').read_text()
    original="const src=(car,i)=>`../assets/cars/${car.id}/${String((i+24)%24).padStart(2,'0')}.webp`;"
    replacement="const embedded="+json.dumps(assets)+";const src=(car,i)=>embedded[`${car.id}/${String(((i%24)+24)%24).padStart(2,'0')}.webp`];"
    assert original in html
    page.set_content(html.replace(original,replacement),wait_until='load')
    page.wait_for_function("document.getElementById('carImage').complete && document.getElementById('carImage').naturalWidth===1200")
    assert page.locator('#result').inner_text()=='4 mobil'
    assert page.locator('#angle').inner_text()=='0° / 360°'
    page.locator('#left').click();assert page.locator('#angle').inner_text()=='345° / 360°'
    page.locator('#right').click();assert page.locator('#angle').inner_text()=='0° / 360°'
    page.locator('#stage').focus();page.keyboard.press('ArrowRight');assert page.locator('#angle').inner_text()=='15° / 360°'
    page.locator('#heroFav').click();assert page.locator('#favFilter .counter').inner_text()=='1'
    page.locator('#query').fill(' VANTA ');assert page.locator('#result').inner_text()=='1 mobil'
    page.locator('#query').fill('no matching car');assert page.locator('#result').inner_text()=='0 mobil';assert page.locator('.empty').count()==1
    page.locator('#reset').click();assert page.locator('#result').inner_text()=='4 mobil'
    page.locator('[data-category="Electric"]').click();assert page.locator('#result').inner_text()=='1 mobil'
    page.locator('[data-id="vanta"]').click();page.wait_for_timeout(500);assert page.locator('#heroName').inner_text()=='Eclipse E-03';assert page.locator('#angle').inner_text()=='0° / 360°';assert '880 hp' in page.locator('#metrics').inner_text()
    page.locator('#right').click();page.locator('#right').click();page.locator('#right').click();page.wait_for_function("document.getElementById('carImage').complete && document.getElementById('carImage').naturalWidth===1200")
    page.locator('[data-category=""]').click();page.locator('#favFilter').click();assert page.locator('#result').inner_text()=='1 mobil';assert page.locator('#collectionTitle').inner_text()=='Koleksi favorit';page.locator('[data-favorite="rosso"]').click();assert page.locator('#result').inner_text()=='0 mobil'
    page.locator('#reset').click();page.locator('[data-id="aurum"]').click();page.wait_for_timeout(500);page.wait_for_function("document.getElementById('carImage').complete && document.getElementById('carImage').naturalWidth===1200")
    page.set_viewport_size({'width':320,'height':640});page.wait_for_timeout(200);assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth')
    assert not errors,errors
    print('PASS HTML preview: initial state, rotation wrap, keyboard rotation, search, empty/reset, category, selection, favorite add/remove, narrow viewport; no page errors.')
    browser.close()
